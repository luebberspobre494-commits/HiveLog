import Foundation
import SwiftData

/// How worrying a varroa count is. The thresholds come from the usual
/// wash-count guidance rather than from a made-up number, and they drive the
/// colour of every badge in the app.
enum MiteLevel: String, CaseIterable {
    case clear
    case watch
    case treat

    var label: String {
        switch self {
        case .clear: return "Low"
        case .watch: return "Watch"
        case .treat: return "Treat now"
        }
    }

    var advice: String {
        switch self {
        case .clear: return "Under 3%. Keep sampling monthly."
        case .watch: return "3-6%. Plan a treatment before the next brood cycle."
        case .treat: return "Over 6%. Treat now; winter bees are at risk."
        }
    }
}

@Model
final class Inspection {
    var hiveID: UUID
    var date: Date
    var queenSeen: Bool
    var eggsSeen: Bool
    var broodFrames: Int
    var beeFrames: Int
    var storesFrames: Double
    var temperament: Int
    var varroaCount: Int
    var beeSample: Int
    var notes: String

    init(
        hiveID: UUID,
        date: Date = .now,
        queenSeen: Bool = false,
        eggsSeen: Bool = false,
        broodFrames: Int = 0,
        beeFrames: Int = 0,
        storesFrames: Double = 0,
        temperament: Int = 3,
        varroaCount: Int = 0,
        beeSample: Int = 300,
        notes: String = ""
    ) {
        self.hiveID = hiveID
        self.date = date
        self.queenSeen = queenSeen
        self.eggsSeen = eggsSeen
        self.broodFrames = broodFrames
        self.beeFrames = beeFrames
        self.storesFrames = storesFrames
        self.temperament = temperament
        self.varroaCount = varroaCount
        self.beeSample = beeSample
        self.notes = notes
    }

    /// Mites per hundred bees, the number beekeepers actually act on.
    var varroaPercent: Double {
        guard beeSample > 0 else { return 0 }
        return Double(varroaCount) / Double(beeSample) * 100
    }

    var miteLevel: MiteLevel {
        if varroaPercent >= 6 { return .treat }
        if varroaPercent >= 3 { return .watch }
        return .clear
    }
}
