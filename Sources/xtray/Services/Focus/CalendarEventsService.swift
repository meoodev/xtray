import AppKit
import EventKit
import Foundation
import SwiftUI

struct UpcomingCalendarEvent: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let startDate: Date
    let isAllDay: Bool
    let color: RGBAColor

    var timeLabel: String {
        timeLabel(language: .ru)
    }

    func timeLabel(language: AppLanguage) -> String {
        if isAllDay { return L10n.string(for: .calendarAllDay, language: language) }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: startDate)
    }

    var dayLabel: String {
        dayLabel(language: .ru)
    }

    func dayLabel(language: AppLanguage) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(startDate) { return L10n.string(for: .calendarToday, language: language) }
        if cal.isDateInTomorrow(startDate) { return L10n.string(for: .calendarTomorrow, language: language) }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: language == .en ? "en_US" : "ru_RU")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: startDate)
    }
}

@MainActor
final class CalendarEventsService: ObservableObject {
    @Published private(set) var events: [UpcomingCalendarEvent] = []
    @Published private(set) var authorizationStatus: EKAuthorizationStatus = EKEventStore.authorizationStatus(for: .event)

    private let store = EKEventStore()

    var hasAccess: Bool {
        authorizationStatus == .fullAccess
    }

    func refreshIfAuthorized() {
        authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        guard hasAccess else { return }
        loadUpcomingEvents()
    }

    func requestAccess() {
        store.requestFullAccessToEvents { [weak self] granted, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.authorizationStatus = EKEventStore.authorizationStatus(for: .event)
                if granted {
                    self.loadUpcomingEvents()
                }
            }
        }
    }

    private func loadUpcomingEvents() {
        let now = Date.now
        guard let end = Calendar.current.date(byAdding: .day, value: 3, to: now) else { return }
        let predicate = store.predicateForEvents(withStart: now, end: end, calendars: nil)
        let fetched = store.events(matching: predicate)
            .sorted { $0.startDate < $1.startDate }
            .prefix(6)

        events = fetched.map { event in
            let rgba = event.calendar.cgColor
                .flatMap { NSColor(cgColor: $0) }
                .map { RGBAColor(color: Color(nsColor: $0)) }
                ?? RGBAColor(red: 0.48, green: 0.67, blue: 0.90, alpha: 1)

            return UpcomingCalendarEvent(
                id: event.eventIdentifier ?? UUID().uuidString,
                title: event.title ?? "Событие",
                startDate: event.startDate,
                isAllDay: event.isAllDay,
                color: rgba
            )
        }
    }
}
