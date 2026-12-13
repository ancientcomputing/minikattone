// Draws the app icon: a round black knob with a hexagonal top and an orange pointer on a charcoal panel, three mode
// lamps (the third lit), an orange stripe, and a perforated metal speaker grille.
// Run: swift tools/make_icon.swift MiniKatTone/Assets.xcassets/AppIcon.appiconset/AppIcon.png

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let S: CGFloat = 1024
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor { CGColor(colorSpace: cs, components: [r/255, g/255, b/255, a])! }
func gradient(_ colors: [CGColor], _ locs: [CGFloat]) -> CGGradient { CGGradient(colorsSpace: cs, colors: colors as CFArray, locations: locs)! }
func rad(_ d: CGFloat) -> CGFloat { d * .pi / 180 }

let orange = rgb(250, 152, 46)
let stripeTop: CGFloat = 352, stripeBottom: CGFloat = 330   // orange stripe (CG y is bottom-up)

// ---- Perforated metal grille (bottom) ----
ctx.saveGState()
ctx.clip(to: CGRect(x: 0, y: 0, width: S, height: stripeBottom))
ctx.drawLinearGradient(gradient([rgb(34, 34, 36), rgb(16, 16, 17)], [0, 1]),
  start: CGPoint(x: 0, y: stripeBottom), end: CGPoint(x: 0, y: 0), options: [])
let pitch: CGFloat = 38, holeR: CGFloat = 12
var row = 0
var gy: CGFloat = 10
while gy < stripeBottom + pitch {
  var gx: CGFloat = row % 2 == 0 ? 0 : pitch / 2
  while gx < S + pitch {
    let hole = CGRect(x: gx - holeR, y: gy - holeR, width: holeR * 2, height: holeR * 2)
    ctx.setFillColor(rgb(4, 4, 4)); ctx.fillEllipse(in: hole)
    // lit lower rim of each hole
    ctx.setStrokeColor(rgb(80, 80, 84, 0.6)); ctx.setLineWidth(2)
    ctx.addArc(center: CGPoint(x: gx, y: gy), radius: holeR, startAngle: rad(200), endAngle: rad(340), clockwise: false)
    ctx.strokePath()
    gx += pitch
  }
  gy += pitch * 0.866
  row += 1
}
ctx.drawRadialGradient(gradient([rgb(0, 0, 0, 0), rgb(0, 0, 0, 0.55)], [0.35, 1]),
  startCenter: CGPoint(x: 512, y: 170), startRadius: 0, endCenter: CGPoint(x: 512, y: 170), endRadius: 680, options: [])
ctx.restoreGState()

// ---- Charcoal control panel (top) ----
ctx.saveGState()
ctx.clip(to: CGRect(x: 0, y: stripeTop, width: S, height: S - stripeTop))
ctx.drawLinearGradient(gradient([rgb(62, 62, 66), rgb(40, 40, 43), rgb(26, 26, 28)], [0, 0.55, 1]),
  start: CGPoint(x: 0, y: S), end: CGPoint(x: 0, y: stripeTop), options: [])
var by = stripeTop
var seed: UInt64 = 11
func rnd() -> CGFloat { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return CGFloat(seed >> 33) / CGFloat(1 << 31) }
while by < S {
  ctx.setStrokeColor(rgb(255, 255, 255, 0.02 + 0.04 * rnd())); ctx.setLineWidth(1 + rnd() * 1.5)
  ctx.move(to: CGPoint(x: 0, y: by)); ctx.addLine(to: CGPoint(x: S, y: by)); ctx.strokePath()
  by += 3 + rnd() * 3
}
ctx.restoreGState()

// ---- Orange stripe with a dark bevel under it ----
ctx.drawLinearGradient(gradient([rgb(255, 190, 110), orange, rgb(196, 98, 18)], [0, 0.5, 1]),
  start: CGPoint(x: 0, y: stripeTop), end: CGPoint(x: 0, y: stripeBottom), options: [])
ctx.setFillColor(rgb(0, 0, 0, 0.6)); ctx.fill(CGRect(x: 0, y: stripeBottom - 6, width: S, height: 6))

// ---- Three mode lamps; the third (high gain) is lit ----
let lampW: CGFloat = 150, lampH: CGFloat = 34, lampGap: CGFloat = 36, lampY: CGFloat = 396
let lampX0 = (S - (lampW * 3 + lampGap * 2)) / 2
for i in 0..<3 {
  let r = CGRect(x: lampX0 + CGFloat(i) * (lampW + lampGap), y: lampY, width: lampW, height: lampH)
  let path = CGPath(roundedRect: r, cornerWidth: 12, cornerHeight: 12, transform: nil)
  ctx.saveGState()
  if i == 2 { ctx.setShadow(offset: .zero, blur: 30, color: rgb(255, 150, 40, 0.9)) }
  ctx.addPath(path); ctx.setFillColor(i == 2 ? orange : rgb(18, 18, 20)); ctx.fillPath()
  ctx.restoreGState()
  ctx.addPath(path); ctx.setStrokeColor(rgb(90, 90, 94, 0.7)); ctx.setLineWidth(2); ctx.strokePath()
}

