import Foundation
import AVFoundation
import CoreGraphics
import CoreImage
import AppKit

let W = 1280
let H = 720
let TIMESCALE: Int32 = 15360
let FRAME_TICKS: Int64 = 512 // 15360 / 512 = 30.0 fps exact

let scratchDir = "/Users/hoangminhduc/.gemini/antigravity/brain/f0d3bb74-1ea1-434a-9457-caae9d2ac688/scratch"
let repDir = "\(scratchDir)/replacements"
let srcVideoPath = "/Users/hoangminhduc/Downloads/Can You Keep Zooming In Infinitely.mp4"
let outVideoPath = "/Users/hoangminhduc/Downloads/Youtube/Can You Keep Zooming In Infinitely (Fixed).mp4"

let ciCtx = CIContext(options: [.useSoftwareRenderer: false])

func loadCGImage(_ path: String) -> CGImage {
    guard let nsImg = NSImage(contentsOfFile: path),
          let cg = nsImg.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Failed to load image: \(path)")
    }
    return cg
}

func makeBlurredBackdrop(_ cg: CGImage, radius: Double = 28.0, darken: Double = 0.55) -> CGImage {
    let ci = CIImage(cgImage: cg)
    let scaleX = Double(W) / Double(cg.width)
    let scaleY = Double(H) / Double(cg.height)
    let scale = max(scaleX, scaleY) * 1.12
    let scaled = ci.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
    let ox = (scaled.extent.width - Double(W)) / 2.0
    let oy = (scaled.extent.height - Double(H)) / 2.0
    let cropped = scaled.cropped(to: CGRect(x: ox, y: oy, width: Double(W), height: Double(H)))
        .transformed(by: CGAffineTransform(translationX: -ox, y: -oy))
    let clamped = cropped.clampedToExtent()
        .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: radius])
        .cropped(to: CGRect(x: 0, y: 0, width: Double(W), height: Double(H)))
    let outCG = ciCtx.createCGImage(clamped, from: CGRect(x: 0, y: 0, width: W, height: H))!

    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4,
                        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)!
    ctx.draw(outCG, in: CGRect(x: 0, y: 0, width: W, height: H))
    ctx.setFillColor(CGColor(red: 0.02, green: 0.04, blue: 0.08, alpha: darken))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    return ctx.makeImage()!
}

func makeSepiaPortrait(_ cg: CGImage) -> CGImage {
    let ci = CIImage(cgImage: cg)
        .applyingFilter("CIColorControls", parameters: [
            kCIInputSaturationKey: 0.0,
            kCIInputContrastKey: 1.12,
            kCIInputBrightnessKey: 0.02
        ])
        .applyingFilter("CISepiaTone", parameters: [kCIInputIntensityKey: 0.28])
    return ciCtx.createCGImage(ci, from: ci.extent)!
}

// Note: CoreGraphics default origin is bottom-left (y=0 at bottom, y=720 at top)
func topRect(_ x: CGFloat, _ yFromTop: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
    return CGRect(x: x, y: CGFloat(H) - yFromTop - h, width: w, height: h)
}

func drawText(_ ctx: CGContext, _ text: String, x: CGFloat, yFromTop: CGFloat, size: CGFloat,
              weight: NSFont.Weight = .bold, color: NSColor = .white, align: NSTextAlignment = .left, maxWidth: CGFloat = 1000) {
    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSGraphicsContext.current = nsCtx
    let font = NSFont.systemFont(ofSize: size, weight: weight)
    let para = NSMutableParagraphStyle()
    para.alignment = align
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: para
    ]
    let attrStr = NSAttributedString(string: text, attributes: attrs)
    let sz = attrStr.size()
    let rect = CGRect(x: x, y: CGFloat(H) - yFromTop - sz.height, width: max(maxWidth, sz.width + 8), height: sz.height + 4)
    attrStr.draw(in: rect)
    NSGraphicsContext.restoreGraphicsState()
}

func drawBadge(_ ctx: CGContext, title: String, isAmber: Bool) {
    let font = NSFont.systemFont(ofSize: 15.5, weight: .bold)
    let sz = NSAttributedString(string: title, attributes: [.font: font]).size()
    let bx: CGFloat = 38
    let byTop: CGFloat = 36
    let bh: CGFloat = 34
    let bw: CGFloat = ceil(sz.width) + 30
    let pillRect = topRect(bx, byTop, bw, bh)

    let path = CGPath(roundedRect: pillRect, cornerWidth: 6, cornerHeight: 6, transform: nil)
    ctx.saveGState()
    ctx.setFillColor(CGColor(red: 0.03, green: 0.07, blue: 0.14, alpha: 0.90))
    ctx.addPath(path)
    ctx.fillPath()

    ctx.setStrokeColor(CGColor(red: 0.22, green: 0.45, blue: 0.72, alpha: 0.55))
    ctx.setLineWidth(1.2)
    ctx.addPath(path)
    ctx.strokePath()

    let barRect = topRect(bx + 6, byTop + 6, 4, bh - 12)
    let barPath = CGPath(roundedRect: barRect, cornerWidth: 2, cornerHeight: 2, transform: nil)
    if isAmber {
        ctx.setFillColor(CGColor(red: 0.96, green: 0.64, blue: 0.14, alpha: 1.0))
    } else {
        ctx.setFillColor(CGColor(red: 0.22, green: 0.62, blue: 1.0, alpha: 1.0))
    }
    ctx.addPath(barPath)
    ctx.fillPath()
    ctx.restoreGState()

    drawText(ctx, title, x: bx + 17, yFromTop: byTop + 7, size: 15.5, weight: .bold, color: .white)
}

