extern crate tinyasr;

use std::env;
use std::ffi::{CStr, CString, c_char, c_void};
use std::fs;
use std::path::PathBuf;
use std::process;

unsafe extern "C" {
    fn tinyasr_load_file(
        asr_path: *const c_char,
        vad_path: *const c_char,
        err: *mut c_char,
        err_len: usize,
    ) -> *mut c_void;
    fn tinyasr_free(m: *mut c_void);
    fn tinyasr_set_threads(m: *mut c_void, threads: u32);
    fn tinyasr_file_new(
        m: *const c_void,
        lang: *const c_char,
        beam: u32,
        err: *mut c_char,
        err_len: usize,
    ) -> *mut c_void;
    fn tinyasr_file_push(f: *mut c_void, pcm: *const f32, n: usize);
    fn tinyasr_file_finish(f: *mut c_void);
    fn tinyasr_file_next(f: *mut c_void) -> *const c_char;
    fn tinyasr_file_free(f: *mut c_void);

    fn tinylid_load(model: *const u8, len: usize) -> *mut c_void;
    fn tinylid_free(m: *mut c_void);
    fn tinylid_detect(
        m: *const c_void,
        audio: *const f32,
        n: usize,
        candidates: *const c_char,
        lang_out: *mut c_char,
        lang_out_len: usize,
        p_out: *mut f32,
    ) -> i32;
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let mut model_dir: Option<PathBuf> = None;
    let mut model_file: Option<PathBuf> = None;
    let mut input_wav: Option<PathBuf> = None;
    let mut lang: Option<String> = None;

    let mut i = 1;
    while i < args.len() {
        match args[i].as_str() {
            "--model-dir" if i + 1 < args.len() => {
                model_dir = Some(PathBuf::from(&args[i + 1]));
                i += 2;
            }
            "--model" if i + 1 < args.len() => {
                model_file = Some(PathBuf::from(&args[i + 1]));
                i += 2;
            }
            "--input" if i + 1 < args.len() => {
                input_wav = Some(PathBuf::from(&args[i + 1]));
                i += 2;
            }
            "--lang" if i + 1 < args.len() => {
                lang = Some(args[i + 1].clone());
                i += 2;
            }
            "--help" | "-h" => {
                println!("Usage: tinyasr --model-dir <dir> --input <wav> --lang <code> [--model <tzf>]");
                return;
            }
            other => {
                eprintln!("Unknown argument: {other}");
                process::exit(2);
            }
        }
    }

    let model_dir = model_dir.unwrap_or_else(|| {
        eprintln!("Missing required --model-dir argument");
        process::exit(2);
    });
    let input_wav = input_wav.unwrap_or_else(|| {
        eprintln!("Missing required --input argument");
        process::exit(2);
    });
    let requested_lang = lang.unwrap_or_else(|| "auto".to_string());
    let vad_path = model_dir.join("silero_vad.onnx");

    let wav_bytes = fs::read(&input_wav).unwrap_or_else(|e| {
        eprintln!("Failed to read WAV {}: {e}", input_wav.display());
        process::exit(1);
    });
    let samples = decode_wav_pcm16(&wav_bytes).unwrap_or_else(|e| {
        eprintln!("Invalid WAV file: {e}");
        process::exit(1);
    });
    if samples.is_empty() {
        return;
    }

    let lang = if requested_lang.eq_ignore_ascii_case("auto") {
        let lid_path = model_dir.join("tinylid.bin");
        detect_language_with_tinylid(&lid_path, &samples).unwrap_or_else(|| "en".to_string())
    } else {
        requested_lang
    };

    let asr_path = model_file.unwrap_or_else(|| model_dir.join(format!("{}.tzf", pack_name_for_lang(&lang))));

    if !asr_path.is_file() {
        eprintln!("Missing ASR model file: {}", asr_path.display());
        process::exit(1);
    }
    if !vad_path.is_file() {
        eprintln!("Missing Silero VAD file: {}", vad_path.display());
        process::exit(1);
    }

    let c_asr = CString::new(asr_path.to_string_lossy().as_bytes()).unwrap();
    let c_vad = CString::new(vad_path.to_string_lossy().as_bytes()).unwrap();
    let c_lang = CString::new(lang.as_str()).unwrap();
    let mut err_buf = vec![0u8; 512];

    unsafe {
        let models = tinyasr_load_file(
            c_asr.as_ptr(),
            c_vad.as_ptr(),
            err_buf.as_mut_ptr() as *mut c_char,
            err_buf.len(),
        );
        if models.is_null() {
            let err = CStr::from_ptr(err_buf.as_ptr() as *const c_char).to_string_lossy();
            eprintln!("tinyasr_load_file failed: {err}");
            process::exit(1);
        }

        tinyasr_set_threads(models, 4);

        let file = tinyasr_file_new(
            models,
            c_lang.as_ptr(),
            0,
            err_buf.as_mut_ptr() as *mut c_char,
            err_buf.len(),
        );
        if file.is_null() {
            let err = CStr::from_ptr(err_buf.as_ptr() as *const c_char).to_string_lossy();
            tinyasr_free(models);
            eprintln!("tinyasr_file_new failed: {err}");
            process::exit(1);
        }

        let mut words: Vec<String> = Vec::new();
        for chunk in samples.chunks(16_000 * 4) {
            tinyasr_file_push(file, chunk.as_ptr(), chunk.len());
            drain_words(file, &mut words);
        }
        tinyasr_file_finish(file);
        drain_words(file, &mut words);

        tinyasr_file_free(file);
        tinyasr_free(models);

        println!("{}", words.join(" "));
    }
}

