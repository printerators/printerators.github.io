import Cadova
import Foundation
import Testing
@testable import EggPlate

private func evaluate<T: Sendable>(_ holder: EggHolder = EggHolder(), _ body: @Sendable @escaping (GeometryEvaluator, EggHolder) async -> T) async throws -> T {
    try await ModelFileGenerator.evaluate(environment: { _ in }) { evaluator in
        await body(evaluator, holder)
    }
}

private let rowPitch = 46 * 3.0.squareRoot() / 2   // 39.837

/// The holes' centres need 4 (the edge margin) + 19 (a hole's radius) = 23 from each edge, so a W × L tray has
/// W - 46 across and L - 46 along for them, and a hole every 46.
///   138 × 248, the standard tray: 92 across fits 3 in a row, 202 along fits 6 honeycomb rows 39.84 apart, so rows of
///   3, 2, 3, 2, 3, 2 make 15; a 3 × 5 grid would also make 15, and on a tie the honeycomb wins. The rows are centred:
///   the first at (248 - 5 × 39.84) / 2 = 24.41, its holes at 23, 69 and 115, the second's at 46 and 92.
@Test func `the standard tray has 15 holes in a honeycomb`() {
    let holes = EggHolder().holes
    #expect(holes.count == 15)
    let rows = Dictionary(grouping: holes) { ($0.y * 1000).rounded() }.sorted { $0.key < $1.key }.map { $0.value.map(\.x).sorted() }
    #expect(rows.map(\.count) == [3, 2, 3, 2, 3, 2])
    #expect(rows[0] == [23, 69, 115] && rows[1] == [46, 92])
    let firstY = (248 - 5 * rowPitch) / 2
    #expect(abs(holes.map(\.y).min()! - firstY) < 1e-9)
}

