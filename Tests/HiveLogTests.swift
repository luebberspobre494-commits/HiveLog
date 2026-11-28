import XCTest
@testable import HiveLog

final class HiveLogTests: XCTestCase {
    func testVarroaPercentIsMitesPerHundredBees() {
        let record = Inspection(hiveID: UUID(), varroaCount: 9, beeSample: 300)
        XCTAssertEqual(record.varroaPercent, 3.0, accuracy: 0.0001)
    }

    func testMiteLevelThresholds() {
        XCTAssertEqual(Inspection(hiveID: UUID(), varroaCount: 3, beeSample: 300).miteLevel, .clear)
        XCTAssertEqual(Inspection(hiveID: UUID(), varroaCount: 12, beeSample: 300).miteLevel, .watch)
        XCTAssertEqual(Inspection(hiveID: UUID(), varroaCount: 21, beeSample: 300).miteLevel, .treat)
    }

    func testZeroSampleDoesNotDivideByZero() {
        let record = Inspection(hiveID: UUID(), varroaCount: 4, beeSample: 0)
        XCTAssertEqual(record.varroaPercent, 0)
    }

    func testHoneySafeDateAddsWithdrawalDays() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let treatment = Treatment(
            hiveID: UUID(),
            product: "Oxalic",
            startedOn: start,
            days: 1,
            honeyWithdrawalDays: 14
        )
        let expected = Calendar.current.date(byAdding: .day, value: 14, to: start)
        XCTAssertEqual(treatment.honeySafeOn, expected)
    }

    func testHoneyStatusCountsDown() {
        let start = Date.now.addingTimeInterval(-3 * 86_400)
        let treatment = Treatment(
            hiveID: UUID(),
            product: "Formic",
            startedOn: start,
            days: 5,
            honeyWithdrawalDays: 10
        )
        XCTAssertTrue(treatment.isRunning)
        XCTAssertEqual(treatment.daysUntilHoneySafe, 7)
    }

    func testQueenAgeFromYear() {
        let year = Calendar.current.component(.year, from: .now)
        let hive = Hive(name: "A", queenYear: year - 1)
        XCTAssertEqual(hive.queenAge, 1)
    }

    func testLastInspectionPicksNewestForHive() {
        let hive = Hive(name: "A")
        let other = Hive(name: "B")
        let old = Inspection(hiveID: hive.id, date: .now.addingTimeInterval(-10 * 86_400))
        let new = Inspection(hiveID: hive.id, date: .now)
        let foreign = Inspection(hiveID: other.id, date: .now)
        let found = Apiary.lastInspection(for: hive, in: [old, foreign, new])
        XCTAssertEqual(found?.varroaCount, new.varroaCount)
        XCTAssertEqual(found?.date, new.date)
    }
}
