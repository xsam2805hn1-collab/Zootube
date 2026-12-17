import Foundation
import AppKit
import CoreGraphics
import CoreImage

let W = 1280
let H = 720
let outDir = "/Users/hoangminhduc/Downloads/Youtube/thumbnails"
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

let scratch = "/Users/hoangminhduc/.gemini/antigravity/brain/f0d3bb74-1ea1-434a-9457-caae9d2ac688/scratch"
let ciCtx = CIContext()

func loadImg(_ path: String) -> CGImage {
    let ns = NSImage(contentsOfFile: path)!
    return ns.cgImage(forProposedRect: nil, context: nil, hints: nil)!
}

func topRect(_ x: CGFloat, _ yTop: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
    return CGRect(x: x, y: CGFloat(H) - yTop - h, width: w, height: h)
}

func drawStyledText(_ ctx: CGContext, _ text: String, x: CGFloat, yTop: CGFloat, size: CGFloat,
                    color: NSColor, strokeColor: NSColor = .black, strokeWidth: CGFloat = -5.0,
                    align: NSTextAlignment = .left, maxWidth: CGFloat = 1200) {
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let font = NSFont.systemFont(ofSize: size, weight: .heavy)
    let para = NSMutableParagraphStyle()
    para.alignment = align
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(calibratedWhite: 0, alpha: 0.92)
    shadow.shadowBlurRadius = 18
    shadow.shadowOffset = NSSize(width: 0, height: -5)

    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: para,
        .shadow: shadow
    ]
    let str = NSAttributedString(string: text, attributes: attrs)
    let sz = str.size()
    str.draw(in: CGRect(x: x, y: CGFloat(H) - yTop - sz.height, width: max(maxWidth, sz.width + 20), height: sz.height + 10))
    NSGraphicsContext.restoreGraphicsState()
}

func savePNG(_ ctx: CGContext, _ path: String) {
    let cg = ctx.makeImage()!
    let rep = NSBitmapImageRep(cgImage: cg)
    let png = rep.representation(using: .png, properties: [:])!
    try! png.write(to: URL(fileURLWithPath: path))
    print("Saved \(URL(fileURLWithPath: path).lastPathComponent) (\(png.count / 1024) KB)")
}

func makeContext() -> CGContext {
    return CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4,
                     space: CGColorSpaceCreateDeviceRGB(),
                     bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)!
}

let irisFrame = loadImg("\(scratch)/frames/frame_0_15s.jpg")
// Crop clean square iris from frame_0_15s (960x540 -> center square 270..690, 60..480)
let irisSquare = irisFrame.cropping(to: CGRect(x: 274, y: 62, width: 412, height: 416))!
let diatoms = loadImg("\(scratch)/replacements/diatoms_optical.jpg")

