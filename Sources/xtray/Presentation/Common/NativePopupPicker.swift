import AppKit
import SwiftUI

/// Standard native macOS dropdown (`NSPopUpButton`) wrapped for SwiftUI.
/// Opens its menu explicitly on `mouseDown` so it works reliably both inside
/// `IslandPanel` (borderless non-activating `NSPanel`) and `SettingsWindow`
/// (`isMovableByWindowBackground = true`).
struct NativePopupPicker<Option: Hashable>: NSViewRepresentable {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    var swatchColor: ((Option) -> NSColor)? = nil
    var controlSize: NSControl.ControlSize = .regular
    var width: CGFloat? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> FirstMousePopUpButton {
        let button = FirstMousePopUpButton(frame: .zero, pullsDown: false)
        button.controlSize = controlSize
        button.font = NSFont.systemFont(ofSize: controlSize == .small ? 11.5 : 12.5)
        button.setContentHuggingPriority(.defaultLow, for: .horizontal)
        button.setContentCompressionResistancePriority(.required, for: .horizontal)
        if let width {
            button.widthAnchor.constraint(equalToConstant: width).isActive = true
        }
        syncItems(button, coordinator: context.coordinator)
        return button
    }

    func updateNSView(_ nsView: FirstMousePopUpButton, context: Context) {
        context.coordinator.parent = self
        nsView.controlSize = controlSize
        nsView.font = NSFont.systemFont(ofSize: controlSize == .small ? 11.5 : 12.5)
        syncItems(nsView, coordinator: context.coordinator)
    }

    private func syncItems(_ button: NSPopUpButton, coordinator: Coordinator) {
        let titles = options.map { title($0) }
        if button.itemTitles != titles {
            button.removeAllItems()
            for (index, option) in options.enumerated() {
                let menuItem = NSMenuItem(
                    title: title(option),
                    action: #selector(Coordinator.itemPicked(_:)),
                    keyEquivalent: ""
                )
                menuItem.target = coordinator
                menuItem.tag = index
                if let color = swatchColor?(option) {
                    menuItem.image = Self.makeSwatchImage(color: color, diameter: 10)
                }
                button.menu?.addItem(menuItem)
            }
        } else if let swatchColor, let menu = button.menu, menu.numberOfItems == options.count {
            for (index, option) in options.enumerated() {
                let item = menu.item(at: index)
                item?.target = coordinator
                item?.action = #selector(Coordinator.itemPicked(_:))
                item?.tag = index
                item?.image = Self.makeSwatchImage(color: swatchColor(option), diameter: 10)
            }
        }

        if let index = options.firstIndex(of: selection), button.indexOfSelectedItem != index {
            button.selectItem(at: index)
        }
    }

    @MainActor
    private static func makeSwatchImage(color: NSColor, diameter: CGFloat) -> NSImage {
        let logical = NSSize(width: diameter + 2, height: diameter + 2)
        return AppIconGenerator.renderBitmap(pixelSize: 24, logicalSize: logical) { bounds in
            let path = NSBezierPath(ovalIn: bounds.insetBy(dx: 1, dy: 1))
            color.setFill()
            path.fill()
            NSColor.white.withAlphaComponent(0.28).setStroke()
            path.lineWidth = 0.75
            path.stroke()
        }
    }

    final class Coordinator: NSObject {
        var parent: NativePopupPicker

        init(_ parent: NativePopupPicker) {
            self.parent = parent
        }

        @MainActor @objc func itemPicked(_ sender: NSMenuItem) {
            let index = sender.tag
            guard index >= 0, index < parent.options.count else { return }
            parent.selection = parent.options[index]
        }
    }
}

final class FirstMousePopUpButton: NSPopUpButton {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override var mouseDownCanMoveWindow: Bool {
        false
    }

    override func mouseDown(with event: NSEvent) {
        guard isEnabled, let menu = self.menu, !menu.items.isEmpty else {
            super.mouseDown(with: event)
            return
        }
        if let window, window.canBecomeKey, !window.isKeyWindow {
            window.makeKey()
        }
        let selected = selectedItem ?? menu.items.first
        let anchor = NSPoint(x: 0, y: isFlipped ? bounds.height : 0)
        highlight(true)
        menu.popUp(positioning: selected, at: anchor, in: self)
        highlight(false)
    }
}