// ---- Scale ticks around the knob, 7:00 to 5:00 ----
let c = CGPoint(x: 512, y: 712)
ctx.setStrokeColor(rgb(170, 170, 176)); ctx.setLineCap(.round)
for k in 0...10 {
  let a = rad(225 - CGFloat(k) * 27)        // 7:00 (225°) clockwise to 5:00 (-45°)
  let major = k % 5 == 0
  ctx.setLineWidth(major ? 13 : 9)
  let r0: CGFloat = 238, r1: CGFloat = major ? 282 : 268
  ctx.move(to: CGPoint(x: c.x + r0 * cos(a), y: c.y + r0 * sin(a)))
  ctx.addLine(to: CGPoint(x: c.x + r1 * cos(a), y: c.y + r1 * sin(a)))
  ctx.strokePath()
}

// ---- Knob: round black skirt with a faceted hexagonal top and an orange pointer at 2:00 ----
let skirtR: CGFloat = 206, hexR: CGFloat = 172
let pointer = rad(225 - 7 * 27)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 14, height: -24), blur: 36, color: rgb(0, 0, 0, 0.8))
ctx.setFillColor(rgb(12, 12, 13))
ctx.fillEllipse(in: CGRect(x: c.x - skirtR, y: c.y - skirtR, width: skirtR * 2, height: skirtR * 2))
ctx.restoreGState()
ctx.saveGState()
ctx.addEllipse(in: CGRect(x: c.x - skirtR, y: c.y - skirtR, width: skirtR * 2, height: skirtR * 2)); ctx.clip()
ctx.drawRadialGradient(gradient([rgb(58, 58, 62), rgb(10, 10, 11)], [0, 1]),
  startCenter: CGPoint(x: c.x - 80, y: c.y + 90), startRadius: 0, endCenter: c, endRadius: skirtR, options: [])
ctx.restoreGState()
ctx.setStrokeColor(rgb(90, 90, 96, 0.6)); ctx.setLineWidth(3)
ctx.strokeEllipse(in: CGRect(x: c.x - skirtR, y: c.y - skirtR, width: skirtR * 2, height: skirtR * 2))
// hexagon, flat sides top and bottom, turned with the pointer; each facet shaded by the light from the top left
let corners = (0..<6).map { k -> CGPoint in
  let a = pointer + rad(30) + rad(CGFloat(k) * 60)
  return CGPoint(x: c.x + hexR * cos(a), y: c.y + hexR * sin(a))
}
let light = CGPoint(x: -0.6, y: 0.8)
for k in 0..<6 {
  let p0 = corners[k], p1 = corners[(k + 1) % 6]
  let mid = CGPoint(x: (p0.x + p1.x) / 2 - c.x, y: (p0.y + p1.y) / 2 - c.y)
  let len = (mid.x * mid.x + mid.y * mid.y).squareRoot()
  let facing = (mid.x * light.x + mid.y * light.y) / len   // -1...1
  let v = 92 + 70 * facing
  let facet = CGMutablePath()
  facet.move(to: c); facet.addLine(to: p0); facet.addLine(to: p1); facet.closeSubpath()
  ctx.addPath(facet); ctx.setFillColor(rgb(v, v, v + 4)); ctx.fillPath()
}
// flat centre face on top of the facets
let inner = corners.map { CGPoint(x: c.x + ($0.x - c.x) * 0.62, y: c.y + ($0.y - c.y) * 0.62) }
let face = CGMutablePath(); face.addLines(between: inner); face.closeSubpath()
ctx.saveGState()
ctx.addPath(face); ctx.clip()
ctx.drawLinearGradient(gradient([rgb(150, 150, 156), rgb(96, 96, 102)], [0, 1]),
  start: CGPoint(x: c.x - hexR, y: c.y + hexR), end: CGPoint(x: c.x + hexR, y: c.y - hexR), options: [])
ctx.restoreGState()
let outline = CGMutablePath(); outline.addLines(between: corners); outline.closeSubpath()
ctx.addPath(outline); ctx.setStrokeColor(rgb(20, 20, 22)); ctx.setLineWidth(4); ctx.strokePath()
ctx.addPath(face); ctx.setStrokeColor(rgb(40, 40, 44, 0.7)); ctx.setLineWidth(3); ctx.strokePath()
// orange pointer line from the centre to the hexagon's edge
ctx.saveGState()
ctx.translateBy(x: c.x, y: c.y); ctx.rotate(by: pointer)
ctx.setLineCap(.round)
ctx.setStrokeColor(rgb(0, 0, 0, 0.35)); ctx.setLineWidth(26)
ctx.move(to: CGPoint(x: 30, y: -3)); ctx.addLine(to: CGPoint(x: hexR * 0.86 - 12, y: -3)); ctx.strokePath()
ctx.setStrokeColor(orange); ctx.setLineWidth(20)
ctx.move(to: CGPoint(x: 30, y: 0)); ctx.addLine(to: CGPoint(x: hexR * 0.86 - 12, y: 0)); ctx.strokePath()
ctx.restoreGState()

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
precondition(CGImageDestinationFinalize(dest))