func drawImageAspectFill(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0, panX: CGFloat = 0, panY: CGFloat = 0, alpha: CGFloat = 1.0) {
    ctx.saveGState()
    ctx.setAlpha(alpha)
    let imgW = CGFloat(img.width)
    let imgH = CGFloat(img.height)
    let scale = max(rect.width / imgW, rect.height / imgH) * zoom
    let drawW = imgW * scale
    let drawH = imgH * scale
    let dx = rect.midX - drawW / 2.0 + panX
    let dy = rect.midY - drawH / 2.0 + panY
    ctx.draw(img, in: CGRect(x: dx, y: dy, width: drawW, height: drawH))
    ctx.restoreGState()
}

func renderClip(path: String, frameCount: Int, previewFrame: Int, previewPath: String, drawFrame: (CGContext, Int, Double) -> Void) {
    if FileManager.default.fileExists(atPath: path) && !path.hasSuffix("seg4.mp4") && !path.hasSuffix("seg5.mp4") {
        print("Reusing existing \(URL(fileURLWithPath: path).lastPathComponent)")
        return
    }
    try? FileManager.default.removeItem(atPath: path)
    let url = URL(fileURLWithPath: path)
    let writer = try! AVAssetWriter(outputURL: url, fileType: .mp4)
    let videoSettings: [String: Any] = [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: W,
        AVVideoHeightKey: H,
        AVVideoCompressionPropertiesKey: [
            AVVideoAverageBitRateKey: 4_500_000,
            AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
            AVVideoMaxKeyFrameIntervalKey: 30
        ]
    ]
    let input = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
    input.expectsMediaDataInRealTime = false
    let attrs: [String: Any] = [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
        kCVPixelBufferWidthKey as String: W,
        kCVPixelBufferHeightKey as String: H
    ]
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attrs)
    writer.add(input)
    writer.startWriting()
    writer.startSession(atSourceTime: .zero)

    let colorSpace = CGColorSpaceCreateDeviceRGB()

    for f in 0..<frameCount {
        while !input.isReadyForMoreMediaData {
            Thread.sleep(forTimeInterval: 0.002)
        }
        var pbOpt: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &pbOpt)
        let pb = pbOpt!
        CVPixelBufferLockBaseAddress(pb, [])
        let base = CVPixelBufferGetBaseAddress(pb)!
        let bpr = CVPixelBufferGetBytesPerRow(pb)
        let ctx = CGContext(data: base, width: W, height: H, bitsPerComponent: 8, bytesPerRow: bpr,
                            space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!
        let progress = Double(f) / Double(max(1, frameCount - 1))
        drawFrame(ctx, f, progress)

        if f == previewFrame {
            if let cg = ctx.makeImage() {
                let rep = NSBitmapImageRep(cgImage: cg)
                if let jpg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.88]) {
                    try? jpg.write(to: URL(fileURLWithPath: previewPath))
                }
            }
        }

        CVPixelBufferUnlockBaseAddress(pb, [])
        let pts = CMTime(value: Int64(f) * FRAME_TICKS, timescale: TIMESCALE)
        adaptor.append(pb, withPresentationTime: pts)
    }

    input.markAsFinished()
    let sem = DispatchSemaphore(value: 0)
    writer.finishWriting { sem.signal() }
    sem.wait()
    print("Rendered \(url.lastPathComponent) (\(frameCount) frames)")
}

// Load all prepared authentic Wikimedia visual assets
let diatomsImg = loadCGImage("\(repDir)/diatoms_optical.jpg")
let cellsImg = loadCGImage("\(repDir)/cells_optical.jpg")
let diatomsBg = makeBlurredBackdrop(diatomsImg, radius: 32, darken: 0.62)

let optLabImg = loadCGImage("\(repDir)/optical_lab_scientist.jpg")
let optObjImg = loadCGImage("\(repDir)/optical_objective_closeup.jpg")

let scherzerRaw = loadCGImage("\(repDir)/otto_scherzer_portrait.jpg")
let scherzerSepia = makeSepiaPortrait(scherzerRaw)
let scherzerBg = makeBlurredBackdrop(scherzerSepia, radius: 36, darken: 0.68)

