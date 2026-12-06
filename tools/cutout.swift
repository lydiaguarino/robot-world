// Cuts a sprite sheet with a transparent background into one image per sprite and installs
// them in the asset catalog.
//
//   swiftc -O tools/cutout.swift -o /tmp/cutout
//   /tmp/cutout <sheet.png> <prefix> [--join N] [--small A] [--attach D] [--min AREA] [--alpha 0-255] [--only r_c,r_c] [--contact out.png]
//
// Sprites are found as connected shapes (--join pixels of gap are bridged, default 4). Small
// fragments (under --small pixels, default 2500) such as crumbs and glass shards are attached to
// the nearest bigger shape within --attach pixels (default 30). Shapes smaller than --min
// pixels (default 400) are specks and are dropped. Pixels less opaque than --alpha (default 128)
// count as empty, which ignores faint glow around sprites. Sprites are sorted into rows (top to bottom),
// then left to right, and saved as image sets <prefix>_<row>_<col> (counting from 1) in
// RobotWorld/Resources/Art.xcassets. --only saves just those, e.g. --only 2_1. Pixels that
// belong to a neighboring sprite are made transparent, so nothing bleeds in. --contact writes a
// picture of all the sprites in reading order, for checking.

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
guard args.count >= 3 else { print("usage: cutout <sheet.png> <prefix> [--join N] [--small A] [--attach D] [--min AREA] [--alpha 0-255] [--only r_c,...] [--contact out.png]"); exit(1) }
let input = args[1], prefix = args[2]
func option(_ name: String) -> String? { args.firstIndex(of: name).flatMap { args.indices.contains($0 + 1) ? args[$0 + 1] : nil } }
let join = Int(option("--join") ?? "4")!
let smallArea = Int(option("--small") ?? "2500")!
let attachDistance = Double(option("--attach") ?? "30")!
let threshold = UInt8(option("--alpha") ?? "128")!
let minArea = Int(option("--min") ?? "400")!
let only = option("--only").map { Set($0.split(separator: ",").map(String.init)) }
let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let catalog = root.appendingPathComponent("RobotWorld/Resources/Art.xcassets")

// MARK: - Load

guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: input) as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("cannot open \(input)") }
let w = image.width, h = image.height
var pixels = [UInt8](repeating: 0, count: w * h * 4)   // RGBA, premultiplied
let space = CGColorSpaceCreateDeviceRGB()
pixels.withUnsafeMutableBytes { buffer in
    let context = CGContext(data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
}
func alpha(_ x: Int, _ y: Int) -> UInt8 { pixels[(y * w + x) * 4 + 3] }

// MARK: - Find shapes on a coarse grid (cells of 4 px), grown by `join` so fragments merge

let cell = 4
let cw = (w + cell - 1) / cell, ch = (h + cell - 1) / cell
var solid = [Bool](repeating: false, count: cw * ch)
for y in 0..<h { for x in 0..<w where alpha(x, y) > threshold { solid[(y / cell) * cw + x / cell] = true } }

let grow = join / cell   // join 0..3 means: do not bridge gaps
var grown = [Bool](repeating: false, count: cw * ch)
for cy in 0..<ch { for cx in 0..<cw where solid[cy * cw + cx] {
    for dy in -grow...grow { for dx in -grow...grow {
        let nx = cx + dx, ny = cy + dy
        if nx >= 0, ny >= 0, nx < cw, ny < ch { grown[ny * cw + nx] = true }
    } }
} }

var label = [Int](repeating: -1, count: cw * ch)
var groupCount = 0
for start in 0..<(cw * ch) where grown[start] && label[start] < 0 {
    var stack = [start]
    label[start] = groupCount
    while let i = stack.popLast() {
        let cx = i % cw, cy = i / cw
        for (nx, ny) in [(cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)] where nx >= 0 && ny >= 0 && nx < cw && ny < ch {
            let j = ny * cw + nx
            if grown[j], label[j] < 0 { label[j] = groupCount; stack.append(j) }
        }
    }
    groupCount += 1
}

struct Sprite { var minX = Int.max, minY = Int.max, maxX = -1, maxY = -1, area = 0, group = 0 }
var sprites = (0..<groupCount).map { Sprite(group: $0) }
for y in 0..<h { for x in 0..<w where alpha(x, y) > threshold {
    let g = label[(y / cell) * cw + x / cell]
    sprites[g].minX = min(sprites[g].minX, x); sprites[g].maxX = max(sprites[g].maxX, x)
    sprites[g].minY = min(sprites[g].minY, y); sprites[g].maxY = max(sprites[g].maxY, y)
    sprites[g].area += 1
} }

// Attach small fragments (crumbs, glass shards) to the nearest bigger shape close by.
var parent = Array(0..<groupCount)
func find(_ g: Int) -> Int { var g = g; while parent[g] != g { g = parent[g] }; return g }
func gap(_ a: Sprite, _ b: Sprite) -> Double {
    let dx = max(0, max(a.minX - b.maxX, b.minX - a.maxX)), dy = max(0, max(a.minY - b.maxY, b.minY - a.maxY))
    return (Double(dx * dx + dy * dy)).squareRoot()
}
for i in sprites.indices.sorted(by: { sprites[$0].area < sprites[$1].area }) where sprites[i].area > 0 && sprites[i].area < smallArea {
    var best: Int?, bestGap = attachDistance
    for j in sprites.indices where j != i && find(j) == j && sprites[j].area > sprites[i].area {
        let g = gap(sprites[i], sprites[j])
        if g <= bestGap { best = j; bestGap = g }
    }
    guard let j = best else { continue }
    parent[sprites[i].group] = sprites[j].group
    sprites[j].minX = min(sprites[j].minX, sprites[i].minX); sprites[j].maxX = max(sprites[j].maxX, sprites[i].maxX)
    sprites[j].minY = min(sprites[j].minY, sprites[i].minY); sprites[j].maxY = max(sprites[j].maxY, sprites[i].maxY)
    sprites[j].area += sprites[i].area
    sprites[i].area = 0
}
sprites = sprites.filter { $0.area >= minArea }

// MARK: - Reading order: rows top to bottom, then left to right

let heights = sprites.map { $0.maxY - $0.minY }.sorted()
let rowTolerance = Double(heights[heights.count / 2]) * 0.6
sprites.sort { ($0.minY + $0.maxY) < ($1.minY + $1.maxY) }
var rows: [[Sprite]] = []
for s in sprites {
    let centerY = Double(s.minY + s.maxY) / 2
    if let last = rows.last, abs(centerY - last.map { Double($0.minY + $0.maxY) / 2 }.reduce(0, +) / Double(last.count)) < rowTolerance {
        rows[rows.count - 1].append(s)
    } else { rows.append([s]) }
}
rows = rows.map { $0.sorted { $0.minX < $1.minX } }

// MARK: - Save

func crop(_ s: Sprite) -> CGImage {
    let pad = 3
    let x0 = max(0, s.minX - pad), y0 = max(0, s.minY - pad)
    let x1 = min(w - 1, s.maxX + pad), y1 = min(h - 1, s.maxY + pad)
    let cwid = x1 - x0 + 1, chei = y1 - y0 + 1
    var out = [UInt8](repeating: 0, count: cwid * chei * 4)
    for y in y0...y1 { for x in x0...x1 where label[(y / cell) * cw + x / cell] >= 0 && find(label[(y / cell) * cw + x / cell]) == s.group {
        let src = (y * w + x) * 4, dst = ((y - y0) * cwid + (x - x0)) * 4
        for k in 0..<4 { out[dst + k] = pixels[src + k] }
    } }
    return out.withUnsafeMutableBytes { buffer in
        CGContext(data: buffer.baseAddress, width: cwid, height: chei, bitsPerComponent: 8, bytesPerRow: cwid * 4,
                  space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()!
    }
}

func writePNG(_ image: CGImage, to url: URL) {
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else { fatalError("cannot write \(url.path)") }
}

var saved: [(String, CGImage)] = []
var everything: [CGImage] = []   // every sprite in reading order, for the contact sheet
var installed = 0
for (r, row) in rows.enumerated() {
    for (c, s) in row.enumerated() {
        let key = "\(r + 1)_\(c + 1)"
        everything.append(crop(s))
        if let only, !only.contains(key) { continue }
        let name = "\(prefix)_\(key)"
        let set = catalog.appendingPathComponent("\(name).imageset")
        try! FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
        let img = everything[everything.count - 1]
        installed += 1
        writePNG(img, to: set.appendingPathComponent("\(name).png"))
        try! """
        {
          "images" : [ { "filename" : "\(name).png", "idiom" : "universal" } ],
          "info" : { "author" : "xcode", "version" : 1 }
        }
        """.write(to: set.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
        saved.append((name, img))
    }
}
print("Found \(everything.count), saved \(installed) sprites in \(rows.count) rows: " + rows.map { String($0.count) }.joined(separator: ", "))

if let path = option("--contact") {
    let cellSize = 160
    let perRow = rows.map(\.count).max() ?? 1
    let sheetW = perRow * cellSize, sheetH = rows.count * cellSize
    let ctx = CGContext(data: nil, width: sheetW, height: sheetH, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setFillColor(CGColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: sheetW, height: sheetH))
    var index = 0
    for (r, row) in rows.enumerated() {
        for c in 0..<row.count where index < everything.count {
            let img = everything[index]; index += 1
            let scale = min(Double(cellSize - 10) / Double(img.width), Double(cellSize - 10) / Double(img.height))
            let dw = Double(img.width) * scale, dh = Double(img.height) * scale
            let x = Double(c * cellSize) + (Double(cellSize) - dw) / 2
            let y = Double(sheetH - (r + 1) * cellSize) + (Double(cellSize) - dh) / 2
            ctx.draw(img, in: CGRect(x: x, y: y, width: dw, height: dh))
        }
    }
    writePNG(ctx.makeImage()!, to: URL(fileURLWithPath: path))
}
