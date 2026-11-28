import Foundation
import SwiftData

/// One colony in one box. Everything is local: no account, no sync.
@Model
final class Hive {
    /// Stable identifier so inspections and treatments can point back at a hive
    /// without SwiftData relationships (which complicate migrations).
    var id: UUID = UUID()
    var name: String
    var site: String
    var installedOn: Date
    var queenYear: Int
    var queenMarked: Bool
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        site: String = "",
        installedOn: Date = .now,
        queenYear: Int = Calendar.current.component(.year, from: .now),
        queenMarked: Bool = false,
        notes: String = ""
    ) {
        self.id = id
        self.name = name
        self.site = site
        self.installedOn = installedOn
        self.queenYear = queenYear
        self.queenMarked = queenMarked
        self.notes = notes
        self.createdAt = .now
    }

    /// Queens are usually superseded or replaced after two seasons.
    var queenAge: Int {
        max(0, Calendar.current.component(.year, from: .now) - queenYear)
    }

    var queenAgeNote: String {
        switch queenAge {
        case 0: return "This year's queen"
        case 1: return "Second season"
        default: return "Third season or older - plan a requeen"
        }
    }
}