// ============================================================================
// SEGMENT 1: 169.1000s - 202.1333s (991 frames) — Why Does Reality Blur at 200 nm?
// ============================================================================
renderClip(path: "\(scratchDir)/seg1.mp4", frameCount: 991, previewFrame: 500, previewPath: "\(scratchDir)/preview_seg1.jpg") { ctx, f, p in
    let t = Double(f) / 30.0
    ctx.draw(diatomsBg, in: CGRect(x: 0, y: 0, width: W, height: H))

    // Exact matching center rounded blue-bordered square card (358..922, 78..642)
    let cardRect = topRect(358, 78, 564, 564)
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 10, cornerHeight: 10, transform: nil)

    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.clip()

    // Smooth continuous optical zoom into sub-micron structures + cross-dissolve at midpoint
    let zoom1 = CGFloat(1.04 + p * 0.55)
    drawImageAspectFill(ctx, diatomsImg, in: cardRect, zoom: zoom1, panX: CGFloat(-p * 18), panY: CGFloat(p * 12), alpha: 1.0)
    let crossAlpha = CGFloat(max(0.0, min(1.0, (p - 0.42) / 0.18)))
    if crossAlpha > 0 {
        let zoom2 = CGFloat(1.0 + (p - 0.42) * 0.85)
        drawImageAspectFill(ctx, cellsImg, in: cardRect, zoom: zoom2, alpha: crossAlpha)
    }

    // Animated visible-light wave fronts (400-700 nm) sweeping over sub-200nm Airy diffraction rings
    let waveColors: [(CGFloat, CGFloat, CGFloat)] = [
        (0.25, 0.72, 1.0), (0.30, 0.92, 0.65), (0.98, 0.78, 0.25)
    ]
    for (i, col) in waveColors.enumerated() {
        ctx.setStrokeColor(CGColor(red: col.0, green: col.1, blue: col.2, alpha: 0.28))
        ctx.setLineWidth(2.0)
        ctx.beginPath()
        let yBase = cardRect.minY + 140 + CGFloat(i) * 140
        for xStep in stride(from: Int(cardRect.minX), through: Int(cardRect.maxX), by: 8) {
            let xf = CGFloat(xStep)
            let yf = yBase + CGFloat(sin(Double(xf) * 0.025 - t * 3.2 + Double(i) * 1.3) * 22.0)
            if xStep == Int(cardRect.minX) { ctx.move(to: CGPoint(x: xf, y: yf)) }
            else { ctx.addLine(to: CGPoint(x: xf, y: yf)) }
        }
        ctx.strokePath()
    }

    // Bottom HUD bar inside card showing optical scale hitting the 200 nm blur threshold
    let hudRect = CGRect(x: cardRect.minX, y: cardRect.minY, width: cardRect.width, height: 54)
    ctx.setFillColor(CGColor(red: 0.03, green: 0.07, blue: 0.14, alpha: 0.82))
    ctx.fill(hudRect)
    let currentNm = Int(max(180.0, 2200.0 * pow(0.082, p)))
    let statusTxt = currentNm <= 220 ? "DIFFRACTION BLUR LIMIT (~200 nm)" : "Optical Scale: ~\(currentNm) nm (Visible Light λ = 400–700 nm)"
    let statusColor = currentNm <= 220 ? NSColor(calibratedRed: 1.0, green: 0.72, blue: 0.28, alpha: 1.0) : NSColor(calibratedRed: 0.72, green: 0.88, blue: 1.0, alpha: 1.0)
    drawText(ctx, statusTxt, x: 376, yFromTop: 600, size: 14.5, weight: .semibold, color: statusColor, align: .center, maxWidth: 528)

    ctx.restoreGState()

    // Crisp outer blue border matching original video
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.65, blue: 0.98, alpha: 0.95))
    ctx.setLineWidth(2.4)
    ctx.addPath(cardPath)
    ctx.strokePath()

    drawBadge(ctx, title: "Why Does Reality Blur at 200 nm?", isAmber: false)
}

// ============================================================================
// SEGMENT 2: 225.7000s - 247.4667s (653 frames) — Optical Microscope (Visible Light)
// ============================================================================
renderClip(path: "\(scratchDir)/seg2.mp4", frameCount: 653, previewFrame: 200, previewPath: "\(scratchDir)/preview_seg2.jpg") { ctx, f, p in
    let fullRect = CGRect(x: 0, y: 0, width: W, height: H)
    // Shot A (0..0.52): ZEISS compound light microscope in lab
    // Shot B (0.46..1.0): Macro close-up of ZEISS optical objective lenses
    let zoomA = CGFloat(1.02 + p * 0.12)
    drawImageAspectFill(ctx, optLabImg, in: fullRect, zoom: zoomA, panX: CGFloat(-p * 22), panY: 0, alpha: 1.0)

    let blend = CGFloat(max(0.0, min(1.0, (p - 0.46) / 0.10)))
    if blend > 0 {
        let p2 = max(0.0, (p - 0.46) / 0.54)
        let zoomB = CGFloat(1.03 + p2 * 0.12)
        drawImageAspectFill(ctx, optObjImg, in: fullRect, zoom: zoomB, panX: CGFloat(p2 * 20), panY: CGFloat(-p2 * 10), alpha: blend)
    }

    // Subtle cinematic top/bottom gradient vignette so badge & caption read cleanly
    ctx.setFillColor(CGColor(red: 0.02, green: 0.05, blue: 0.11, alpha: 0.22))
    ctx.fill(fullRect)

    let chipRect = topRect(38, 646, 540, 38)
    let chipPath = CGPath(roundedRect: chipRect, cornerWidth: 8, cornerHeight: 8, transform: nil)
    ctx.setFillColor(CGColor(red: 0.03, green: 0.07, blue: 0.14, alpha: 0.86))
    ctx.addPath(chipPath)
    ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.55, blue: 0.85, alpha: 0.5))
    ctx.setLineWidth(1.2)
    ctx.addPath(chipPath)
    ctx.strokePath()

    let caption = blend < 0.5
        ? "Compound Light Microscope  ·  Visible Spectrum (400–700 nm)"
        : "Glass Objective Turret  ·  Max Optical Magnification ~1,500×"
    drawText(ctx, caption, x: 54, yFromTop: 656, size: 14.5, weight: .semibold,
             color: NSColor(calibratedRed: 0.85, green: 0.93, blue: 1.0, alpha: 1.0))

    drawBadge(ctx, title: "Optical Microscope (Visible Light)", isAmber: true)
}

