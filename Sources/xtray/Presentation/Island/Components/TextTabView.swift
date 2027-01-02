import AppKit
import SwiftUI

struct TextTabView: View {
    @ObservedObject var textService: TextTabService
    @ObservedObject var settings: AppSettings

    private var isASRInstalled: Bool {
        if case .ready = textService.asrStatus { return true }
        return false
    }

    private var isASRDownloading: Double? {
        if case .downloading(let progress) = textService.asrStatus { return progress }
        return nil
    }

    private var isTranslateInstalled: Bool {
        if case .ready = textService.translateStatus { return true }
        return false
    }

    private var isTranslateDownloading: Double? {
        if case .downloading(let progress) = textService.translateStatus { return progress }
        return nil
    }

    var body: some View {
        Group {
            if !isASRInstalled {
                modelNotInstalledView
            } else {
                mainContentView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            await textService.ensureLIDReady()
        }
    }

    private var modelNotInstalledView: some View {
        VStack(spacing: 10) {
            Image(systemName: "waveform.and.mic")
                .font(.system(size: 24, weight: .light))
                .foregroundStyle(settings.accentColor)

            Text(settings.tr(.textModelNotInstalled))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(settings.primaryTextColor)

            if let progress = isASRDownloading {
                VStack(spacing: 5) {
                    ProgressView(value: progress)
                        .progressViewStyle(.linear)
                        .tint(settings.accentColor)
                        .frame(width: 150)
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.system(size: 10.5, design: .monospaced))
                        .foregroundStyle(settings.mutedTextColor)
                }
            } else {
                Button {
                    Task { try? await textService.ensureASRModelIfNeeded() }
                } label: {
                    Text(settings.tr(.textInstallModel))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(settings.isLightTheme ? Color.white : Color.black.opacity(0.9))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(settings.accentColor, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            await textService.ensureLIDReady()
        }
    }

    private var mainContentView: some View {
        VStack(spacing: 10) {
            languageBar
            editorArea
            actionBar
        }
        .padding(.horizontal, 12)
        .padding(.top, 9)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var languageBar: some View {
        HStack(spacing: 6) {
            languageMenu(selection: $textService.sourceLanguage, options: TextLanguage.allCases)

            Button {
                textService.swapLanguages()
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(settings.secondaryTextColor)
                    .frame(width: 24, height: 22)
                    .background(settings.controlFillColor, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(settings.tr(.textSwapLanguages))

            languageMenu(selection: $textService.targetLanguage, options: TextLanguage.targetCases)

            Spacer(minLength: 4)

            if textService.isRecording {
                levelMeter
            } else if !textService.sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Button {
                    textService.translatedText = textService.sourceText
                    textService.copyTranslation()
                } label: {
                    Image(systemName: textService.copiedTranslation ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(textService.copiedTranslation ? settings.accentColor : settings.secondaryTextColor)
                        .frame(width: 24, height: 22)
                        .background(settings.controlFillColor, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(textService.copiedTranslation ? settings.tr(.textCopied) : settings.tr(.copy))
            }
        }
    }

    private func languageMenu(selection: Binding<TextLanguage>, options: [TextLanguage]) -> some View {
        Menu {
            ForEach(options) { lang in
                Button {
                    selection.wrappedValue = lang
                } label: {
                    HStack {
                        Text(lang.displayName)
                        if selection.wrappedValue == lang {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(selection.wrappedValue.shortCode)
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(settings.primaryTextColor)
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(settings.mutedTextColor)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(settings.subtleBorderColor, lineWidth: 0.5)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var levelMeter: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { idx in
                let threshold = Float(idx) * 0.18
                let active = textService.audioLevel > threshold
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(active ? settings.accentColor : settings.mutedTextColor.opacity(0.3))
                    .frame(width: 3, height: active ? 10 : 4)
            }
        }
        .animation(.easeOut(duration: 0.08), value: textService.audioLevel)
    }

    private var editorBinding: Binding<String> {
        Binding(
            get: { textService.isShowingTranslation ? textService.translatedText : textService.sourceText },
            set: { newValue in
                if textService.isShowingTranslation {
                    textService.translatedText = newValue
                    if newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        textService.sourceText = ""
                        textService.isShowingTranslation = false
                    }
                } else {
                    textService.sourceText = newValue
                    if newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        textService.translatedText = ""
                    }
                }
            }
        )
    }

    private var editorArea: some View {
        ZStack(alignment: .topLeading) {
            if editorBinding.wrappedValue.isEmpty {
                Text(settings.tr(.textInputPlaceholder))
                    .font(.system(size: 12))
                    .foregroundStyle(settings.mutedTextColor)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 9)
                    .allowsHitTesting(false)
            }

            TextEditor(text: editorBinding)
                .font(.system(size: 12))
                .foregroundStyle(settings.primaryTextColor)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 6)
                .padding(.vertical, 5)
        }
        .frame(maxWidth: .infinity, minHeight: 112, maxHeight: .infinity)
        .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(
                    textService.isRecording ? Color.red.opacity(0.75) : settings.subtleBorderColor,
                    lineWidth: textService.isRecording ? 1.0 : 0.5
                )
        )
    }

    private var actionBar: some View {
        HStack(spacing: 8) {
            dictateButton

            Spacer(minLength: 4)

            if let progress = isTranslateDownloading {
                HStack(spacing: 6) {
                    ProgressView(value: progress)
                        .progressViewStyle(.linear)
                        .tint(settings.accentColor)
                        .frame(width: 56)
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(settings.secondaryTextColor)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(settings.controlFillColor, in: Capsule())
            } else if !isTranslateInstalled {
                installTranslateButton
            } else {
                translateButton
            }
        }
    }

    private var dictateButton: some View {
        Button {
            textService.toggleDictation()
        } label: {
            HStack(spacing: 5) {
                if textService.isTranscribing {
                    ProgressView()
                        .controlSize(.mini)
                } else {
                    Image(systemName: textService.isRecording ? "stop.fill" : "mic.fill")
                        .font(.system(size: 10, weight: .semibold))
                }
                Text(
                    textService.isTranscribing
                        ? settings.tr(.textTranscribing)
                        : (textService.isRecording ? settings.tr(.textStop) : settings.tr(.textDictate))
                )
                .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(textService.isRecording ? Color.white : settings.primaryTextColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                textService.isRecording ? Color.red.opacity(0.88) : settings.controlFillColor,
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        textService.isRecording ? Color.red.opacity(0.4) : settings.subtleBorderColor,
                        lineWidth: 0.5
                    )
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var installTranslateButton: some View {
        Button {
            Task { try? await textService.ensureTranslateModelIfNeeded() }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 10.5, weight: .semibold))
                Text("\(settings.tr(.textInstallModel)) \(textService.targetLanguage.shortCode)")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(settings.accentColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(settings.accentColor.opacity(0.14), in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var translateButton: some View {
        Button {
            Task { await textService.toggleTranslationView() }
        } label: {
            HStack(spacing: 5) {
                if textService.isTranslating {
                    ProgressView()
                        .controlSize(.mini)
                } else {
                    Image(systemName: textService.isShowingTranslation ? "arrow.uturn.backward" : "translate")
                        .font(.system(size: 10, weight: .semibold))
                }
                Text(
                    textService.isTranslating
                        ? settings.tr(.textTranslating)
                        : (textService.isShowingTranslation ? settings.tr(.textShowOriginal) : settings.tr(.textTranslate))
                )
                .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(
                textService.isShowingTranslation
                    ? settings.primaryTextColor
                    : (settings.isLightTheme ? Color.white : Color.black.opacity(0.9))
            )
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .background(
                textService.isShowingTranslation ? settings.controlFillColor : settings.accentColor,
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        textService.isShowingTranslation ? settings.subtleBorderColor : Color.clear,
                        lineWidth: 0.5
                    )
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(
            textService.isTranslating
                || (!textService.isShowingTranslation && textService.sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        )
    }
}
