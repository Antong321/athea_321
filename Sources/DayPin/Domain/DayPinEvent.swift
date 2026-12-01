import Foundation

struct DayPinEvent: Codable, Identifiable, Equatable {
    var id: UUID
    var title: String
    var symbol: String
    var date: Date
    var isPinned: Bool
    var createdAt: Date

    init(id: UUID = UUID(), title: String, symbol: String = "📌", date: Date,
         isPinned: Bool = false, createdAt: Date = .now) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.date = date
        self.isPinned = isPinned
        self.createdAt = createdAt
    }
}

enum DayPinDateEngine {
    static func dayDistance(to target: Date, from reference: Date = .now,
                            calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: reference)
        let end = calendar.startOfDay(for: target)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    static func label(for target: Date, from reference: Date = .now,
                      calendar: Calendar = .current) -> String {
        let distance = dayDistance(to: target, from: reference, calendar: calendar)
        if distance == 0 { return "今天" }
        return distance > 0 ? "还有 \(distance) 天" : "已过去 \(-distance) 天"
    }
}

enum CountdownFormat: Int, CaseIterable {
    case days, weeks, calendar, targetDate

    static let preferenceKey = "statusCountdownFormatV2"

    static var saved: Self {
        Self(rawValue: UserDefaults.standard.integer(forKey: preferenceKey)) ?? .days
    }

    var next: Self {
        Self.allCases[(rawValue + 1) % Self.allCases.count]
    }

    func text(for target: Date, from now: Date = .now, calendar: Calendar = .current) -> String {
        if self == .targetDate {
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.timeZone = calendar.timeZone
            formatter.dateFormat = "yyyy/MM/dd"
            return formatter.string(from: target)
        }
        let days = DayPinDateEngine.dayDistance(to: target, from: now, calendar: calendar)
        guard days != 0 else { return "今天" }
        let direction = days > 0 ? "−" : "+"
        switch self {
        case .days:
            return "\(direction)\(abs(days))天"
        case .weeks:
            return "\(direction)\(abs(days) / 7)周\(abs(days) % 7)天"
        case .calendar:
            let start = calendar.startOfDay(for: min(now, target))
            let end = calendar.startOfDay(for: max(now, target))
            let parts = calendar.dateComponents([.year, .month, .day], from: start, to: end)
            let units = [(parts.year, "年"), (parts.month, "月"), (parts.day, "天")]
                .compactMap { value, unit in value.flatMap { $0 > 0 ? "\($0)\(unit)" : nil } }
            return direction + units.joined()
        case .targetDate:
            return ""
        }
    }
}
