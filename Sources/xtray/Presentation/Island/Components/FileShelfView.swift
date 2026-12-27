import SwiftUI

struct FileShelfView: View {
    @ObservedObject var shelfService: FileShelfService
    @ObservedObject var state: IslandState
    @ObservedObject var settings: AppSettings

    var body: some View {
        VStack(spacing: 8) {
            if shelfService.items.isEmpty {
                emptyDropZone
                    .padding(12)
            } else {
                compactDropStrip
                    .padding(.horizontal, 12)
                    .padding(.top, 10)

                ScrollView {
                    LazyVStack(spacing: 5) {
                        ForEach(shelfService.items) { item in
                            ShelfFileCardView(
                                item: item,
                                settings: settings,
                                isHovered: state.hoveredFileID == item.id,
                                onOpen: { shelfService.open(item) },
                                onReveal: { shelfService.revealInFinder(item) },
                                onRemove: { shelfService.remove(item) }
                            )
                            .onHover { hovering in
                                state.hoveredFileID = hovering
                                    ? item.id
                                    : (state.hoveredFileID == item.id ? nil : state.hoveredFileID)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyDropZone: some View {
        VStack(spacing: 8) {
            Image(systemName: state.isDropTargeted ? "arrow.down.doc.fill" : "tray.and.arrow.down")
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(state.isDropTargeted ? settings.accentColor : settings.mutedTextColor)

            Text(state.isDropTargeted ? settings.tr(.releaseFiles) : settings.tr(.dropFilesHere))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(state.isDropTargeted ? settings.primaryTextColor : settings.secondaryTextColor)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(state.isDropTargeted ? settings.accentColor.opacity(0.08) : settings.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    state.isDropTargeted ? settings.accentColor.opacity(0.65) : settings.dashedStrokeColor,
                    style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                )
        )
    }

    private var compactDropStrip: some View {
        HStack(spacing: 6) {
            Image(systemName: state.isDropTargeted ? "arrow.down.circle.fill" : "plus.circle")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(state.isDropTargeted ? settings.accentColor : settings.mutedTextColor)

            Text(state.isDropTargeted ? settings.tr(.releaseFiles) : settings.tr(.addFiles))
                .font(.system(size: 10))
                .foregroundStyle(state.isDropTargeted ? settings.primaryTextColor : settings.mutedTextColor)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(state.isDropTargeted ? settings.accentColor.opacity(0.10) : settings.cardBackground.opacity(0.6))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(
                    state.isDropTargeted ? settings.accentColor.opacity(0.6) : settings.dashedStrokeColor,
                    style: StrokeStyle(lineWidth: 0.8, dash: [4, 3])
                )
        )
    }
}
