// Draws every iOS and Android app icon from design/brand/app-icon/app-icon.svg.
// Usage, from the repository root: swift tool/app_icon.swift   (macOS only)
//
// - iOS: square with no transparency, because iOS rounds the corners itself. The tile's outline runs to the edge.
// - Android 8 and later: the button and badge alone, inside the part every launcher shape keeps, over the tile's
//   blue (values/ic_launcher_background.xml).
// - Older Android: the rounded tile as drawn.
import AppKit

let svg = try String(contentsOfFile: "design/brand/app-icon/app-icon.svg", encoding: .utf8)
let lines = svg.components(separatedBy: "\n")
guard let tile = lines.first(where: { $0.hasPrefix("<rect") }) else { fatalError("no tile in the SVG") }

func image(_ source: String) -> NSImage {
  guard let image = NSImage(data: Data(source.utf8)) else { fatalError("the SVG can't be drawn") }
  return image
}
let full = image(svg)
let square = image(
  svg.replacingOccurrences(
    of: tile,
    with: "<rect width=\"512\" height=\"512\" fill=\"#16172B\"/>"
      + "<rect x=\"16\" y=\"16\" width=\"480\" height=\"480\" rx=\"104\" fill=\"#2F6BFF\"/>"))
let artOnly = image(svg.replacingOccurrences(of: tile, with: ""))

/// Writes [image] as a [side]-pixel PNG. [rect] places it, in fractions of the side from the bottom left.
func write(_ image: NSImage, to path: String, side: Int, opaque: Bool, rect: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)) throws {
  let alpha: CGImageAlphaInfo = opaque ? .noneSkipLast : .premultipliedLast
  guard
    let context = CGContext(
      data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: alpha.rawValue)
  else { fatalError("no drawing context") }
  context.interpolationQuality = .high
  NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
  let s = CGFloat(side)
  image.draw(in: CGRect(x: rect.minX * s, y: rect.minY * s, width: rect.width * s, height: rect.height * s))
  let bitmap = NSBitmapImageRep(cgImage: context.makeImage()!)
  try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

struct Contents: Decodable {
  struct Entry: Decodable { let filename, size, scale: String }
  let images: [Entry]
}
let iosDir = "ios/Runner/Assets.xcassets/AppIcon.appiconset/"
let contents = try JSONDecoder().decode(Contents.self, from: Data(contentsOf: URL(fileURLWithPath: iosDir + "Contents.json")))
for entry in contents.images {
  let points = Double(entry.size.split(separator: "x")[0])!
  let scale = Double(entry.scale.dropLast())!
  try write(square, to: iosDir + entry.filename, side: Int((points * scale).rounded()), opaque: true)
}

// An adaptive icon is 108 dp with a 66 dp circle that is never cut off. The button and badge fit a circle of
// radius 229 around (281.0, 236.0) in the 512-unit drawing.
let artCenter = CGPoint(x: 281.0, y: 512 - 236.0)
let unit = 33.0 / 108 / 229
let art = CGRect(x: 0.5 - artCenter.x * unit, y: 0.5 - artCenter.y * unit, width: 512 * unit, height: 512 * unit)
for (density, scale) in [("mdpi", 1.0), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3), ("xxxhdpi", 4)] {
  let dir = "android/app/src/main/res/mipmap-\(density)/"
  try write(full, to: dir + "ic_launcher.png", side: Int(48 * scale), opaque: false)
  try write(artOnly, to: dir + "ic_launcher_foreground.png", side: Int(108 * scale), opaque: false, rect: art)
}
