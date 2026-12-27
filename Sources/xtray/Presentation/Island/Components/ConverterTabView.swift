import SwiftUI

struct ConverterTabView: View {
    @ObservedObject var converter: QuickConverterService
    @ObservedObject var settings: AppSettings
    @ObservedObject var state: IslandState

    var body: some View {
        VStack(spacing: 8) {
            // Category pills
            ScrollView(.horizontal) {
                HStack(spacing: 4) {
                    ForEach(ConverterCategory.allCases) { category in
                        let selected = converter.category == category
                        Button {
                            converter.category = category
                        } label: {
                            Text(settings.tr(category.localizationKey))
                                .font(.system(size: 10.5, weight: selected ? .semibold : .regular))
                                .foregroundStyle(selected ? settings.primaryTextColor : settings.secondaryTextColor)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(selected ? settings.accentColor.opacity(0.22) : settings.controlFillColor.opacity(0.7))
                                )
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .padding(.horizontal, 12)
            .padding(.top, 9)

            // Input row
            HStack(spacing: 8) {
                TextField(settings.tr(.converterValuePlaceholder), text: $converter.inputText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundStyle(settings.primaryTextColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .strokeBorder(settings.subtleBorderColor, lineWidth: 0.6)
                    )

                NativePopupPicker(
                    options: converter.category.units,
                    selection: $converter.fromUnit,
                    title: { $0 },
                    controlSize: .regular,
                    width: 82
                )
                .frame(width: 82, height: 28)
            }
            .padding(.horizontal, 12)

            // Results list
            ScrollView {
                LazyVStack(spacing: 5) {
                    ForEach(converter.results) { result in
                        let copied = state.copiedConversionID == result.id
                        Button {
                            converter.copy(result)
                            state.copiedConversionID = result.id
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                                if state.copiedConversionID == result.id {
                                    state.copiedConversionID = nil
                                }
                            }
                        } label: {
                            HStack {
                                Text(result.unit)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(settings.secondaryTextColor)
                                    .frame(width: 46, alignment: .leading)

                                Text(result.valueString)
                                    .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(settings.primaryTextColor)

                                Spacer()

                                if copied {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(settings.accentColor)
                                } else {
                                    Image(systemName: "doc.on.doc")
                                        .font(.system(size: 9.5))
                                        .foregroundStyle(settings.mutedTextColor)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                            .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 10)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear {
            converter.refreshRatesIfNeeded()
        }
    }
}
