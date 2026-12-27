import SwiftUI

struct HeaderIconButton: View {
    let systemName: String
    let helpText: String
    @ObservedObject var settings: AppSettings
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(settings.secondaryTextColor)
                .frame(width: HitTargetMetrics.headerButtonSize, height: HitTargetMetrics.headerButtonSize)
                .background(settings.controlFillColor, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(helpText)
    }
}
