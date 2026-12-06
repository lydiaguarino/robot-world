import XCTest
@testable import RobotWorld

final class GardenTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_000_000)
    private func bed(seconds: TimeInterval = 10, planted: Date? = nil) -> GardenBed {
        GardenBed(id: 0, crop: .carrot, position: .zero, secondsPerStage: seconds, plantedAt: planted)
    }

    func testUnplantedBedShowsSeeds() {
        XCTAssertEqual(bed().stage(at: start.addingTimeInterval(1000)), 0)
    }

    func testGrowsOneStageAtATime() {
        let b = bed(planted: start)
        XCTAssertEqual(b.stage(at: start), 0)
        XCTAssertEqual(b.stage(at: start.addingTimeInterval(9.9)), 0)
        XCTAssertEqual(b.stage(at: start.addingTimeInterval(10)), 1)
        XCTAssertEqual(b.stage(at: start.addingTimeInterval(35)), 3)
        XCTAssertEqual(b.stage(at: start.addingTimeInterval(59.9)), 5)
        XCTAssertEqual(b.stage(at: start.addingTimeInterval(60)), 6)
    }

    func testRipeCropsStayRipe() {
        let b = bed(planted: start)
        XCTAssertTrue(b.isRipe(at: start.addingTimeInterval(60)))
        XCTAssertEqual(b.stage(at: start.addingTimeInterval(100_000)), Crop.ripeStage)
        XCTAssertFalse(b.isRipe(at: start.addingTimeInterval(59)))
    }

    func testTimeGoingBackwardsDoesNotBreakIt() {
        XCTAssertEqual(bed(planted: start).stage(at: start.addingTimeInterval(-50)), 0)
    }

    func testGardenHasSixDifferentCropsAtDifferentSpeeds() {
        let garden = Garden(secondsPerStage: 10)
        XCTAssertEqual(garden.beds.count, 6)
        XCTAssertEqual(Set(garden.beds.map(\.crop)).count, 6)
        XCTAssertEqual(Set(garden.beds.map(\.secondsPerStage)).count, 6, "each crop has its own pace")
        XCTAssertEqual(Set(garden.beds.map(\.id)).count, 6)
    }

    func testBedsAreOnThePictureAndApart() {
        let beds = Garden().beds
        for a in beds {
            XCTAssertTrue((0.1...0.9).contains(a.position.x) && (0.1...0.9).contains(a.position.y))
            for b in beds where a.id < b.id { XCTAssertNotEqual(a.position, b.position) }
        }
    }

    func testPlantAllStartsGrowthOnceAndLeavesGrowingBedsAlone() {
        let garden = Garden(secondsPerStage: 10)
        garden.plantAll(at: start)
        let later = start.addingTimeInterval(500)
        garden.plantAll(at: later)   // visiting again must not restart the crops
        XCTAssertTrue(garden.beds.allSatisfy { $0.plantedAt == start })
        XCTAssertTrue(garden.beds.allSatisfy { $0.isRipe(at: later) })
    }

    func testGardenStartsUnplanted() {
        XCTAssertTrue(Garden().beds.allSatisfy { $0.plantedAt == nil })
    }
}
