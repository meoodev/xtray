import CoreGraphics
import Foundation
import SwiftUI

@MainActor
final class IslandState: ObservableObject {
    @Published var isExpanded = false
    @Published var hasNotch = false
    @Published var physicalNotchSize = CGSize(width: 180, height: 32)
    @Published var collapsedHitSize = CGSize(width: 180, height: 40)
    @Published var expandedContentSize = CGSize(width: 420, height: 310)
    @Published var copiedItemID: UUID?
    @Published var copiedConversionID: String?
    @Published var clipboardSearchQuery: String = ""
    @Published var hoveredItemID: UUID?
    @Published var hoveredFileID: UUID?
    @Published var activeTab: IslandTab = .clipboard
    @Published var swipeOffset: CGFloat = 0
    @Published var isDropTargeted = false
    @Published var isHoveringIsland = false
}