// ============================================================================
// SEGMENT 3: 500.3667s - 526.3333s (779 frames) — de Broglie Wavelength: λ = h / p
// ============================================================================
renderClip(path: "\(scratchDir)/seg3.mp4", frameCount: 779, previewFrame: 450, previewPath: "\(scratchDir)/preview_seg3.jpg") { ctx, f, p in
    let t = Double(f) / 30.0
    // Exact dark-navy technical background (#072138) matching the video's vector physics scenes
    ctx.setFillColor(CGColor(red: 0.028, green: 0.13, blue: 0.22, alpha: 1.0))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    // Subtle scientific grid
    ctx.setStrokeColor(CGColor(red: 0.15, green: 0.35, blue: 0.55, alpha: 0.16))
    ctx.setLineWidth(1.0)
    for gx in stride(from: 80, to: W, by: 80) {
        ctx.move(to: CGPoint(x: CGFloat(gx), y: 0)); ctx.addLine(to: CGPoint(x: CGFloat(gx), y: CGFloat(H)))
    }
    for gy in stride(from: 80, to: H, by: 80) {
        ctx.move(to: CGPoint(x: 0, y: CGFloat(gy))); ctx.addLine(to: CGPoint(x: CGFloat(W), y: CGFloat(gy)))
    }
    ctx.strokePath()

    // Upper Lane Card: Visible Light Wave (λ ≈ 500 nm)
    let topCard = topRect(70, 110, 1140, 230)
    let topPath = CGPath(roundedRect: topCard, cornerWidth: 12, cornerHeight: 12, transform: nil)
    ctx.setFillColor(CGColor(red: 0.02, green: 0.08, blue: 0.15, alpha: 0.72))
    ctx.addPath(topPath); ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 0.22, green: 0.48, blue: 0.72, alpha: 0.45))
    ctx.setLineWidth(1.4); ctx.addPath(topPath); ctx.strokePath()

    drawText(ctx, "Visible Light Photon   (λ ≈ 500 nm  —  5,000× Too Wide for Atoms)", x: 96, yFromTop: 128, size: 17, weight: .bold,
             color: NSColor(calibratedRed: 0.98, green: 0.78, blue: 0.32, alpha: 1.0))

    // Draw long sweeping 500 nm wave passing unperturbed over tiny atomic lattice dots
    let yTopMid = CGFloat(H) - 245
    for ax in stride(from: 760, through: 1120, by: 36) {
        ctx.setFillColor(CGColor(red: 0.85, green: 0.72, blue: 0.38, alpha: 0.45))
        ctx.fillEllipse(in: CGRect(x: CGFloat(ax - 5), y: yTopMid - 5, width: 10, height: 10))
    }
    ctx.setStrokeColor(CGColor(red: 0.98, green: 0.75, blue: 0.28, alpha: 0.92))
    ctx.setLineWidth(3.5)
    ctx.beginPath()
    for x in stride(from: 100, through: 1170, by: 6) {
        let y = yTopMid + CGFloat(sin(Double(x) * 0.014 - t * 4.0) * 52.0)
        if x == 100 { ctx.move(to: CGPoint(x: CGFloat(x), y: y)) }
        else { ctx.addLine(to: CGPoint(x: CGFloat(x), y: y)) }
    }
    ctx.strokePath()

    // Lower Lane Card: Accelerated Electron Matter-Wave (λ = h / p)
    let botCard = topRect(70, 375, 1140, 275)
    let botPath = CGPath(roundedRect: botCard, cornerWidth: 12, cornerHeight: 12, transform: nil)
    ctx.setFillColor(CGColor(red: 0.02, green: 0.08, blue: 0.15, alpha: 0.78))
    ctx.addPath(botPath); ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 0.22, green: 0.68, blue: 0.98, alpha: 0.65))
    ctx.setLineWidth(1.6); ctx.addPath(botPath); ctx.strokePath()

    // Smoothly ramp accelerating voltage from 100 V -> 300,000 V (300 kV)
    let kV = 0.1 * pow(3000.0, min(1.0, p * 1.15))
    let lambdaPm = max(1.97, 38.7 / sqrt(kV))
    let kvStr = kV >= 10.0 ? String(format: "%.0f kV", kV) : String(format: "%.1f kV", kV)
    let pmStr = String(format: "%.1f pm", lambdaPm)

    drawText(ctx, "Accelerated Electron Matter-Wave   (λ = h / p)   ·   Beam: \(kvStr)  →  λ = \(pmStr)",
             x: 96, yFromTop: 394, size: 17, weight: .bold,
             color: NSColor(calibratedRed: 0.32, green: 0.86, blue: 1.0, alpha: 1.0))

    // Compressed high-frequency cyan de Broglie wave resolving individual crystal atoms
    let yBotMid = CGFloat(H) - 525
    let freq = 0.035 + min(1.0, p * 1.15) * 0.24
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.88, blue: 1.0, alpha: 0.95))
    ctx.setLineWidth(2.6)
    ctx.beginPath()
    for x in stride(from: 100, through: 1170, by: 2) {
        let env = 0.55 + 0.45 * sin(Double(x) * 0.008 - t * 2.0)
        let y = yBotMid + CGFloat(sin(Double(x) * freq - t * 11.0) * 42.0 * env)
        if x == 100 { ctx.move(to: CGPoint(x: CGFloat(x), y: y)) }
        else { ctx.addLine(to: CGPoint(x: CGFloat(x), y: y)) }
    }
    ctx.strokePath()

    // Glowing resolved atomic lattice columns on the right as λ shrinks below 100 pm
    let resolveAlpha = CGFloat(max(0.25, min(1.0, p * 1.4)))
    for ax in stride(from: 760, through: 1120, by: 36) {
        let glowR: CGFloat = 15
        ctx.setFillColor(CGColor(red: 0.25, green: 0.88, blue: 1.0, alpha: 0.25 * resolveAlpha))
        ctx.fillEllipse(in: CGRect(x: CGFloat(ax) - glowR, y: yBotMid - glowR, width: glowR * 2, height: glowR * 2))
        ctx.setFillColor(CGColor(red: 0.98, green: 0.82, blue: 0.36, alpha: resolveAlpha))
        ctx.fillEllipse(in: CGRect(x: CGFloat(ax - 7), y: yBotMid - 7, width: 14, height: 14))
    }

    drawText(ctx, "Higher Momentum  p = mv   ⇒   Shorter Wavelength  λ = h / p   ⇒   Sub-Ångström Atomic Resolution",
             x: 96, yFromTop: 612, size: 14.5, weight: .medium,
             color: NSColor(calibratedRed: 0.75, green: 0.88, blue: 0.98, alpha: 0.92))

    drawBadge(ctx, title: "de Broglie Wavelength: λ = h / p", isAmber: true)
}