// ============================================================================
// THUMBNAIL A: 3-Panel Scale Ladder (200 nm Blur -> 0.1 nm Atom -> 10^-35 m Black Hole)
// ============================================================================
do {
    let ctx = makeContext()
    ctx.setFillColor(CGColor(red: 0.02, green: 0.04, blue: 0.09, alpha: 1.0))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    // Panel 1 (Left: x=0..420): Blurry Optical Limit (200 nm)
    ctx.saveGState()
    let p1 = CGRect(x: 0, y: 0, width: 422, height: H)
    ctx.clip(to: p1)
    let blurred = CIImage(cgImage: diatoms).clampedToExtent()
        .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 9.0])
    let bCG = ciCtx.createCGImage(blurred, from: CGRect(x: 150, y: 100, width: 850, height: 1000))!
    ctx.draw(bCG, in: p1)
    ctx.setFillColor(CGColor(red: 0.02, green: 0.06, blue: 0.14, alpha: 0.38))
    ctx.fill(p1)
    ctx.restoreGState()

    // Panel 2 (Center: x=426..850): Crisp Glowing Atomic Lattice (0.1 nm)
    ctx.saveGState()
    let p2 = CGRect(x: 426, y: 0, width: 424, height: H)
    ctx.clip(to: p2)
    ctx.setFillColor(CGColor(red: 0.02, green: 0.10, blue: 0.20, alpha: 1.0))
    ctx.fill(p2)
    let cols = [
        CGColor(red: 0.22, green: 0.88, blue: 1.0, alpha: 0.95),
        CGColor(red: 0.10, green: 0.45, blue: 0.85, alpha: 0.35),
        CGColor(red: 0.02, green: 0.10, blue: 0.20, alpha: 0.0)
    ] as CFArray
    let atomGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0.0, 0.45, 1.0])!
    for row in 0..<7 {
        for col in 0..<5 {
            let ax = CGFloat(468 + col * 86 + (row % 2) * 43)
            let ay = CGFloat(85 + row * 98)
            ctx.drawRadialGradient(atomGrad, startCenter: CGPoint(x: ax, y: ay), startRadius: 3,
                                   endCenter: CGPoint(x: ax, y: ay), endRadius: 42, options: [])
        }
    }
    ctx.restoreGState()

    // Panel 3 (Right: x=854..1280): Planck Black Hole Firewall (10^-35 m)
    ctx.saveGState()
    let p3 = CGRect(x: 854, y: 0, width: 426, height: H)
    ctx.clip(to: p3)
    ctx.setFillColor(CGColor(red: 0.03, green: 0.02, blue: 0.07, alpha: 1.0))
    ctx.fill(p3)
    let bhCenter = CGPoint(x: 1068, y: 375)
    // Warped grid lines
    ctx.setStrokeColor(CGColor(red: 0.95, green: 0.55, blue: 0.18, alpha: 0.32))
    ctx.setLineWidth(1.8)
    for i in -6...6 {
        ctx.beginPath()
        for y in stride(from: 0, through: H, by: 16) {
            let dx = Double(i * 38)
            let dy = Double(y) - Double(bhCenter.y)
            let pull = 1.0 - 0.55 * exp(-(dx*dx + dy*dy) / 26000.0)
            let px = bhCenter.x + CGFloat(dx * pull)
            if y == 0 { ctx.move(to: CGPoint(x: px, y: CGFloat(y))) }
            else { ctx.addLine(to: CGPoint(x: px, y: CGFloat(y))) }
        }
        ctx.strokePath()
    }
    let bhCols = [
        CGColor(red: 1.0, green: 0.88, blue: 0.42, alpha: 1.0),
        CGColor(red: 0.98, green: 0.45, blue: 0.10, alpha: 0.65),
        CGColor(red: 0.03, green: 0.02, blue: 0.07, alpha: 0.0)
    ] as CFArray
    let bhGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bhCols, locations: [0.36, 0.58, 1.0])!
    ctx.drawRadialGradient(bhGrad, startCenter: bhCenter, startRadius: 65, endCenter: bhCenter, endRadius: 200, options: [])
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1.0))
    ctx.fillEllipse(in: CGRect(x: bhCenter.x - 84, y: bhCenter.y - 84, width: 168, height: 168))
    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.86, blue: 0.42, alpha: 0.95))
    ctx.setLineWidth(4.0)
    ctx.strokeEllipse(in: CGRect(x: bhCenter.x - 84, y: bhCenter.y - 84, width: 168, height: 168))
    ctx.restoreGState()

    // Dividers
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.85))
    ctx.fill(CGRect(x: 421, y: 0, width: 5, height: H))
    ctx.fill(CGRect(x: 850, y: 0, width: 5, height: H))

    // Top scale badges
    let pills: [(CGFloat, String, NSColor)] = [
        (46, "200 nm", NSColor(calibratedRed: 0.78, green: 0.90, blue: 1.0, alpha: 1.0)),
        (482, "0.1 nm", NSColor(calibratedRed: 0.30, green: 0.92, blue: 1.0, alpha: 1.0)),
        (896, "10⁻³⁵ m", NSColor(calibratedRed: 1.0, green: 0.80, blue: 0.25, alpha: 1.0))
    ]
    for (px, label, col) in pills {
        let r = topRect(px, 28, 320, 62)
        let pth = CGPath(roundedRect: r, cornerWidth: 14, cornerHeight: 14, transform: nil)
        ctx.setFillColor(CGColor(red: 0.02, green: 0.05, blue: 0.12, alpha: 0.85))
        ctx.addPath(pth); ctx.fillPath()
        drawStyledText(ctx, label, x: px, yTop: 32, size: 44, color: col, strokeWidth: -3.0, align: .center, maxWidth: 320)
    }

    // Bottom dark gradient for punchy title (avoiding bottom-right timestamp safe zone!)
    let botGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                             colors: [CGColor(red: 0, green: 0, blue: 0, alpha: 0.0),
                                      CGColor(red: 0, green: 0, blue: 0, alpha: 0.92)] as CFArray,
                             locations: [0.0, 1.0])!
    ctx.drawLinearGradient(botGrad, start: CGPoint(x: 640, y: 290), end: CGPoint(x: 640, y: 0), options: [])

    drawStyledText(ctx, "THE HARD LIMIT", x: 46, yTop: 505, size: 84,
                   color: .white, strokeWidth: -5.5)
    drawStyledText(ctx, "OF REALITY", x: 46, yTop: 595, size: 88,
                   color: NSColor(calibratedRed: 1.0, green: 0.80, blue: 0.20, alpha: 1.0), strokeWidth: -5.5)

    savePNG(ctx, "\(outDir)/thumbnail-A-scale-limit-1280x720.png")
}

