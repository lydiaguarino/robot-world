import XCTest
@testable import RobotWorld

final class LitterFieldTests: XCTestCase {
    private let zones = [
        PictureZone(minU: 0.26, maxU: 0.74, minV: 0.22, maxV: 0.55),
        PictureZone(minU: 0.43, maxU: 0.57, minV: 0.58, maxV: 0.74),
    ]

    private func field(count: Int = 8, seed: UInt64 = 1) -> LitterField {
        LitterField(count: count, zones: zones, seed: seed)
    }

    private func isInZones(_ p: CGPoint) -> Bool { zones.contains { $0.contains(p) } }

    func testPiecesStartInsideTheZones() {
        for seed in 1...20 as ClosedRange<UInt64> {
            for piece in field(seed: seed).pieces { XCTAssertTrue(isInZones(piece.position), "seed \(seed): \(piece)") }
        }
    }

    func testRequestedNumberOfPiecesWithDistinctKinds() {
        let f = field(count: 8)
        XCTAssertEqual(f.pieces.count, 8)
        XCTAssertEqual(Set(f.pieces.map(\.kind)).count, 8, "no two pieces look the same")
        XCTAssertEqual(f.pieces.map(\.id), Array(0..<8))
    }

    func testPiecesAreNotOnTopOfEachOther() {
        for seed in 1...20 as ClosedRange<UInt64> {
            let f = field(seed: seed)
            for a in f.pieces { for b in f.pieces where a.id < b.id {
                XCTAssertGreaterThanOrEqual(LitterField.distance(a.position, b.position), f.minSpacing, "seed \(seed): \(a.id) and \(b.id)")
            } }
        }
    }

    func testSameSeedGivesTheSameLitter() {
        XCTAssertEqual(field(seed: 7).pieces, field(seed: 7).pieces)
        XCTAssertNotEqual(field(seed: 7).pieces, field(seed: 8).pieces)
    }

    func testRelocateMovesJustThatPieceFarEnough() {
        for seed in 1...20 as ClosedRange<UInt64> {
            let f = field(seed: seed)
            let before = f.pieces
            let moved = f.relocate(id: 3)
            XCTAssertNotNil(moved)
            XCTAssertEqual(f.pieces.count, before.count)
            XCTAssertGreaterThanOrEqual(LitterField.distance(before[3].position, f.pieces[3].position), f.minMove, "seed \(seed)")
            XCTAssertTrue(isInZones(f.pieces[3].position))
            XCTAssertEqual(f.pieces[3].kind, before[3].kind, "it is the same piece, in a new place")
            for i in before.indices where i != 3 { XCTAssertEqual(f.pieces[i], before[i], "only piece 3 moves") }
        }
    }

    func testRelocatedPieceKeepsItsDistanceFromOthers() {
        let f = field(seed: 5)
        for _ in 0..<50 {
            f.relocate(id: 0)
            for other in f.pieces where other.id != 0 {
                XCTAssertGreaterThanOrEqual(LitterField.distance(f.pieces[0].position, other.position), f.minSpacing)
            }
        }
    }

    func testUnknownPieceIsIgnored() {
        XCTAssertNil(field().relocate(id: 99))
    }

    func testTooCrowdedZonesStillFinish() {
        let tiny = [PictureZone(minU: 0.5, maxU: 0.51, minV: 0.5, maxV: 0.51)]
        let f = LitterField(count: 5, zones: tiny, seed: 1)
        XCTAssertEqual(f.pieces.count, 5)
        XCTAssertNotNil(f.relocate(id: 0))
    }
}