// ============================================================================
// SEGMENT 4: 643.3667s - 671.0333s (830 frames) — Otto Scherzer (1936) — Symmetry Theorem
// ============================================================================
renderClip(path: "\(scratchDir)/seg4.mp4", frameCount: 830, previewFrame: 415, previewPath: "\(scratchDir)/preview_seg4.jpg") { ctx, f, p in
    let t = Double(f) / 30.0
    ctx.draw(scherzerBg, in: CGRect(x: 0, y: 0, width: W, height: H))

    // Left Card: Authentic 1935 Stuttgart archival photo of Otto Scherzer (framed crisply without over-upscaling)
    let portRect = topRect(92, 104, 380, 520)
    let portPath = CGPath(roundedRect: portRect, cornerWidth: 10, cornerHeight: 10, transform: nil)
    ctx.saveGState()
    ctx.addPath(portPath)
    ctx.clip()
    ctx.setFillColor(CGColor(red: 0.05, green: 0.08, blue: 0.13, alpha: 0.92))
    ctx.fill(portRect)

    // Crisp archival photo inset at natural sharp scale with subtle frame
    let insetRect = topRect(142, 134, 280, 368)
    let insetPath = CGPath(roundedRect: insetRect, cornerWidth: 8, cornerHeight: 8, transform: nil)
    ctx.saveGState()
    ctx.addPath(insetPath)
    ctx.clip()
    drawImageAspectFill(ctx, scherzerSepia, in: insetRect, zoom: CGFloat(1.0 + p * 0.05), panX: 0, panY: CGFloat(-p * 5))
    ctx.restoreGState()
    ctx.setStrokeColor(CGColor(red: 0.72, green: 0.66, blue: 0.54, alpha: 0.55))
    ctx.setLineWidth(1.5)
    ctx.addPath(insetPath)
    ctx.strokePath()

    let capBar = CGRect(x: portRect.minX, y: portRect.minY, width: portRect.width, height: 96)
    ctx.setFillColor(CGColor(red: 0.03, green: 0.06, blue: 0.12, alpha: 0.92))
    ctx.fill(capBar)
    drawText(ctx, "Otto Scherzer (1909–1982)", x: 108, yFromTop: 544, size: 16.5, weight: .bold, color: .white, align: .center, maxWidth: 348)
    drawText(ctx, "Physicists Congress, Stuttgart (1935)", x: 108, yFromTop: 570, size: 13.0, weight: .medium,
             color: NSColor(calibratedRed: 0.72, green: 0.84, blue: 0.96, alpha: 1.0), align: .center, maxWidth: 348)
    drawText(ctx, "Author of the 1936 Aberration Theorem", x: 108, yFromTop: 592, size: 12.0, weight: .regular,
             color: NSColor(calibratedRed: 0.96, green: 0.76, blue: 0.34, alpha: 0.95), align: .center, maxWidth: 348)
    ctx.restoreGState()

    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.65, blue: 0.98, alpha: 0.95))
    ctx.setLineWidth(2.4)
    ctx.addPath(portPath)
    ctx.strokePath()

    // Right Card: Animated Electron-Optics Diagram of Scherzer's 1936 Symmetry Theorem (Cs > 0)
    let diagRect = topRect(512, 104, 676, 520)
    let diagPath = CGPath(roundedRect: diagRect, cornerWidth: 10, cornerHeight: 10, transform: nil)
    ctx.setFillColor(CGColor(red: 0.03, green: 0.09, blue: 0.17, alpha: 0.90))
    ctx.addPath(diagPath); ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 0.25, green: 0.65, blue: 0.98, alpha: 0.65))
    ctx.setLineWidth(1.8); ctx.addPath(diagPath); ctx.strokePath()

    drawText(ctx, "Scherzer's Theorem (1936):  Why Round Magnetic Lenses Always Blur",
             x: 538, yFromTop: 126, size: 17.5, weight: .bold, color: .white)
    drawText(ctx, "Rotationally Symmetric  +  Static Field  +  Space-Charge Free   ⇒   Cs > 0  (Unavoidable)",
             x: 538, yFromTop: 154, size: 13.5, weight: .semibold,
             color: NSColor(calibratedRed: 0.98, green: 0.76, blue: 0.30, alpha: 1.0))

    let cy = CGFloat(H) - 365
    let lensX: CGFloat = 740

    // Optical axis
    ctx.setStrokeColor(CGColor(red: 0.5, green: 0.7, blue: 0.9, alpha: 0.35))
    ctx.setLineWidth(1.2)
    ctx.setLineDash(phase: 0, lengths: [6, 6])
    ctx.move(to: CGPoint(x: 545, y: cy)); ctx.addLine(to: CGPoint(x: 1155, y: cy))
    ctx.strokePath()
    ctx.setLineDash(phase: 0, lengths: [])

    // Round magnetic polepiece coils (top & bottom) & translucent lens field
    ctx.setFillColor(CGColor(red: 0.20, green: 0.58, blue: 0.95, alpha: 0.16))
    ctx.fillEllipse(in: CGRect(x: lensX - 36, y: cy - 145, width: 72, height: 290))
    ctx.setStrokeColor(CGColor(red: 0.30, green: 0.72, blue: 1.0, alpha: 0.75))
    ctx.setLineWidth(2.0)
    ctx.strokeEllipse(in: CGRect(x: lensX - 36, y: cy - 145, width: 72, height: 290))

    for coilY in [cy + 148, cy - 180] {
        let cRect = CGRect(x: lensX - 42, y: coilY, width: 84, height: 32)
        ctx.setFillColor(CGColor(red: 0.78, green: 0.52, blue: 0.20, alpha: 0.85))
        ctx.fill(cRect)
        ctx.setStrokeColor(CGColor(red: 0.98, green: 0.78, blue: 0.38, alpha: 0.9))
        ctx.stroke(cRect)
    }

    // Paraxial inner electron rays (cyan) -> focus cleanly at x = 1075
    let fParaxial: CGFloat = 1075
    let fOuter: CGFloat = 945
    let pulse = CGFloat(0.75 + 0.25 * sin(t * 3.0))

    for sign: CGFloat in [-1.0, 1.0] {
        // Inner paraxial ray
        let yIn = cy + sign * 44
        ctx.setStrokeColor(CGColor(red: 0.28, green: 0.90, blue: 0.78, alpha: 0.92))
        ctx.setLineWidth(2.4)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: 550, y: yIn))
        ctx.addLine(to: CGPoint(x: lensX, y: yIn))
        ctx.addLine(to: CGPoint(x: fParaxial + 60, y: cy - sign * 44 * (60.0 / (fParaxial - lensX))))
        ctx.strokePath()

        // Outer high-angle ray (amber/red — over-focused by round magnetic field!)
        let yOut = cy + sign * 116
        ctx.setStrokeColor(CGColor(red: 0.98, green: 0.44, blue: 0.34, alpha: 0.95))
        ctx.setLineWidth(2.6)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: 550, y: yOut))
        ctx.addLine(to: CGPoint(x: lensX, y: yOut))
        ctx.addLine(to: CGPoint(x: fParaxial + 60, y: cy - sign * 116 * ((fParaxial + 60 - fOuter) / (fOuter - lensX))))
        ctx.strokePath()
    }

    // Highlight focal mismatch & blur disc
    ctx.setFillColor(CGColor(red: 0.98, green: 0.44, blue: 0.34, alpha: 0.35 * pulse))
    ctx.fillEllipse(in: CGRect(x: 995 - 22, y: cy - 28, width: 44, height: 56))
    drawText(ctx, "Outer Focus (Over-bent)", x: 842, yFromTop: 488, size: 12.5, weight: .semibold,
             color: NSColor(calibratedRed: 0.98, green: 0.52, blue: 0.42, alpha: 1.0))
    drawText(ctx, "Paraxial Focus", x: 1044, yFromTop: 488, size: 12.5, weight: .semibold,
             color: NSColor(calibratedRed: 0.32, green: 0.92, blue: 0.80, alpha: 1.0))
    drawText(ctx, "Solution (60 Years Later): Break rotational symmetry using multipole (hexapole/octupole) correctors.",
             x: 538, yFromTop: 582, size: 13.0, weight: .medium,
             color: NSColor(calibratedRed: 0.78, green: 0.88, blue: 0.98, alpha: 0.95))

    drawBadge(ctx, title: "Otto Scherzer (1936) — Symmetry Theorem", isAmber: false)
}

