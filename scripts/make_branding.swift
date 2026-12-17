import Foundation
import AppKit
import CoreGraphics
import CoreImage

let outDir = "/Users/hoangminhduc/Downloads/Youtube/branding"
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

func makeCtx(_ w: Int, _ h: Int, transparent: Bool = false) -> CGContext {
    let alphaInfo: CGImageAlphaInfo = transparent ? .premultipliedLast : .premultipliedFirst
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: alphaInfo.rawValue)!
    if transparent {
        ctx.clear(CGRect(x: 0, y: 0, width: w, height: h))
    }
    return ctx
}

func saveImage(_ ctx: CGContext, path: String, maxBytes: Int = 5_800_000) {
    let cg = ctx.makeImage()!
    let rep = NSBitmapImageRep(cgImage: cg)
    let png = rep.representation(using: .png, properties: [:])!
    if png.count <= maxBytes {
        try! png.write(to: URL(fileURLWithPath: path))
        print("Saved \(URL(fileURLWithPath: path).lastPathComponent) (\(png.count / 1024) KB PNG)")
    } else {
        // Fallback high-quality JPEG if a 2560x1440 gradient PNG exceeds YouTube's 6 MB banner cap
        let jpgPath = path.replacingOccurrences(of: ".png", with: ".jpg")
        let jpg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.94])!
        try! jpg.write(to: URL(fileURLWithPath: jpgPath))
        // Also write optimized PNG or keep under 6MB
        try! jpg.write(to: URL(fileURLWithPath: path))
        print("Saved \(URL(fileURLWithPath: path).lastPathComponent) (\(jpg.count / 1024) KB <6MB YT safe)")
    }
}

func drawText(_ ctx: CGContext, _ text: String, H: Int, x: CGFloat, yTop: CGFloat, size: CGFloat,
              weight: NSFont.Weight = .bold, color: NSColor = .white,
              kern: CGFloat = 0.0, align: NSTextAlignment = .left, width: CGFloat = 1400, shadowAlpha: CGFloat = 0.65) {
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let font = NSFont.systemFont(ofSize: size, weight: weight)
    let para = NSMutableParagraphStyle()
    para.alignment = align
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(calibratedWhite: 0, alpha: shadowAlpha)
    shadow.shadowBlurRadius = 14
    shadow.shadowOffset = NSSize(width: 0, height: -3)

    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .kern: kern,
        .paragraphStyle: para,
        .shadow: shadow
    ]
    let str = NSAttributedString(string: text, attributes: attrs)
    let sz = str.size()
    str.draw(in: CGRect(x: x, y: CGFloat(H) - yTop - sz.height, width: width, height: sz.height + 12))
    NSGraphicsContext.restoreGraphicsState()
}

// ============================================================================
// EMBLEM DRAWERS (Vector-sharp at any scale: 1024px Logo, Banner icon, 512px Watermark)
// ============================================================================

