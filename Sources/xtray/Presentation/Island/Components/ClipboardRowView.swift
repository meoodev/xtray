import AppKit
import SwiftUI

struct ClipboardRowView: View {
    let item: ClipboardItem
    @ObservedObject var settings: AppSettings
    let isCopied: Bool
    let isHovered: Bool
    let onSelect: () -> Void
    let onTogglePin: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onSelect) {
                HStack(spacing: 9) {
                    leadingPreview

                    VStack(alignment: .leading, spacing: 1.5) {
                        Text(item.preview(language: settings.appLanguage))
                            .font(.system(size: 11.5))
                            .foregroundStyle(settings.primaryTextColor)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)

                        if case .color = item.kind {
                            Text(settings.tr(.clipboardColor))
                                .font(.system(size: 9.5))
                                .foregroundStyle(settings.mutedTextColor)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if isCopied {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(settings.accentColor)
                    } else if !isHovered {
                        HStack(spacing: 4) {
                            if item.isPinned {
                                Image(systemName: "pin.fill")
                                    .font(.system(size: 8.5))
                                    .foregroundStyle(settings.accentColor.opacity(0.85))
                            }
                            Text(item.relativeTime(language: settings.appLanguage))
                                .font(.system(size: 10, design: .rounded))
                                .foregroundStyle(settings.mutedTextColor)
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isHovered && !isCopied {
                HStack(spacing: 4) {
                    Button(action: onTogglePin) {
                        Image(systemName: item.isPinned ? "pin.slash" : "pin")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(item.isPinned ? settings.accentColor : settings.secondaryTextColor)
                            .frame(width: HitTargetMetrics.rowActionButtonSize, height: HitTargetMetrics.rowActionButtonSize)
                            .background(settings.controlFillColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(item.isPinned ? settings.tr(.unpin) : settings.tr(.pin))

                    Button(action: onDelete) {
                        Image(systemName: "xmark")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(settings.secondaryTextColor)
                            .frame(width: HitTargetMetrics.rowActionButtonSize, height: HitTargetMetrics.rowActionButtonSize)
                            .background(settings.controlFillColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(settings.tr(.delete))
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isHovered ? settings.cardHoverBackground : settings.cardBackground)
        )
    }

    @ViewBuilder
    private var leadingPreview: some View {
        switch item.kind {
        case .color(let rgba):
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(rgba.color)
                .frame(width: 24, height: 24)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(settings.subtleBorderColor, lineWidth: 0.8)
                )

        case .image(let data):
            if let nsImage = NSImage(data: data) {
                Image(nsImage: nsImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 30, height: 30)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(settings.subtleBorderColor, lineWidth: 0.6)
                    )
            } else {
                Image(systemName: "photo")
                    .font(.system(size: 13))
                    .foregroundStyle(settings.mutedTextColor)
                    .frame(width: 26, height: 26)
            }

        case .text:
            EmptyView()
        }
    }
}