// ============================================================================
// SEGMENT 5: 1071.6667s - 1103.8667s (966 frames) — Fundamental Resolution of Reality
// ============================================================================
renderClip(path: "\(scratchDir)/seg5.mp4", frameCount: 966, previewFrame: 500, previewPath: "\(scratchDir)/preview_seg5.jpg") { ctx, f, p in
    let t = Double(f) / 30.0
    ctx.setFillColor(CGColor(red: 0.02, green: 0.08, blue: 0.16, alpha: 1.0))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    // Animated 3D quantum spacetime curvature lattice on the left/center
    let cx: CGFloat = 430
    let cy: CGFloat = 340
    for i in -9...9 {
        ctx.setStrokeColor(CGColor(red: 0.22, green: 0.62, blue: 0.96, alpha: 0.24))
        ctx.setLineWidth(1.3)
        ctx.beginPath()
        for j in stride(from: -260, through: 260, by: 12) {
            let gx = Double(i * 28)
            let gy = Double(j)
            let r2 = gx * gx + gy * gy
            let well = -82.0 * exp(-r2 / 14500.0)
            let foam = sin(gx * 0.06 + t * 2.6) * cos(gy * 0.06 - t * 2.2) * 6.5
            let px = cx + CGFloat(gx * 0.92 - gy * 0.36)
            let py = cy + CGFloat(gx * 0.24 + gy * 0.46 + well + foam)
            if j == -260 { ctx.move(to: CGPoint(x: px, y: py)) }
            else { ctx.addLine(to: CGPoint(x: px, y: py)) }
        }
        ctx.strokePath()

        ctx.beginPath()
        for j in stride(from: -260, through: 260, by: 12) {
            let gx = Double(j)
            let gy = Double(i * 28)
            let r2 = gx * gx + gy * gy
            let well = -82.0 * exp(-r2 / 14500.0)
            let foam = sin(gx * 0.06 + t * 2.6) * cos(gy * 0.06 - t * 2.2) * 6.5
            let px = cx + CGFloat(gx * 0.92 - gy * 0.36)
            let py = cy + CGFloat(gx * 0.24 + gy * 0.46 + well + foam)
            if j == -260 { ctx.move(to: CGPoint(x: px, y: py)) }
            else { ctx.addLine(to: CGPoint(x: px, y: py)) }
        }
        ctx.strokePath()
    }

    // Glowing Planck Horizon core & golden photon ring
    let pulse = CGFloat(1.0 + 0.06 * sin(t * 2.8))
    let horizonR: CGFloat = 56 * pulse
    let colors = [
        CGColor(red: 1.0, green: 0.80, blue: 0.32, alpha: 0.85),
        CGColor(red: 0.95, green: 0.45, blue: 0.15, alpha: 0.35),
        CGColor(red: 0.02, green: 0.08, blue: 0.16, alpha: 0.0)
    ] as CFArray
    let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.35, 0.65, 1.0])!
    ctx.drawRadialGradient(grad, startCenter: CGPoint(x: cx, y: cy - 22), startRadius: horizonR * 0.7,
                           endCenter: CGPoint(x: cx, y: cy - 22), endRadius: horizonR * 2.3, options: [])

    ctx.setFillColor(CGColor(red: 0.01, green: 0.02, blue: 0.05, alpha: 1.0))
    ctx.fillEllipse(in: CGRect(x: cx - horizonR, y: cy - 22 - horizonR, width: horizonR * 2, height: horizonR * 2))
    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.84, blue: 0.42, alpha: 0.92))
    ctx.setLineWidth(2.4)
    ctx.strokeEllipse(in: CGRect(x: cx - horizonR, y: cy - 22 - horizonR, width: horizonR * 2, height: horizonR * 2))

    drawText(ctx, "Planck Firewall:  ℓP = 1.6 × 10⁻³⁵ m", x: 230, yFromTop: 616, size: 16.5, weight: .bold,
             color: NSColor(calibratedRed: 1.0, green: 0.82, blue: 0.36, alpha: 1.0), align: .center, maxWidth: 400)

    // Right Panel: Complete Cosmic Zoom Resolution Ladder summarizing the video
    let panel = topRect(770, 96, 456, 554)
    let panelPath = CGPath(roundedRect: panel, cornerWidth: 12, cornerHeight: 12, transform: nil)
    ctx.setFillColor(CGColor(red: 0.02, green: 0.06, blue: 0.12, alpha: 0.86))
    ctx.addPath(panelPath); ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 0.24, green: 0.56, blue: 0.86, alpha: 0.55))
    ctx.setLineWidth(1.5); ctx.addPath(panelPath); ctx.strokePath()

    drawText(ctx, "THE RESOLUTION LIMITS OF REALITY", x: 794, yFromTop: 118, size: 15.0, weight: .bold,
             color: NSColor(calibratedRed: 0.45, green: 0.82, blue: 1.0, alpha: 1.0))

    let rungs: [(String, String, Bool)] = [
        ("10⁻⁴ m  (100 µm)", "Naked Human Eye Limit", false),
        ("2 × 10⁻⁷ m  (200 nm)", "Abbe Visible-Light Diffraction Wall", false),
        ("5 × 10⁻¹¹ m  (0.5 Å)", "Aberration-Corrected Electron STEM", false),
        ("10⁻¹⁵ m  (1 fm)", "Atomic Nucleus & Particle Colliders", false),
        ("1.6 × 10⁻³⁵ m  (ℓP)", "Planck Scale — Black Hole Horizon", true)
    ]

    for (idx, rung) in rungs.enumerated() {
        let ryTop = CGFloat(164 + idx * 92)
        let appear = CGFloat(max(0.28, min(1.0, (p * 3.2) - Double(idx) * 0.22)))
        let rRect = topRect(794, ryTop, 408, 74)
        let rPath = CGPath(roundedRect: rRect, cornerWidth: 8, cornerHeight: 8, transform: nil)
        ctx.saveGState()
        ctx.setAlpha(appear)
        if rung.2 {
            ctx.setFillColor(CGColor(red: 0.24, green: 0.14, blue: 0.04, alpha: 0.88))
            ctx.addPath(rPath); ctx.fillPath()
            ctx.setStrokeColor(CGColor(red: 0.98, green: 0.72, blue: 0.24, alpha: 0.9))
        } else {
            ctx.setFillColor(CGColor(red: 0.05, green: 0.13, blue: 0.23, alpha: 0.82))
            ctx.addPath(rPath); ctx.fillPath()
            ctx.setStrokeColor(CGColor(red: 0.24, green: 0.55, blue: 0.84, alpha: 0.45))
        }
        ctx.setLineWidth(1.3); ctx.addPath(rPath); ctx.strokePath()

        let scaleCol = rung.2
            ? NSColor(calibratedRed: 1.0, green: 0.78, blue: 0.28, alpha: appear)
            : NSColor(calibratedRed: 0.38, green: 0.84, blue: 1.0, alpha: appear)
        drawText(ctx, rung.0, x: 812, yFromTop: ryTop + 13, size: 15.5, weight: .bold, color: scaleCol)
        drawText(ctx, rung.1, x: 812, yFromTop: ryTop + 39, size: 13.5, weight: .medium,
                 color: NSColor(calibratedWhite: 0.92, alpha: appear))
        ctx.restoreGState()
    }

    drawBadge(ctx, title: "Fundamental Resolution of Reality", isAmber: true)

    // Gentle 1.4s fade-out at the very end of the 18m24s video
    if f > 924 {
        let fadeOut = CGFloat(f - 924) / 42.0
        ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: min(1.0, fadeOut)))
        ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    }
}

