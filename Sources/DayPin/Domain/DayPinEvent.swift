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