// ============================================================================
// THUMBNAIL B: Nested Infinite Zoom Tunnel (Human Eye -> Atoms -> Black Hole Core)
// ============================================================================
do {
    let ctx = makeContext()
    ctx.setFillColor(CGColor(red: 0.02, green: 0.03, blue: 0.07, alpha: 1.0))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    // Right side focal composition (x=780, y=360) so giant bold left text pops on mobile!
    let focal = CGPoint(x: 835, y: 360)

    // Outer ring: Human Iris zoomed huge
    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: focal.x - 410, y: focal.y - 410, width: 820, height: 820))
    ctx.clip()
    ctx.draw(irisSquare, in: CGRect(x: focal.x - 420, y: focal.y - 420, width: 840, height: 840))
    ctx.restoreGState()

    // Middle cyan zoom reticle ring -> glowing cyan atomic ring
    ctx.saveGState()
    let midR: CGFloat = 220
    ctx.addEllipse(in: CGRect(x: focal.x - midR, y: focal.y - midR, width: midR * 2, height: midR * 2))
    ctx.clip()
    ctx.setFillColor(CGColor(red: 0.02, green: 0.11, blue: 0.22, alpha: 0.96))
    ctx.fill(CGRect(x: focal.x - midR, y: focal.y - midR, width: midR * 2, height: midR * 2))
    let aCols = [
        CGColor(red: 0.28, green: 0.92, blue: 1.0, alpha: 0.95),
        CGColor(red: 0.02, green: 0.11, blue: 0.22, alpha: 0.0)
    ] as CFArray
    let aG = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: aCols, locations: [0.0, 1.0])!
    for r in -3...3 {
        for c in -3...3 {
            let p = CGPoint(x: focal.x + CGFloat(c * 58 + (abs(r) % 2) * 29), y: focal.y + CGFloat(r * 52))
            ctx.drawRadialGradient(aG, startCenter: p, startRadius: 2, endCenter: p, endRadius: 28, options: [])
        }
    }
    ctx.restoreGState()
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.85, blue: 1.0, alpha: 0.95))
    ctx.setLineWidth(5.0)
    ctx.strokeEllipse(in: CGRect(x: focal.x - midR, y: focal.y - midR, width: midR * 2, height: midR * 2))

    // Inner core: Glowing Golden Black Hole inside the pupil!
    let coreCols = [
        CGColor(red: 1.0, green: 0.88, blue: 0.38, alpha: 1.0),
        CGColor(red: 0.98, green: 0.42, blue: 0.08, alpha: 0.8),
        CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
    ] as CFArray
    let coreG = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: coreCols, locations: [0.42, 0.65, 1.0])!
    ctx.drawRadialGradient(coreG, startCenter: focal, startRadius: 48, endCenter: focal, endRadius: 145, options: [])
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1.0))
    ctx.fillEllipse(in: CGRect(x: focal.x - 68, y: focal.y - 68, width: 136, height: 136))
    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.86, blue: 0.38, alpha: 1.0))
    ctx.setLineWidth(4.0)
    ctx.strokeEllipse(in: CGRect(x: focal.x - 68, y: focal.y - 68, width: 136, height: 136))

    // Left dark vignette fade for razor-sharp text legibility
    let leftGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                              colors: [CGColor(red: 0.02, green: 0.03, blue: 0.08, alpha: 0.97),
                                       CGColor(red: 0.02, green: 0.03, blue: 0.08, alpha: 0.82),
                                       CGColor(red: 0.02, green: 0.03, blue: 0.08, alpha: 0.0)] as CFArray,
                              locations: [0.0, 0.55, 1.0])!
    ctx.drawLinearGradient(leftGrad, start: CGPoint(x: 0, y: 360), end: CGPoint(x: 760, y: 360), options: [])

    drawStyledText(ctx, "ZOOM", x: 52, yTop: 145, size: 112, color: .white, strokeWidth: -6.0)
    drawStyledText(ctx, "TOO FAR", x: 52, yTop: 265, size: 104, color: .white, strokeWidth: -6.0)
    drawStyledText(ctx, "→ BLACK HOLE", x: 52, yTop: 405, size: 74,
                   color: NSColor(calibratedRed: 1.0, green: 0.76, blue: 0.18, alpha: 1.0), strokeWidth: -5.0)

    savePNG(ctx, "\(outDir)/thumbnail-B-zoom-black-hole-1280x720.png")
}