// ============================================================================
// ASSEMBLE FULL 18m24s COMPOSITION WITH 100% ORIGINAL AUDIO UNTOUCHED
// ============================================================================
print("Assembling final composition...")
let origAsset = AVURLAsset(url: URL(fileURLWithPath: srcVideoPath))
let origVidTrack = origAsset.tracks(withMediaType: .video).first!
let origAudTrack = origAsset.tracks(withMediaType: .audio).first!

let seg1Asset = AVURLAsset(url: URL(fileURLWithPath: "\(scratchDir)/seg1.mp4"))
let seg2Asset = AVURLAsset(url: URL(fileURLWithPath: "\(scratchDir)/seg2.mp4"))
let seg3Asset = AVURLAsset(url: URL(fileURLWithPath: "\(scratchDir)/seg3.mp4"))
let seg4Asset = AVURLAsset(url: URL(fileURLWithPath: "\(scratchDir)/seg4.mp4"))
let seg5Asset = AVURLAsset(url: URL(fileURLWithPath: "\(scratchDir)/seg5.mp4"))

let comp = AVMutableComposition()
let compVid = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
let compAud = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!

// Insert 100% original audio track from start to finish without any cut
try! compAud.insertTimeRange(origAudTrack.timeRange, of: origAudTrack, at: .zero)

