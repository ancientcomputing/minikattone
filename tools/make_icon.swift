// Draws the app icon: black chicken-head knob on a copper panel over diamond grille cloth.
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

let pipingTop: CGFloat = 400, pipingBottom: CGFloat = 372   // gold piping band (CG y is bottom-up)

// ---- Grille cloth (bottom) ----
ctx.saveGState()
ctx.clip(to: CGRect(x: 0, y: 0, width: S, height: pipingBottom))
ctx.setFillColor(rgb(58, 30, 22)); ctx.fill(CGRect(x: 0, y: 0, width: S, height: S))
// fine horizontal weave
ctx.setStrokeColor(rgb(80, 44, 30, 0.55)); ctx.setLineWidth(2)
var y: CGFloat = 0
while y < pipingBottom { ctx.move(to: CGPoint(x: 0, y: y)); ctx.addLine(to: CGPoint(x: S, y: y)); y += 6 }
ctx.strokePath()
// diamond lattice: two families of diagonal double lines
let spacing: CGFloat = 92, slope: CGFloat = 1.35
for dir in [1.0, -1.0] as [CGFloat] {
  var x0: CGFloat = -S * 1.5
  while x0 < S * 2.5 {
    for (off, w, col) in [(0.0, 7.0, rgb(176, 140, 92)), (13.0, 3.0, rgb(140, 104, 66))] as [(CGFloat, CGFloat, CGColor)] {
      ctx.setStrokeColor(col); ctx.setLineWidth(w)
      ctx.move(to: CGPoint(x: x0 + off, y: 0))
      ctx.addLine(to: CGPoint(x: x0 + off + dir * pipingBottom / slope, y: pipingBottom))
      ctx.strokePath()
    }
    x0 += spacing
  }
}
// soft vignette over the cloth
ctx.drawRadialGradient(gradient([rgb(0,0,0,0), rgb(0,0,0,0.45)], [0.4, 1]),
  startCenter: CGPoint(x: 512, y: 190), startRadius: 0, endCenter: CGPoint(x: 512, y: 190), endRadius: 720, options: [])
ctx.restoreGState()

// ---- Copper control panel (top) ----
ctx.saveGState()
ctx.clip(to: CGRect(x: 0, y: pipingTop, width: S, height: S - pipingTop))
ctx.drawLinearGradient(gradient([rgb(214, 150, 96), rgb(178, 106, 58), rgb(128, 70, 36)], [0, 0.55, 1]),
  start: CGPoint(x: 0, y: S), end: CGPoint(x: 0, y: pipingTop), options: [])
// brushed texture
var by = pipingTop
var seed: UInt64 = 7
func rnd() -> CGFloat { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return CGFloat(seed >> 33) / CGFloat(1 << 31) }
while by < S {
  ctx.setStrokeColor(rgb(255, 220, 180, 0.05 + 0.08 * rnd())); ctx.setLineWidth(1 + rnd() * 1.5)
  ctx.move(to: CGPoint(x: 0, y: by)); ctx.addLine(to: CGPoint(x: S, y: by)); ctx.strokePath()
  by += 3 + rnd() * 3
}
ctx.restoreGState()

// ---- Gold piping ----
ctx.drawLinearGradient(gradient([rgb(250, 226, 150), rgb(196, 152, 70), rgb(120, 86, 30)], [0, 0.5, 1]),
  start: CGPoint(x: 0, y: pipingTop), end: CGPoint(x: 0, y: pipingBottom), options: [])
ctx.setFillColor(rgb(30, 16, 10, 0.6)); ctx.fill(CGRect(x: 0, y: pipingBottom - 5, width: S, height: 5))

// ---- Scale ticks around the knob, 7:00 to 5:00 ----
let c = CGPoint(x: 512, y: 664)
ctx.setStrokeColor(rgb(52, 26, 14)); ctx.setLineCap(.round)
for k in 0...10 {
  let a = rad(225 - CGFloat(k) * 27)        // 7:00 (225°) clockwise to 5:00 (-45°)
  let major = k % 5 == 0
  ctx.setLineWidth(major ? 14 : 10)
  let r0: CGFloat = 300, r1: CGFloat = major ? 346 : 332
  ctx.move(to: CGPoint(x: c.x + r0 * cos(a), y: c.y + r0 * sin(a)))
  ctx.addLine(to: CGPoint(x: c.x + r1 * cos(a), y: c.y + r1 * sin(a)))
  ctx.strokePath()
}

