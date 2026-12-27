import SwiftUI

struct FocusTabView: View {
    @ObservedObject var timerService: FocusTimerService
    @ObservedObject var calendarService: CalendarEventsService
    @ObservedObject var settings: AppSettings

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                timerCard
                calendarCard
            }
            .padding(12)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .onAppear {
            calendarService.refreshIfAuthorized()
        }
    }

    private var timerCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(settings.controlFillColor, lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: timerService.progress)
                        .stroke(settings.accentColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.3), value: timerService.progress)
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(timerService.formattedRemaining)
                        .font(.system(size: 20, weight: .semibold, design: .monospaced))
                        .foregroundStyle(settings.primaryTextColor)

                    if timerService.didFinish {
                        Text(settings.tr(.done))
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(settings.accentColor)
                    }
                }

                Spacer()

                HStack(spacing: 6) {
                    Button(action: timerService.toggle) {
                        Image(systemName: timerService.isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(settings.isLightTheme ? Color.white : Color.black.opacity(0.9))
                            .frame(width: HitTargetMetrics.mediaOrTimerPrimarySize, height: HitTargetMetrics.mediaOrTimerPrimarySize)
                            .background(settings.accentColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Button(action: timerService.reset) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(settings.secondaryTextColor)
                            .frame(width: HitTargetMetrics.mediaOrTimerSecondarySize, height: HitTargetMetrics.mediaOrTimerSecondarySize)
                            .background(settings.controlFillColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 6) {
                ForEach(FocusTimerService.presetMinutes, id: \.self) { minutes in
                    let isActive = timerService.totalSeconds == minutes * 60
                    Button {
                        timerService.selectPreset(minutes: minutes)
                    } label: {
                        Text("\(minutes) \(settings.tr(.unitMinuteShort))")
                            .font(.system(size: 10.5, weight: isActive ? .semibold : .regular))
                            .foregroundStyle(isActive ? settings.primaryTextColor : settings.secondaryTextColor)
                            .frame(maxWidth: .infinity, minHeight: HitTargetMetrics.minimumInteractiveSize)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(isActive ? settings.accentColor.opacity(0.22) : settings.controlFillColor.opacity(0.7))
                            )
                            .contentShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(11)
        .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var calendarCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(settings.accentColor)
                Text(settings.tr(.events))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(settings.primaryTextColor)
                Spacer()
            }

            if !calendarService.hasAccess {
                Button {
                    calendarService.requestAccess()
                } label: {
                    Text(settings.tr(.connectCalendar))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(settings.primaryTextColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity, minHeight: HitTargetMetrics.minimumInteractiveSize)
                        .background(settings.controlFillColor, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            } else if calendarService.events.isEmpty {
                Text(settings.tr(.noUpcomingEvents))
                    .font(.system(size: 11))
                    .foregroundStyle(settings.mutedTextColor)
                    .padding(.vertical, 4)
            } else {
                ForEach(calendarService.events) { event in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(event.color.color)
                            .frame(width: 7, height: 7)

                        Text(event.title)
                            .font(.system(size: 11))
                            .foregroundStyle(settings.primaryTextColor)
                            .lineLimit(1)

                        Spacer()

                        Text("\(event.dayLabel(language: settings.appLanguage)) · \(event.timeLabel(language: settings.appLanguage))")
                            .font(.system(size: 9.5, design: .rounded))
                            .foregroundStyle(settings.mutedTextColor)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(11)
        .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