///   50 × 50: 4 each way fits one hole, in the middle.
///   92 × 92: 46 each way fits a 2 × 2 grid (4), where a honeycomb fits 2 + 1 = 3.
///   200 × 200: 154 each way fits a 4 × 4 grid (16), where honeycomb rows of 4, 3, 4, 3 make 14.
///   70 × 248: 24 across is not enough for two in a row, but enough to shift every other one by half a pitch (23):
///   6 rows of 1, zigzagging between x = (70 - 23) / 2 = 23.5 and 46.5, where a straight column fits 5.
@Test(arguments: [(50.0, 50.0, 1), (92.0, 92.0, 4), (200.0, 200.0, 16), (70.0, 248.0, 6)])
private func `the holes fill the tray in whichever pattern fits most`(width: Double, length: Double, count: Int) {
    let holes = EggHolder(width: width, length: length).holes
    #expect(holes.count == count, "\(width) × \(length): \(holes)")
    if count == 1 { #expect(holes == [Vector2D(25, 25)]) }
    if width == 70 { #expect(Set(holes.map(\.x)) == [23.5, 46.5]) }
}

/// For every size the sliders allow: at least one hole, every hole at least 4 from the edges and 46 from the next,
/// and a bigger tray never has fewer holes.
@Test func `every size gives holes that fit, and more room never means fewer`() {
    let e = EggHolder.edgeMargin + EggHolder.holeDiameter / 2
    for length in stride(from: 50.0, through: 300, by: 3) {
        var previous = 0
        for width in stride(from: 50.0, through: 250, by: 1) {
            let holes = EggHolder(width: width, length: length).holes
            #expect(holes.count >= 1 && holes.count >= previous, "\(width) × \(length)")
            previous = holes.count
            for (i, a) in holes.enumerated() {
                #expect(a.x >= e - 1e-9 && a.x <= width - e + 1e-9 && a.y >= e - 1e-9 && a.y <= length - e + 1e-9, "\(width) × \(length): \(a)")
                for b in holes[(i + 1)...] { #expect((a - b).magnitude >= 46 - 1e-9, "\(width) × \(length): \(a) \(b)") }
            }
        }
    }
}

/// Across the first row, 1 above the plate's bottom at 22 and below the bevels, which start 2 under the top at 26: in
/// at the edge, then each hole of 38 round 23, 69 and 115: 4 to 42, 50 to 88, 96 to 134, and out at 138. Across the
/// second row, its two holes round 46 and 92: 27 to 65 and 73 to 111.
@Test func `the holes are 38 across, 46 apart, and alternate rows of 3 and 2`() async throws {
    let first = (248 - 5 * rowPitch) / 2
    let (row1, row2) = try await evaluate { e, holder in
        (await e.surfaces(of: holder, from: Vector3D(-10, first, 23), in: .positiveX).map(\.position.x),
         await e.surfaces(of: holder, from: Vector3D(-10, first + rowPitch, 23), in: .positiveX).map(\.position.x))
    }
    let expected1: [Double] = [0, 4, 42, 50, 88, 96, 134, 138], expected2: [Double] = [0, 27, 65, 73, 111, 138]
    #expect(row1.count == 8 && zip(row1, expected1).allSatisfy { abs($0 - $1) < 0.05 }, "\(row1)")
    #expect(row2.count == 6 && zip(row2, expected2).allSatisfy { abs($0 - $1) < 0.05 }, "\(row2)")
}

/// Half a millimetre under the top, 1.5 into the bevel, a hole is 1.5 × 3 / 2 / 2 = 1.125 wider each side: the first
/// one runs from 23 - 20.125 = 2.875 to 43.125.
@Test func `the holes widen at the top, so an egg settles`() async throws {
    let xs = try await evaluate { e, holder in
        await e.surfaces(of: holder, from: Vector3D(-10, (248 - 5 * rowPitch) / 2, 25.5), in: .positiveX).map(\.position.x)
    }
    #expect(abs(xs[1] - 2.875) < 0.1 && abs(xs[2] - 43.125) < 0.1, "\(xs)")
}

/// Down between the first two holes the plate is 4 thick, from 26 to 22, with nothing under it; down by the long side,
/// 2 in, the rail runs from the plate to the table.
@Test func `the plate is 4 thick and stands on rails`() async throws {
    let first = (248 - 5 * rowPitch) / 2
    let (web, rail) = try await evaluate { e, holder in
        (await e.surfaces(of: holder, from: Vector3D(46, first, 100), in: .negativeZ).map(\.position.z),
         await e.surfaces(of: holder, from: Vector3D(2, 124, 100), in: .negativeZ).map(\.position.z))
    }
    #expect(web.count == 2 && abs(web[0] - 26) < 0.001 && abs(web[1] - 22) < 0.001, "\(web)")
    #expect(rail.count == 2 && abs(rail[0] - 26) < 0.001 && abs(rail[1]) < 0.001, "\(rail)")
}

/// The plate is 4 thick up to 160 wide, then thickens evenly to 6 at 250, in whole 0.2 layers: 205 wide is half way,
/// 5; 170 wide is 4 + 2 × 10 / 90 = 4.22, so 4.2; and 250 wide, the widest, is 6. Between two holes of the widest tray's
/// first row, the plate runs from its top at 26 down 6, to 20.
@Test(arguments: [(50.0, 4.0), (138.0, 4.0), (160.0, 4.0), (170.0, 4.2), (205.0, 5.0), (250.0, 6.0)])
private func `wider trays have a thicker plate`(width: Double, thickness: Double) {
    #expect(abs(EggHolder(width: width).plateThickness - thickness) < 1e-9, "\(width)")
}

@Test func `the widest tray's plate is 6 thick`() async throws {
    let holder = EggHolder(width: 250)
    let hole = holder.holes.min { ($0.y, $0.x) < ($1.y, $1.x) }!
    let zs = try await evaluate(holder) { e, holder in
        await e.surfaces(of: holder, from: Vector3D(hole.x + 23, hole.y, 100), in: .negativeZ).map(\.position.z)
    }
    #expect(zs.count == 2 && abs(zs[0] - 26) < 0.001 && abs(zs[1] - 20) < 0.001, "\(zs)")
}

/// The smallest and largest of each setting: one solid, the size it was asked for, and as it prints, the plate on the
/// bed and the rails up.
@Test func `the extremes of every setting give a working holder`() async throws {
    for width in [50.0, 250] { for length in [50.0, 300] { for height in [26.0, 60] {
        let holder = EggHolder(width: width, length: length, height: height)
        let (pieces, box, plateDown) = try await evaluate(holder) { e, holder in
            (await e.components(of: holder.printable).count, await e.bounds(of: holder.printable),
             await e.surfaces(of: holder.printable, from: Vector3D(width / 2, 1, 100), in: .negativeZ).map(\.position.z))
        }
        let b = try #require(box)
        #expect(pieces == 1, "\(width) × \(length) × \(height)")
        #expect(abs(b.size.x - width) < 0.001 && abs(b.size.y - length) < 0.001 && abs(b.size.z - height) < 0.001, "\(b)")
        #expect(abs(b.minimum.z) < 0.001 && abs((plateDown.last ?? -1)) < 0.001, "the plate is on the bed: \(plateDown)")
    } } }
}