// ---- Chicken-head knob ----
// ---- Black chicken-head knob, seen from above ----
// One ridged bar across a glossy round body: in front, a beak that tapers to a point at the scale;
// behind, a wide stub reaching as far as the beak on the opposite side, ending square. White line on the beak.
let pointerAngle = rad(225 - 7 * 27)   // 2:00
let hubR: CGFloat = 132
let beakL: CGFloat = 318, stubL: CGFloat = 300, stubW: CGFloat = 70, midW: CGFloat = 78, tipW: CGFloat = 12

func knobTransform() -> CGAffineTransform { CGAffineTransform(translationX: c.x, y: c.y).rotated(by: pointerAngle) }
func beakFace(upper: Bool) -> CGPath {
  let sgn: CGFloat = upper ? 1 : -1
  let p = CGMutablePath()
  p.move(to: CGPoint(x: -stubL, y: 0))
  p.addLine(to: CGPoint(x: -stubL, y: sgn * (stubW - 8)))
  p.addQuadCurve(to: CGPoint(x: -stubL + 8, y: sgn * stubW), control: CGPoint(x: -stubL, y: sgn * stubW))
  p.addLine(to: CGPoint(x: -10, y: sgn * midW))
  p.addLine(to: CGPoint(x: beakL - 22, y: sgn * tipW))
  p.addQuadCurve(to: CGPoint(x: beakL, y: 0), control: CGPoint(x: beakL - 4, y: sgn * tipW * 0.6))
  p.closeSubpath()
  var t = knobTransform()
  return p.copy(using: &t)!
}
let hub = CGPath(ellipseIn: CGRect(x: c.x - hubR, y: c.y - hubR, width: hubR * 2, height: hubR * 2), transform: nil)
let upperFace = beakFace(upper: true), lowerFace = beakFace(upper: false)
let silhouette = CGMutablePath()
silhouette.addPath(hub); silhouette.addPath(upperFace); silhouette.addPath(lowerFace)

// one shadow for the whole knob
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 16, height: -26), blur: 34, color: rgb(30, 10, 0, 0.75))
ctx.beginTransparencyLayer(auxiliaryInfo: nil)
for part in [hub, upperFace, lowerFace] as [CGPath] { ctx.addPath(part); ctx.setFillColor(rgb(10, 10, 10)); ctx.fillPath() }
ctx.endTransparencyLayer()
ctx.restoreGState()

// glossy dome hub
ctx.saveGState()
ctx.addPath(hub); ctx.clip()
ctx.drawRadialGradient(gradient([rgb(80, 80, 82), rgb(26, 26, 28), rgb(6, 6, 6)], [0, 0.5, 1]),
  startCenter: CGPoint(x: c.x - 60, y: c.y + 60), startRadius: 0, endCenter: c, endRadius: hubR, options: [])
ctx.drawRadialGradient(gradient([rgb(255, 255, 255, 0.6), rgb(255, 255, 255, 0)], [0, 1]),
  startCenter: CGPoint(x: c.x - 70, y: c.y + 62), startRadius: 0,
  endCenter: CGPoint(x: c.x - 70, y: c.y + 62), endRadius: 60, options: [])
ctx.restoreGState()
ctx.addPath(hub); ctx.setStrokeColor(rgb(120, 120, 124, 0.5)); ctx.setLineWidth(2.5); ctx.strokePath()

// beak faces: the one toward the light is lifted, the other falls into shadow
func fillFace(_ face: CGPath, _ colors: [CGColor]) {
  ctx.saveGState(); ctx.addPath(face); ctx.clip()
  let t = knobTransform()
  ctx.drawLinearGradient(gradient(colors, [0, 1]),
    start: CGPoint(x: -stubL, y: 0).applying(t), end: CGPoint(x: beakL, y: 0).applying(t), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
  ctx.restoreGState()
}
fillFace(upperFace, [rgb(58, 58, 62), rgb(78, 78, 82)])
fillFace(lowerFace, [rgb(18, 18, 19), rgb(6, 6, 6)])
// squared end face of the stub
ctx.saveGState()
ctx.concatenate(knobTransform())
ctx.setFillColor(rgb(0, 0, 0, 0.55))
ctx.fill(CGRect(x: -stubL, y: -stubW + 4, width: 14, height: (stubW - 4) * 2))
// white line along the crest
ctx.setLineCap(.butt)
ctx.setStrokeColor(rgb(240, 236, 224)); ctx.setLineWidth(8)
ctx.move(to: CGPoint(x: 30, y: 0)); ctx.addLine(to: CGPoint(x: beakL - 14, y: 0)); ctx.strokePath()
ctx.restoreGState()
// thin edge highlight on the lit face
ctx.addPath(upperFace); ctx.setStrokeColor(rgb(120, 120, 124, 0.35)); ctx.setLineWidth(2); ctx.strokePath()

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
precondition(CGImageDestinationFinalize(dest))