// ============================================================================
// THUMBNAIL C: Minimalist Cosmic Question ("DOES REALITY HAVE PIXELS?")
// ============================================================================
do {
    let ctx = makeContext()
    ctx.setFillColor(CGColor(red: 0.02, green: 0.05, blue: 0.11, alpha: 1.0))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    // Right half: Glowing quantum "pixel" spacetime blocks breaking apart around Planck length
    for gx in stride(from: 560, to: 1260, by: 46) {
        for gy in stride(from: 20, to: 700, by: 46) {
            let dx = Double(gx - 930)
            let dy = Double(gy - 360)
            let dist = sqrt(dx * dx + dy * dy)
            if dist < 350 {
                let norm = 1.0 - dist / 350.0
                let alpha = CGFloat(0.12 + 0.78 * pow(norm, 1.7))
                let isHot = dist < 135
                if isHot {
                    ctx.setFillColor(CGColor(red: 1.0, green: 0.75, blue: 0.22, alpha: alpha * 0.85))
                    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.90, blue: 0.50, alpha: alpha))
                } else {
                    ctx.setFillColor(CGColor(red: 0.12, green: 0.55, blue: 0.95, alpha: alpha * 0.55))
                    ctx.setStrokeColor(CGColor(red: 0.35, green: 0.85, blue: 1.0, alpha: alpha * 0.9))
                }
                let box = CGRect(x: CGFloat(gx), y: CGFloat(gy), width: 40, height: 40)
                ctx.fill(box)
                ctx.setLineWidth(2.0)
                ctx.stroke(box)
            }
        }
    }

    // Center dark Planck singularity inside pixel grid
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1.0))
    ctx.fillEllipse(in: CGRect(x: 930 - 72, y: 360 - 72, width: 144, height: 144))
    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.85, blue: 0.35, alpha: 1.0))
    ctx.setLineWidth(4.5)
    ctx.strokeEllipse(in: CGRect(x: 930 - 72, y: 360 - 72, width: 144, height: 144))
    drawStyledText(ctx, "10⁻³⁵ m", x: 780, yTop: 339, size: 32,
                   color: NSColor(calibratedRed: 1.0, green: 0.84, blue: 0.32, alpha: 1.0),
                   strokeWidth: 0, align: .center, maxWidth: 300)

    // Bold left editorial headline
    drawStyledText(ctx, "DOES", x: 56, yTop: 120, size: 102, color: .white, strokeWidth: -5.5)
    drawStyledText(ctx, "REALITY", x: 56, yTop: 235, size: 102, color: .white, strokeWidth: -5.5)
    drawStyledText(ctx, "HAVE", x: 56, yTop: 350, size: 102, color: .white, strokeWidth: -5.5)
    drawStyledText(ctx, "PIXELS?", x: 56, yTop: 465, size: 112,
                   color: NSColor(calibratedRed: 0.25, green: 0.88, blue: 1.0, alpha: 1.0), strokeWidth: -6.0)

    savePNG(ctx, "\(outDir)/thumbnail-C-reality-pixels-1280x720.png")
}