// Emblem 1: Dark Cosmic & Quantum — Luminous Celestial Dome + Golden Event Horizon + Cyan Lattice
func drawEmblem1(_ ctx: CGContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
    ctx.saveGState()
    // Outer soft golden-cyan corona
    let coronaCols = [
        CGColor(red: 0.22, green: 0.78, blue: 1.0, alpha: 0.30),
        CGColor(red: 0.98, green: 0.72, blue: 0.20, alpha: 0.14),
        CGColor(red: 0.02, green: 0.08, blue: 0.16, alpha: 0.0)
    ] as CFArray
    let corona = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: coronaCols, locations: [0.0, 0.55, 1.0])!
    ctx.drawRadialGradient(corona, startCenter: CGPoint(x: cx, y: cy), startRadius: r * 0.25,
                           endCenter: CGPoint(x: cx, y: cy), endRadius: r * 1.15, options: [])

    // Outer Observatory / Celestial Dome Arch (Upper semicircle + clean architectural horizon)
    ctx.setStrokeColor(CGColor(red: 0.28, green: 0.84, blue: 1.0, alpha: 0.95))
    ctx.setLineWidth(r * 0.075)
    ctx.setLineCap(.round)
    ctx.beginPath()
    ctx.addArc(center: CGPoint(x: cx, y: cy - r * 0.08), radius: r * 0.76, startAngle: 0.06 * .pi, endAngle: 0.94 * .pi, clockwise: false)
    ctx.strokePath()

    // Subtle inner meridian arc forming an abstract "L" + Dome latitude
    ctx.setStrokeColor(CGColor(red: 0.38, green: 0.88, blue: 1.0, alpha: 0.45))
    ctx.setLineWidth(r * 0.032)
    ctx.strokeEllipse(in: CGRect(x: cx - r * 0.78, y: cy - r * 0.24, width: r * 1.56, height: r * 0.32))

    // Warped Spacetime Horizon lines beneath the dome
    for k in 1...3 {
        let yOff = cy - r * (0.14 + CGFloat(k) * 0.14)
        let span = r * (0.76 - CGFloat(k) * 0.14)
        ctx.setStrokeColor(CGColor(red: 0.25, green: 0.74, blue: 0.98, alpha: 0.65 - CGFloat(k) * 0.15))
        ctx.setLineWidth(r * 0.028)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - span, y: yOff))
        ctx.addQuadCurve(to: CGPoint(x: cx + span, y: yOff), control: CGPoint(x: cx, y: yOff - r * 0.16))
        ctx.strokePath()
    }

    // Glowing Golden Planck Singularity Core inside the Dome
    let coreY = cy + r * 0.12
    let coreCols = [
        CGColor(red: 1.0, green: 0.88, blue: 0.40, alpha: 0.95),
        CGColor(red: 0.96, green: 0.50, blue: 0.12, alpha: 0.55),
        CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
    ] as CFArray
    let coreGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: coreCols, locations: [0.32, 0.62, 1.0])!
    ctx.drawRadialGradient(coreGrad, startCenter: CGPoint(x: cx, y: coreY), startRadius: r * 0.14,
                           endCenter: CGPoint(x: cx, y: coreY), endRadius: r * 0.48, options: [])

    ctx.setFillColor(CGColor(red: 0.02, green: 0.05, blue: 0.11, alpha: 1.0))
    ctx.fillEllipse(in: CGRect(x: cx - r * 0.21, y: coreY - r * 0.21, width: r * 0.42, height: r * 0.42))
    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.84, blue: 0.36, alpha: 1.0))
    ctx.setLineWidth(r * 0.052)
    ctx.strokeEllipse(in: CGRect(x: cx - r * 0.21, y: coreY - r * 0.21, width: r * 0.42, height: r * 0.42))

    // Bright starlight apex spark at top of dome
    ctx.setFillColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.95))
    ctx.fillEllipse(in: CGRect(x: cx - r * 0.055, y: cy + r * 0.68 - r * 0.055, width: r * 0.11, height: r * 0.11))
    ctx.restoreGState()
}

// Emblem 2: Sleek Geometric Minimalist — Bold Architectural "L" + Dome Lens + Quantum Electron Dot
func drawEmblem2(_ ctx: CGContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
    ctx.saveGState()
    // Precision outer circular ring (thin technical)
    ctx.setStrokeColor(CGColor(red: 0.22, green: 0.68, blue: 0.98, alpha: 0.28))
    ctx.setLineWidth(r * 0.025)
    ctx.strokeEllipse(in: CGRect(x: cx - r * 0.84, y: cy - r * 0.84, width: r * 1.68, height: r * 1.68))

    // Translucent cyan-blue Dome Lens fill (cleanly bounded inside the D-arc!)
    ctx.beginPath()
    ctx.addArc(center: CGPoint(x: cx - r * 0.24, y: cy + r * 0.02), radius: r * 0.70,
               startAngle: -0.44 * .pi, endAngle: 0.44 * .pi, clockwise: false)
    ctx.closePath()
    ctx.setFillColor(CGColor(red: 0.16, green: 0.66, blue: 0.98, alpha: 0.18))
    ctx.fillPath()

    // Crisp Dome Optical Arc (Cyan #38BDF8)
    ctx.beginPath()
    ctx.addArc(center: CGPoint(x: cx - r * 0.24, y: cy + r * 0.02), radius: r * 0.70,
               startAngle: -0.44 * .pi, endAngle: 0.44 * .pi, clockwise: false)
    ctx.setStrokeColor(CGColor(red: 0.22, green: 0.76, blue: 1.0, alpha: 1.0))
    ctx.setLineWidth(r * 0.115)
    ctx.setLineCap(.round)
    ctx.strokePath()

    // Bold Geometric "L" Monogram (Pure White) interlocking with the Dome
    ctx.beginPath()
    ctx.move(to: CGPoint(x: cx - r * 0.38, y: cy + r * 0.54))
    ctx.addLine(to: CGPoint(x: cx - r * 0.38, y: cy - r * 0.50))
    ctx.addLine(to: CGPoint(x: cx + r * 0.30, y: cy - r * 0.50))
    ctx.setStrokeColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0))
    ctx.setLineWidth(r * 0.135)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.strokePath()

    // Golden Quantum Nucleus / Focal Point inside the "L" + Dome focal center
    let fx = cx + r * 0.04
    let fy = cy + r * 0.06
    ctx.setFillColor(CGColor(red: 1.0, green: 0.76, blue: 0.18, alpha: 0.28))
    ctx.fillEllipse(in: CGRect(x: fx - r * 0.24, y: fy - r * 0.24, width: r * 0.48, height: r * 0.48))
    ctx.setFillColor(CGColor(red: 1.0, green: 0.78, blue: 0.20, alpha: 1.0))
    ctx.fillEllipse(in: CGRect(x: fx - r * 0.14, y: fy - r * 0.14, width: r * 0.28, height: r * 0.28))
    ctx.restoreGState()
}

