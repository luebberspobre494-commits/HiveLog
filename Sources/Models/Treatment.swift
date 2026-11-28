import Foundation
import SwiftData

/// A treatment in a hive. The useful part is the withdrawal countdown: honey
/// supers cannot go back on until the product's withdrawal period has passed.
@Model
final class Treatment {
    var hiveID: UUID
    var product: String
    var startedOn: Date
    var days: Int
    var honeyWithdrawalDays: Int
    var note: String

    init(
        hiveID: UUID,
        product: String,
        startedOn: Date = .now,
        days: Int = 1,
        honeyWithdrawalDays: Int = 0,
        note: String = ""
    ) {
        self.hiveID = hiveID
        self.product = product
        self.startedOn = startedOn
        self.days = days
        self.honeyWithdrawalDays = honeyWithdrawalDays
        self.note = note
    }

    var endsOn: Date {
        Calendar.current.date(byAdding: .day, value: days, to: startedOn) ?? startedOn
    }

    /// First day the honey supers may go back on.
    var honeySafeOn: Date {
        Calendar.current.date(
            byAdding: .day,
            value: honeyWithdrawalDays,
            to: startedOn
        ) ?? startedOn
    }

    var isRunning: Bool {
        Date.now < endsOn
    }

    var daysUntilHoneySafe: Int {
        let calendar = Calendar.current
        return calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: .now),
            to: calendar.startOfDay(for: honeySafeOn)
        ).day ?? 0
    }

    var honeyStatus: String {
        if daysUntilHoneySafe > 0 {
            return "Supers off for \(daysUntilHoneySafe) more day\(daysUntilHoneySafe == 1 ? "" : "s")"
        }
        return "Supers may go back on"
    }
}