struct Piece {
    let track: AVAssetTrack
    let startTick: Int64
    let endTick: Int64
}

let pieces: [Piece] = [
    Piece(track: origVidTrack, startTick: 0,        endTick: 2597376),
    Piece(track: seg1Asset.tracks(withMediaType: .video).first!, startTick: 0, endTick: 507392),
    Piece(track: origVidTrack, startTick: 3104768,  endTick: 3466752),
    Piece(track: seg2Asset.tracks(withMediaType: .video).first!, startTick: 0, endTick: 334336),
    Piece(track: origVidTrack, startTick: 3801088,  endTick: 7685632),
    Piece(track: seg3Asset.tracks(withMediaType: .video).first!, startTick: 0, endTick: 398848),
    Piece(track: origVidTrack, startTick: 8084480,  endTick: 9882112),
    Piece(track: seg4Asset.tracks(withMediaType: .video).first!, startTick: 0, endTick: 424960),
    Piece(track: origVidTrack, startTick: 10307072, endTick: 16460800),
    Piece(track: seg5Asset.tracks(withMediaType: .video).first!, startTick: 0, endTick: 494592)
]

var cursor = CMTime.zero
for p in pieces {
    let range = CMTimeRange(
        start: CMTime(value: p.startTick, timescale: TIMESCALE),
        duration: CMTime(value: p.endTick - p.startTick, timescale: TIMESCALE)
    )
    try! compVid.insertTimeRange(range, of: p.track, at: cursor)
    cursor = CMTimeAdd(cursor, range.duration)
}

print("Total composed video duration: \(cursor.value)/\(cursor.timescale) (\(CMTimeGetSeconds(cursor))s)")

try? FileManager.default.removeItem(atPath: outVideoPath)
guard let exporter = AVAssetExportSession(asset: comp, presetName: AVAssetExportPreset1280x720) else {
    fatalError("Could not create AVAssetExportSession")
}
exporter.outputURL = URL(fileURLWithPath: outVideoPath)
exporter.outputFileType = .mp4
exporter.shouldOptimizeForNetworkUse = true

let expSem = DispatchSemaphore(value: 0)
exporter.exportAsynchronously {
    expSem.signal()
}
expSem.wait()

if exporter.status == .completed {
    print("SUCCESS! Exported fixed video to: \(outVideoPath)")
} else {
    print("EXPORT FAILED: \(String(describing: exporter.error))")
    exit(1)
}