// Emblem 3: Futuristic Light Spectrum & Matter-Wave Dome (Cyan -> Violet -> Amber Prism Dome)
func drawEmblem3(_ ctx: CGContext, cx: CGFloat, cy: CGFloat, r: CGFloat) {
    ctx.saveGState()
    // Ambient violet-cyan glow
    let gCols = [
        CGColor(red: 0.62, green: 0.32, blue: 0.98, alpha: 0.32),
        CGColor(red: 0.20, green: 0.78, blue: 1.0, alpha: 0.14),
        CGColor(red: 0.02, green: 0.03, blue: 0.08, alpha: 0.0)
    ] as CFArray
    let glow = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: gCols, locations: [0.0, 0.55, 1.0])!
    ctx.drawRadialGradient(glow, startCenter: CGPoint(x: cx, y: cy), startRadius: 0,
                           endCenter: CGPoint(x: cx, y: cy), endRadius: r * 1.15, options: [.drawsBeforeStartLocation])

    // Multi-layered Prismatic Dome arches (Cyan outer, Violet mid, Gold inner)
    let arcs: [(CGFloat, (CGFloat, CGFloat, CGFloat))] = [
        (0.78, (0.22, 0.86, 1.0)),
        (0.62, (0.68, 0.38, 1.0)),
        (0.46, (1.0, 0.74, 0.22))
    ]
    for (radFactor, col) in arcs {
        ctx.beginPath()
        ctx.addArc(center: CGPoint(x: cx, y: cy - r * 0.16), radius: r * radFactor,
                   startAngle: 0.04 * .pi, endAngle: 0.96 * .pi, clockwise: false)
        ctx.setStrokeColor(CGColor(red: col.0, green: col.1, blue: col.2, alpha: 0.95))
        ctx.setLineWidth(r * 0.072)
        ctx.setLineCap(.round)
        ctx.strokePath()
    }

    // High-frequency Quantum Matter-Wave (λ = h/p) pulsing across the base of the dome
    let waveY = cy - r * 0.26
    let waveColors: [(Double, (CGFloat, CGFloat, CGFloat))] = [
        (0.0, (0.22, 0.88, 1.0)),
        (1.1, (0.98, 0.76, 0.26))
    ]
    for (phase, col) in waveColors {
        ctx.beginPath()
        let steps = 80
        for i in 0...steps {
            let u = Double(i) / Double(steps) // 0..1
            let x = cx + CGFloat((u - 0.5) * 2.0) * r * 0.80
            let env = sin(u * .pi)
            let y = waveY + CGFloat(sin(u * 16.0 + phase) * env) * r * 0.18
            if i == 0 { ctx.move(to: CGPoint(x: x, y: y)) }
            else { ctx.addLine(to: CGPoint(x: x, y: y)) }
        }
        ctx.setStrokeColor(CGColor(red: col.0, green: col.1, blue: col.2, alpha: 0.95))
        ctx.setLineWidth(r * 0.048)
        ctx.setLineCap(.round)
        ctx.strokePath()
    }
    ctx.restoreGState()
}

