extern crate tinytranslate;

use std::env;
use std::ffi::{CStr, CString, c_char, c_void};
use std::io::{self, Read};
use std::path::PathBuf;
use std::process;

extern "C" {
    fn tinytranslate_core_load_file(
        path: *const c_char,
        err: *mut c_char,
        err_len: usize,
    ) -> *mut c_void;
    fn tinytranslate_core_free(core: *mut c_void);
    fn tinytranslate_load_file(
        core: *const c_void,
        src_lang_path: *const c_char,
        src_in_path: *const c_char,
        tgt_lang_path: *const c_char,
        tgt_out_path: *const c_char,
        err: *mut c_char,
        err_len: usize,
    ) -> *mut c_void;
    fn tinytranslate_free(tr: *mut c_void);
    fn tinytranslate_set_threads(tr: *mut c_void, threads: u32);
    fn tinytranslate_translate(
        tr: *const c_void,
        text: *const c_char,
        text_len: usize,
        is_html: i32,
        beam: u32,
        ctrl_mask: u16,
        out_len: *mut usize,
    ) -> *mut c_char;
    fn tinytranslate_string_free(s: *mut c_char);
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let mut model_dir: Option<PathBuf> = None;
    let mut from_lang: Option<String> = None;
    let mut to_lang: Option<String> = None;

    let mut i = 1;
    while i < args.len() {
        match args[i].as_str() {
            "--model-dir" if i + 1 < args.len() => {
                model_dir = Some(PathBuf::from(&args[i + 1]));
                i += 2;
            }
            "--from" if i + 1 < args.len() => {
                from_lang = Some(args[i + 1].clone());
                i += 2;
            }
            "--to" if i + 1 < args.len() => {
                to_lang = Some(args[i + 1].clone());
                i += 2;
            }
            "--help" | "-h" => {
                println!("Usage: tinytranslate --model-dir <dir> --from <code> --to <code>");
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
    let from_lang = from_lang.unwrap_or_else(|| "en".to_string());
    let to_lang = to_lang.unwrap_or_else(|| {
        eprintln!("Missing required --to argument");
        process::exit(2);
    });

    let core_path = model_dir.join("core.ttpack");
    let src_lang_path = model_dir.join(format!("{from_lang}.ttpack"));
    let src_in_path = model_dir.join(format!("{from_lang}_in.ttpack"));
    let tgt_lang_path = model_dir.join(format!("{to_lang}.ttpack"));
    let tgt_out_path = model_dir.join(format!("{to_lang}_out.ttpack"));

    for p in [&core_path, &src_lang_path, &src_in_path, &tgt_lang_path, &tgt_out_path] {
        if !p.is_file() {
            eprintln!("Missing model pack: {}", p.display());
            process::exit(1);
        }
    }

    let mut input = String::new();
    if let Err(e) = io::stdin().read_to_string(&mut input) {
        eprintln!("Failed to read stdin: {e}");
        process::exit(1);
    }
    let trimmed = input.trim();
    if trimmed.is_empty() {
        return;
    }

    let c_core = CString::new(core_path.to_string_lossy().as_bytes()).unwrap();
    let c_src = CString::new(src_lang_path.to_string_lossy().as_bytes()).unwrap();
    let c_src_in = CString::new(src_in_path.to_string_lossy().as_bytes()).unwrap();
    let c_tgt = CString::new(tgt_lang_path.to_string_lossy().as_bytes()).unwrap();
    let c_tgt_out = CString::new(tgt_out_path.to_string_lossy().as_bytes()).unwrap();
    let c_text = CString::new(trimmed).unwrap_or_else(|_| {
        eprintln!("Input contains null byte");
        process::exit(1);
    });
    let mut err_buf = vec![0u8; 512];

    unsafe {
        let core = tinytranslate_core_load_file(
            c_core.as_ptr(),
            err_buf.as_mut_ptr() as *mut c_char,
            err_buf.len(),
        );
        if core.is_null() {
            let err = CStr::from_ptr(err_buf.as_ptr() as *const c_char).to_string_lossy();
            eprintln!("tinytranslate_core_load_file failed: {err}");
            process::exit(1);
        }

        let tr = tinytranslate_load_file(
            core,
            c_src.as_ptr(),
            c_src_in.as_ptr(),
            c_tgt.as_ptr(),
            c_tgt_out.as_ptr(),
            err_buf.as_mut_ptr() as *mut c_char,
            err_buf.len(),
        );
        if tr.is_null() {
            let err = CStr::from_ptr(err_buf.as_ptr() as *const c_char).to_string_lossy();
            tinytranslate_core_free(core);
            eprintln!("tinytranslate_load_file failed: {err}");
            process::exit(1);
        }

        tinytranslate_set_threads(tr, 4);

        let mut out_len: usize = 0;
        let out_ptr = tinytranslate_translate(
            tr,
            c_text.as_ptr(),
            trimmed.len(),
            0,
            0,
            0,
            &mut out_len,
        );
        if !out_ptr.is_null() {
            let result = CStr::from_ptr(out_ptr).to_string_lossy();
            println!("{result}");
            tinytranslate_string_free(out_ptr);
        }

        tinytranslate_free(tr);
        tinytranslate_core_free(core);
    }
}