fn detect_language_with_tinylid(lid_path: &PathBuf, samples: &[f32]) -> Option<String> {
    let bytes = fs::read(lid_path).ok()?;
    let candidates = CString::new("en,ru,uk").ok()?;
    let mut lang_buf = vec![0u8; 32];
    let mut prob: f32 = 0.0;
    unsafe {
        let lid = tinylid_load(bytes.as_ptr(), bytes.len());
        if lid.is_null() {
            return None;
        }
        let rc = tinylid_detect(
            lid,
            samples.as_ptr(),
            samples.len(),
            candidates.as_ptr(),
            lang_buf.as_mut_ptr() as *mut c_char,
            lang_buf.len(),
            &mut prob,
        );
        tinylid_free(lid);
        if rc == 1 {
            let detected = CStr::from_ptr(lang_buf.as_ptr() as *const c_char)
                .to_string_lossy()
                .trim()
                .to_string();
            if !detected.is_empty() {
                return Some(detected);
            }
        }
    }
    None
}

unsafe fn drain_words(file: *mut c_void, words: &mut Vec<String>) {
    loop {
        let ptr = unsafe { tinyasr_file_next(file) };
        if ptr.is_null() {
            break;
        }
        let json = unsafe { CStr::from_ptr(ptr) }.to_string_lossy();
        extract_json_text_fields(&json, words);
    }
}

/// Minimal extractor for `"text":"..."` inside the JSON array returned by `tinyasr_file_next`.
fn extract_json_text_fields(json: &str, out: &mut Vec<String>) {
    let needle = "\"text\":\"";
    let mut rest = json;
    while let Some(pos) = rest.find(needle) {
        let after = &rest[pos + needle.len()..];
        let mut s = String::new();
        let mut chars = after.char_indices();
        let mut end = after.len();
        while let Some((idx, ch)) = chars.next() {
            if ch == '\\' {
                if let Some((_, esc)) = chars.next() {
                    match esc {
                        '"' => s.push('"'),
                        '\\' => s.push('\\'),
                        'n' => s.push('\n'),
                        't' => s.push('\t'),
                        other => s.push(other),
                    }
                }
            } else if ch == '"' {
                end = idx + 1;
                break;
            } else {
                s.push(ch);
            }
        }
        let trimmed = s.trim();
        if !trimmed.is_empty() {
            out.push(trimmed.to_string());
        }
        rest = &after[end.min(after.len())..];
    }
}

fn pack_name_for_lang(lang: &str) -> &'static str {
    match lang.to_ascii_lowercase().as_str() {
        "en" | "ru" | "uk" => "en-ru-uk",
        "es" | "it" | "pt" => "en-es-it-pt",
        "fr" | "de" => "fr-de",
        "zh" => "zh",
        "ja" => "ja",
        "ko" => "ko",
        _ => "en-ru-uk",
    }
}

fn decode_wav_pcm16(bytes: &[u8]) -> Result<Vec<f32>, &'static str> {
    if bytes.len() < 44 || &bytes[0..4] != b"RIFF" || &bytes[8..12] != b"WAVE" {
        return Err("missing RIFF/WAVE header");
    }
    let pcm = &bytes[44..];
    let mut out = Vec::with_capacity(pcm.len() / 2);
    for chunk in pcm.chunks_exact(2) {
        let sample = i16::from_le_bytes([chunk[0], chunk[1]]);
        out.push(sample as f32 / i16::MAX as f32);
    }
    Ok(out)
}