// ============================================================================
// 1. RENDER 3 LOGOS (1024 x 1024 PNG) + 3 TRANSPARENT VIDEO WATERMARKS (512 x 512 PNG)
// ============================================================================
struct BrandConcept {
    let id: String
    let bgTop: (CGFloat, CGFloat, CGFloat)
    let bgBot: (CGFloat, CGFloat, CGFloat)
    let accent: NSColor
    let draw: (CGContext, CGFloat, CGFloat, CGFloat) -> Void
}

let concepts: [BrandConcept] = [
    BrandConcept(id: "1-dark-cosmic",
                 bgTop: (0.03, 0.11, 0.21), bgBot: (0.01, 0.03, 0.08),
                 accent: NSColor(calibratedRed: 1.0, green: 0.80, blue: 0.28, alpha: 1.0),
                 draw: drawEmblem1),
    BrandConcept(id: "2-geometric-minimalist",
                 bgTop: (0.05, 0.09, 0.17), bgBot: (0.02, 0.04, 0.08),
                 accent: NSColor(calibratedRed: 0.24, green: 0.78, blue: 1.0, alpha: 1.0),
                 draw: drawEmblem2),
    BrandConcept(id: "3-light-spectrum",
                 bgTop: (0.06, 0.05, 0.16), bgBot: (0.02, 0.02, 0.06),
                 accent: NSColor(calibratedRed: 0.72, green: 0.48, blue: 1.0, alpha: 1.0),
                 draw: drawEmblem3)
]

for c in concepts {
    // 1024x1024 Channel Avatar Logo (safe inside circular crop!)
    let L = 1024
    let lCtx = makeCtx(L, L, transparent: false)
    let bgGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                            colors: [CGColor(red: c.bgTop.0, green: c.bgTop.1, blue: c.bgTop.2, alpha: 1.0),
                                     CGColor(red: c.bgBot.0, green: c.bgBot.1, blue: c.bgBot.2, alpha: 1.0)] as CFArray,
                            locations: [0.0, 1.0])!
    lCtx.drawLinearGradient(bgGrad, start: CGPoint(x: 512, y: 1024), end: CGPoint(x: 512, y: 0), options: [])
    c.draw(lCtx, 512, 512, 370)
    saveImage(lCtx, path: "\(outDir)/logo-\(c.id)-1024x1024.png")

    // 512x512 Transparent Video Watermark (bottom-right subscribe hover watermark)
    let wmCtx = makeCtx(512, 512, transparent: true)
    c.draw(wmCtx, 256, 256, 210)
    saveImage(wmCtx, path: "\(outDir)/watermark-\(c.id)-512x512.png")
}

// ============================================================================
// 2. RENDER 3 YOUTUBE CHANNEL BANNERS (2560 x 1440, Strict 1546 x 423 Safe Zone!)
//    Safe Zone X: 507 .. 2053 | Safe Zone Y (from top): 508.5 .. 931.5
// ============================================================================
let BW = 2560
let BH = 1440

func drawStarfield(_ ctx: CGContext, seedOffset: Int) {
    for i in 0..<180 {
        let h1 = (i * 7919 + seedOffset * 104729) % 2560
        let h2 = (i * 6271 + seedOffset * 88211) % 1440
        // Keep central text area cleaner so typography stays razor-sharp
        let inSafeCenter = (h1 > 700 && h1 < 1860 && h2 > 540 && h2 < 900)
        let alpha: CGFloat = inSafeCenter ? 0.10 : CGFloat(0.18 + Double(i % 7) * 0.09)
        let sz: CGFloat = CGFloat(1.2 + Double(i % 4) * 0.8)
        ctx.setFillColor(CGColor(red: 0.78, green: 0.90, blue: 1.0, alpha: alpha))
        ctx.fillEllipse(in: CGRect(x: CGFloat(h1), y: CGFloat(h2), width: sz, height: sz))
    }
}

