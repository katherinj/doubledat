// Draws the local seed's placeholder photos: a pastel tile with the person's initial. Never a picture of a person.
// Reads lines of "<path>\t<first name>" on stdin and writes <out dir>/<path> as an 800×800 JPEG.
// Usage: swift seed_photo_tiles.swift <out dir> < list.tsv   (macOS only; used by seed_photos.sh)
import AppKit

let outDir = URL(fileURLWithPath: CommandLine.arguments[1])
// The six duo colors and the ink, from DD-UXD-001 section 6.
func color(_ hex: Int) -> NSColor {
  let red = CGFloat((hex >> 16) & 0xFF) / 255
  let green = CGFloat((hex >> 8) & 0xFF) / 255
  let blue = CGFloat(hex & 0xFF) / 255
  return NSColor(red: red, green: green, blue: blue, alpha: 1)
}
let pastels: [NSColor] = [0xF8C8DC, 0xBFDDF5, 0xC8EBD9, 0xFBD9C4, 0xDCD2F0, 0xFBEFB8].map(color)
let ink = color(0x2B2D42)
let side = 800

while let line = readLine() {
  let parts = line.split(separator: "\t", maxSplits: 1).map(String.init)
  guard parts.count == 2 else { continue }
  let (path, name) = (parts[0], parts[1])
  let pick = Int(path.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0xFFFF })

  guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8, samplesPerPixel: 4,
    hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
  ) else { continue }
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  pastels[pick % pastels.count].setFill()
  NSRect(x: 0, y: 0, width: side, height: side).fill()
  NSColor.white.withAlphaComponent(0.55).setFill()
  NSBezierPath(ovalIn: NSRect(x: 200, y: 200, width: 400, height: 400)).fill()
  let initial = String(name.prefix(1)).uppercased() as NSString
  let attributes: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 220, weight: .semibold), .foregroundColor: ink,
  ]
  let size = initial.size(withAttributes: attributes)
  initial.draw(at: NSPoint(x: (CGFloat(side) - size.width) / 2, y: (CGFloat(side) - size.height) / 2), withAttributes: attributes)
  NSGraphicsContext.restoreGraphicsState()

  let file = outDir.appendingPathComponent(path)
  try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
  if let jpeg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.8]) {
    try? jpeg.write(to: file)
  }
}
