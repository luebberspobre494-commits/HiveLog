import Foundation

/// Small pure helpers so the views stay readable and the maths is testable.
enum Apiary {
    /// An inspection older than this is worth flagging: two weeks is the usual
    /// swarm-season rhythm.
    static let inspectionIntervalDays = 14

    static func days(since date: Date, now: Date = .now) -> Int {
        let calendar = Calendar.current
        return calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: date),
            to: calendar.startOfDay(for: now)
        ).day ?? 0
    }

    static func lastInspection(for hive: Hive, in all: [Inspection]) -> Inspection? {
        all.filter { $0.hiveID == hive.id }.max { $0.date < $1.date }
    }
}