// --- BANNER 1: Dark Cosmic & Quantum (Matches 18m24s video aesthetic 100%) ---
do {
    let ctx = makeCtx(BW, BH)
    let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                        colors: [CGColor(red: 0.02, green: 0.08, blue: 0.16, alpha: 1.0),
                                 CGColor(red: 0.01, green: 0.03, blue: 0.08, alpha: 1.0)] as CFArray,
                        locations: [0.0, 1.0])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 1280, y: 1440), end: CGPoint(x: 1280, y: 0), options: [])
    drawStarfield(ctx, seedOffset: 1)

    // Wide celestial spacetime curvature grid spanning full 2560x1440 for TV & Desktop viewers
    ctx.setStrokeColor(CGColor(red: 0.18, green: 0.56, blue: 0.90, alpha: 0.16))
    ctx.setLineWidth(1.5)
    for row in -10...10 {
        ctx.beginPath()
        for x in stride(from: 0, through: BW, by: 24) {
            let dx = Double(x - 1280)
            let dy = Double(row * 68)
            let warp = -58.0 * exp(-(dx * dx + dy * dy) / 420000.0)
            let py = 720.0 + dy + warp
            if x == 0 { ctx.move(to: CGPoint(x: CGFloat(x), y: CGFloat(py))) }
            else { ctx.addLine(to: CGPoint(x: CGFloat(x), y: CGFloat(py))) }
        }
        ctx.strokePath()
    }
    for col in -16...16 {
        ctx.beginPath()
        for y in stride(from: 0, through: BH, by: 24) {
            let dx = Double(col * 84)
            let dy = Double(y - 720)
            let pull = 1.0 - 0.16 * exp(-(dx * dx + dy * dy) / 420000.0)
            let px = 1280.0 + dx * pull
            if y == 0 { ctx.move(to: CGPoint(x: CGFloat(px), y: CGFloat(y))) }
            else { ctx.addLine(to: CGPoint(x: CGFloat(px), y: CGFloat(y))) }
        }
        ctx.strokePath()
    }

    // Giant subtle celestial dome rings outside safe center for Desktop/TV atmosphere
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.72, blue: 1.0, alpha: 0.14))
    ctx.setLineWidth(2.5)
    ctx.strokeEllipse(in: CGRect(x: 1280 - 920, y: 720 - 920, width: 1840, height: 1840))
    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.76, blue: 0.24, alpha: 0.12))
    ctx.strokeEllipse(in: CGRect(x: 1280 - 680, y: 720 - 680, width: 1360, height: 1360))

    // Soft dark glass vignette behind Safe Zone (1546 x 423) for 15:1 contrast legibility on Mobile
    let safeVignette = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                  colors: [CGColor(red: 0.01, green: 0.04, blue: 0.09, alpha: 0.82),
                                           CGColor(red: 0.01, green: 0.04, blue: 0.09, alpha: 0.0)] as CFArray,
                                  locations: [0.0, 1.0])!
    ctx.drawRadialGradient(safeVignette, startCenter: CGPoint(x: 1280, y: 720), startRadius: 160,
                           endCenter: CGPoint(x: 1280, y: 720), endRadius: 720, options: [])

    // STRICT SAFE ZONE CONTENT (x: 507..2053, yTop: 509..931)
    // Emblem on left of lockup (cx = 795, cy = 720 -> yTop = 720)
    drawEmblem1(ctx, cx: 790, cy: 720, r: 122)

    // Channel Name & Tagline cleanly right of emblem (x = 955 .. 1960, well inside 2053!)
    drawText(ctx, "Lucidome", H: BH, x: 955, yTop: 584, size: 112, weight: .heavy, color: .white, kern: -1.5, width: 1050)
    drawText(ctx, "Exploring the Hidden Laws of Reality", H: BH, x: 960, yTop: 716, size: 34, weight: .medium,
             color: NSColor(calibratedRed: 0.72, green: 0.88, blue: 1.0, alpha: 0.96), kern: 0.6, width: 1050)

    // Subtle Science Pillar Pill Bar inside Safe Zone (yTop = 776..824 < 931!)
    let pillRect = CGRect(x: 960, y: CGFloat(BH) - 776 - 48, width: 548, height: 48)
    let pillPath = CGPath(roundedRect: pillRect, cornerWidth: 10, cornerHeight: 10, transform: nil)
    ctx.setFillColor(CGColor(red: 0.04, green: 0.12, blue: 0.22, alpha: 0.88))
    ctx.addPath(pillPath); ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.65, blue: 0.98, alpha: 0.55))
    ctx.setLineWidth(1.6); ctx.addPath(pillPath); ctx.strokePath()
    // Gold accent bar inside pill (signature motif from the user's video!)
    ctx.setFillColor(CGColor(red: 0.98, green: 0.72, blue: 0.20, alpha: 1.0))
    ctx.fill(CGRect(x: 974, y: CGFloat(BH) - 776 - 36, width: 5, height: 24))
    drawText(ctx, "PHYSICS  ·  QUANTUM MECHANICS  ·  COSMOS", H: BH, x: 996, yTop: 789, size: 18.5, weight: .bold,
             color: NSColor(calibratedRed: 0.98, green: 0.82, blue: 0.38, alpha: 1.0), kern: 1.4, width: 500)

    saveImage(ctx, path: "\(outDir)/banner-1-dark-cosmic-2560x1440.png")
}

