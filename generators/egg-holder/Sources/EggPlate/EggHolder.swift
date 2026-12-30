import Cadova
import Foundation

/// A tray that holds eggs upright: a plate with a hole for each egg, standing on two rails along its long sides, so
/// the eggs hang through the holes with room under them.
///
/// It is drawn standing, with the plate's bottom left corner at x = 0, y = 0, x across the width and y along the length.
/// It prints upside down, plate on the bed, so the plate needs no supports (`printable`).
public struct EggHolder: Geometry3D {
    public static let holeDiameter = 38.0
    /// Centre to centre, leaving 8 mm of plate between two holes
    public static let pitch = 46.0
    /// Between rows of a honeycomb: the height of the triangle that three neighbouring holes make
    public static let rowPitch = pitch * 3.0.squareRoot() / 2
    /// The plate is this thick up to `thinPlateWidth` wide, and thickens evenly to `thickPlate` at `thickPlateWidth`.
    /// It spans the width between the rails, so a wide tray full of eggs would sag: about 2 mm in the middle at 250 wide
    /// and 4 thick, where 6 thick sags a third of that. A sag falls with the thickness cubed.
    public static let thinPlate = 4.0
    public static let thickPlate = 6.0
    public static let thinPlateWidth = 160.0
    public static let thickPlateWidth = 250.0
    /// The plate's thickness is a whole number of these, a common layer height
    public static let layer = 0.2
    public static let cornerRadius = 10.0
    public static let chamfer = 0.8
    /// Each hole widens by this much across, over the top `bevelDepth`, so an egg settles in it
    public static let bevel = 3.0
    public static let bevelDepth = 2.0
    public static let railWidth = 3.5
    /// From the plate's long sides to the rails
    public static let railInset = 0.25
    /// From the plate's ends to the rails' ends, clear of the rounded corners
    public static let railEndInset = 12.0
    /// The rails go this far up into the plate, so they are one solid with it
    static let railOverlap = 0.5
    /// From the plate's edge to the nearest hole: just past the rails, so no hole is over a rail
    public static let edgeMargin = railInset + railWidth + 0.25

    public var width: Double
    public var length: Double
    /// From the table to the top of the plate
    public var height: Double

    public init(width: Double = 138, length: Double = 248, height: Double = 26) {
        self.width = width
        self.length = length
        self.height = height
    }

    /// Thicker for wider trays, so a full one stays flat; see `thinPlate`
    public var plateThickness: Double {
        let fraction = min(max((width - Self.thinPlateWidth) / (Self.thickPlateWidth - Self.thinPlateWidth), 0), 1)
        let raw = Self.thinPlate + (Self.thickPlate - Self.thinPlate) * fraction
        return (raw / Self.layer).rounded() * Self.layer
    }

    public var legHeight: Double { height - plateThickness }

    /// The holes' centres. As many as fit with `edgeMargin` all round and `pitch` between them, in whichever of three
    /// patterns fits most: a honeycomb whose rows alternate between n and n - 1 holes, centred; a honeycomb whose rows
    /// all have the same number, every other one shifted by half a pitch; or a square grid. On a tie the first wins.
    public var holes: [Vector2D] {
        let p = Self.pitch, d = Self.holeDiameter, e = Self.edgeMargin
        // The room the centres have, across and along
        let across = width - 2 * e - d, along = length - 2 * e - d
        guard across >= 0, along >= 0 else { return [] }
        let columns = Int((across / p).rounded(.down)) + 1
        let honeycombRows = Int((along / Self.rowPitch).rounded(.down)) + 1
        let gridRows = Int((along / p).rounded(.down)) + 1

        // Rows of x positions, row by row, and the step between rows
        var candidates: [([[Double]], Double)] = []
        let centred = { (count: Int) in (0..<count).map { (self.width - Double(count - 1) * p) / 2 + Double($0) * p } }
        if columns >= 2 {
            candidates.append(((0..<honeycombRows).map { centred($0.isMultiple(of: 2) ? columns : columns - 1) }, Self.rowPitch))
        }
        if across >= p / 2 {
            let perRow = Int(((across - p / 2) / p).rounded(.down)) + 1
            let start = (width - Double(perRow - 1) * p - p / 2) / 2
            candidates.append(((0..<honeycombRows).map { row in
                (0..<perRow).map { start + Double($0) * p + (row.isMultiple(of: 2) ? 0 : p / 2) }
            }, Self.rowPitch))
        }
        candidates.append(((0..<gridRows).map { _ in centred(columns) }, p))

        let count = { (c: ([[Double]], Double)) in c.0.reduce(0) { $0 + $1.count } }
        let most = candidates.map(count).max()!
        let (rows, step) = candidates.first { count($0) == most }!
        let startY = (length - Double(rows.count - 1) * step) / 2
        return rows.enumerated().flatMap { index, xs in xs.map { Vector2D($0, startY + Double(index) * step) } }
    }

    public var body: any Geometry3D {
        let t = plateThickness, d = Self.holeDiameter
        let railLength = length - 2 * Self.railEndInset

        Rectangle(x: width, y: length)
            .rounded(radius: Self.cornerRadius)
            .extruded(height: t, topEdge: .chamfer(depth: Self.chamfer), bottomEdge: .chamfer(depth: Self.chamfer))
            .subtracting {
                for hole in holes {
                    Cylinder(diameter: d, height: t + 2)
                        .translated(x: hole.x, y: hole.y, z: -1)
                    // The bevel round the top, running out above the plate so its edge is clean
                    Cylinder(bottomDiameter: d, topDiameter: d + Self.bevel * 1.05, height: Self.bevelDepth * 1.05)
                        .translated(x: hole.x, y: hole.y, z: t - Self.bevelDepth)
                }
            }
            .translated(z: legHeight)
            .adding {
                for x in [Self.railInset, width - Self.railInset - Self.railWidth] {
                    Box(x: Self.railWidth, y: railLength, z: legHeight + Self.railOverlap)
                        .translated(x: x, y: Self.railEndInset)
                }
            }
    }

    /// Upside down and back in place, plate on the bed, as it prints
    public var printable: any Geometry3D {
        self.rotated(x: 180°).translated(y: length, z: height)
    }
}