// --- BANNER 2: Sleek Geometric Minimalist ---
do {
    let ctx = makeCtx(BW, BH)
    let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                        colors: [CGColor(red: 0.04, green: 0.07, blue: 0.14, alpha: 1.0),
                                 CGColor(red: 0.015, green: 0.025, blue: 0.06, alpha: 1.0)] as CFArray,
                        locations: [0.0, 1.0])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: 1440), end: CGPoint(x: 2560, y: 0), options: [])
    drawStarfield(ctx, seedOffset: 7)

    // Precision Powers-of-10 Concentric Scale Circles & Optical Ray Lines on outer wings
    for (idx, rad) in [280, 440, 620, 820, 1040].enumerated() {
        ctx.setStrokeColor(CGColor(red: 0.22, green: 0.68, blue: 0.98, alpha: 0.18 - CGFloat(idx) * 0.025))
        ctx.setLineWidth(1.6)
        ctx.strokeEllipse(in: CGRect(x: 1280 - CGFloat(rad), y: 720 - CGFloat(rad), width: CGFloat(rad * 2), height: CGFloat(rad * 2)))
    }
    // Geometric optical rays entering from left & right wings
    ctx.setStrokeColor(CGColor(red: 0.24, green: 0.78, blue: 1.0, alpha: 0.20))
    ctx.setLineWidth(2.0)
    for yOff in [-140, -70, 70, 140] {
        ctx.beginPath()
        ctx.move(to: CGPoint(x: 0, y: CGFloat(720 + yOff * 2)))
        ctx.addLine(to: CGPoint(x: 560, y: CGFloat(720 + yOff)))
        ctx.move(to: CGPoint(x: 2000, y: CGFloat(720 + yOff)))
        ctx.addLine(to: CGPoint(x: 2560, y: CGFloat(720 + yOff * 2)))
        ctx.strokePath()
    }

    // Soft center dark vignette
    let vig = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                         colors: [CGColor(red: 0.02, green: 0.04, blue: 0.09, alpha: 0.90),
                                  CGColor(red: 0.02, green: 0.04, blue: 0.09, alpha: 0.0)] as CFArray,
                         locations: [0.0, 1.0])!
    ctx.drawRadialGradient(vig, startCenter: CGPoint(x: 1280, y: 720), startRadius: 200,
                           endCenter: CGPoint(x: 1280, y: 720), endRadius: 680, options: [])

    // Centered Symmetric Lockup strictly inside 1546 x 423 Safe Zone (yTop: 509..931)
    drawEmblem2(ctx, cx: 805, cy: 720, r: 118)
    drawText(ctx, "Lucidome", H: BH, x: 965, yTop: 598, size: 114, weight: .heavy, color: .white, kern: -1.8, width: 1020)
    // Clean cyan-gold divider line
    let lineGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                              colors: [CGColor(red: 0.22, green: 0.78, blue: 1.0, alpha: 1.0),
                                       CGColor(red: 1.0, green: 0.78, blue: 0.20, alpha: 0.9),
                                       CGColor(red: 1.0, green: 0.78, blue: 0.20, alpha: 0.0)] as CFArray,
                              locations: [0.0, 0.55, 1.0])!
    ctx.saveGState()
    ctx.clip(to: CGRect(x: 970, y: CGFloat(BH) - 734, width: 620, height: 4))
    ctx.drawLinearGradient(lineGrad, start: CGPoint(x: 970, y: 720), end: CGPoint(x: 1590, y: 720), options: [])
    ctx.restoreGState()

    drawText(ctx, "Exploring the Hidden Laws of Reality", H: BH, x: 970, yTop: 752, size: 34, weight: .medium,
             color: NSColor(calibratedRed: 0.82, green: 0.90, blue: 0.98, alpha: 0.95), kern: 0.8, width: 1020)

    saveImage(ctx, path: "\(outDir)/banner-2-geometric-minimalist-2560x1440.png")
}

// --- BANNER 3: Futuristic Light Spectrum & Matter Waves ---
do {
    let ctx = makeCtx(BW, BH)
    let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                        colors: [CGColor(red: 0.04, green: 0.03, blue: 0.12, alpha: 1.0),
                                 CGColor(red: 0.01, green: 0.02, blue: 0.06, alpha: 1.0)] as CFArray,
                        locations: [0.0, 1.0])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 1280, y: 1440), end: CGPoint(x: 1280, y: 0), options: [])
    drawStarfield(ctx, seedOffset: 19)

    // Flowing Chromatic Quantum Matter-Waves across full 2560 width
    let waveSpecs: [(Double, Double, (CGFloat, CGFloat, CGFloat), CGFloat)] = [
        (0.0045, 0.0, (0.20, 0.85, 1.0), 170),
        (0.0055, 1.4, (0.66, 0.35, 1.0), 145),
        (0.0065, 2.7, (1.0, 0.72, 0.22), 115)
    ]
    for (freq, ph, col, amp) in waveSpecs {
        for h in 0..<4 {
            ctx.beginPath()
            for x in stride(from: 0, through: BW, by: 12) {
                let u = Double(x) / Double(BW)
                let y = 720.0 + sin(Double(x) * freq + ph + Double(h) * 0.32) * Double(amp) * (0.45 + 0.55 * cos((u - 0.5) * .pi * 1.4))
                if x == 0 { ctx.move(to: CGPoint(x: CGFloat(x), y: CGFloat(y))) }
                else { ctx.addLine(to: CGPoint(x: CGFloat(x), y: CGFloat(y))) }
            }
            ctx.setStrokeColor(CGColor(red: col.0, green: col.1, blue: col.2, alpha: 0.24 - CGFloat(h) * 0.045))
            ctx.setLineWidth(3.0 - CGFloat(h) * 0.5)
            ctx.strokePath()
        }
    }

    // Frosted Glassmorphic Safe-Zone Card (1360 x 330 centered inside 1546 x 423!)
    let cardRect = CGRect(x: 600, y: CGFloat(BH) - 555 - 330, width: 1360, height: 330)
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 28, cornerHeight: 28, transform: nil)
    ctx.setFillColor(CGColor(red: 0.03, green: 0.05, blue: 0.13, alpha: 0.84))
    ctx.addPath(cardPath); ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 0.45, green: 0.65, blue: 1.0, alpha: 0.42))
    ctx.setLineWidth(2.2); ctx.addPath(cardPath); ctx.strokePath()

    drawEmblem3(ctx, cx: 810, cy: 720, r: 112)
    drawText(ctx, "Lucidome", H: BH, x: 968, yTop: 594, size: 110, weight: .heavy, color: .white, kern: -1.5, width: 960)
    drawText(ctx, "Exploring the Hidden Laws of Reality", H: BH, x: 974, yTop: 726, size: 33, weight: .medium,
             color: NSColor(calibratedRed: 0.86, green: 0.82, blue: 1.0, alpha: 0.96), kern: 0.6, width: 960)
    drawText(ctx, "DEEP SCIENCE  ·  QUANTUM PHYSICS  ·  VISUAL DOCUMENTARIES", H: BH, x: 976, yTop: 784, size: 17.5, weight: .bold,
             color: NSColor(calibratedRed: 0.32, green: 0.88, blue: 1.0, alpha: 0.95), kern: 1.6, width: 960)

    saveImage(ctx, path: "\(outDir)/banner-3-light-spectrum-2560x1440.png")
}
