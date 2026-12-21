import AVFoundation
import AppKit
import CoreGraphics
import CoreImage
import Foundation

// ============================================================================
// Bienac-Style 1080p Documentary Motion-Compositor Engine (Project 02: PFAS)
// Renders a 60-second (1920x1080 @ 30fps) visual proof-of-concept reel
// demonstrating Bienac's exact 3-plane archival grammar:
//   - Warm dark charcoal-sepia canvas + notebook grid + film vignette
//   - Desaturated archival .mp4 B-roll background plane
//   - White-bordered archival photo cards & 2.5D differential parallax
//   - Declassified DuPont memo card with animated highlighter sweeps
//   - Composite vector Ohio River plume map & C-F bond / $17.5T data graphics
//   - Clean 3-tier humanist sans-serif typography + subtle 'Lu' watermark
// ============================================================================

let W: Int = 1920
let H: Int = 1080
let FPS: Int32 = 30
let DURATION_SEC: Double = 60.0
let TOTAL_FRAMES: Int = Int(DURATION_SEC * Double(FPS))

let baseDir = "/Users/hoangminhduc/Downloads/Youtube"
let projDir = "\(baseDir)/projects/02-forever-chemicals"
let imgDir = "\(projDir)/assets/images"
let vidDir = "\(projDir)/assets/videos"
let outPath = "\(projDir)/Bienac-Style-Preview-1080p.mp4"

// Helper: Load CGImage by prefix slug (handles .jpg or .png)
func loadImage(slug: String) -> CGImage? {
    let fm = FileManager.default
    guard let files = try? fm.contentsOfDirectory(atPath: imgDir) else { return nil }
    guard let match = files.first(where: { $0.hasPrefix(slug) }) else { return nil }
    let full = "\(imgDir)/\(match)"
    guard let nsImg = NSImage(contentsOfFile: full) else { return nil }
    var rect = CGRect(origin: .zero, size: nsImg.size)
    return nsImg.cgImage(forProposedRect: &rect, context: nil, hints: nil)
}

// Helper: Pre-extract sequential frames from an MP4 B-roll clip at 30fps
class BRollClip {
    let asset: AVURLAsset
    var reader: AVAssetReader?
    var output: AVAssetReaderTrackOutput?
    var lastFrame: CGImage?
    let ciContext: CIContext

    init?(filename: String, ciContext: CIContext) {
        let path = "\(vidDir)/\(filename)"
        guard FileManager.default.fileExists(atPath: path) else { return nil }
        self.asset = AVURLAsset(url: URL(fileURLWithPath: path))
        self.ciContext = ciContext
        resetReader(startSeconds: 65.0)
    }

    func resetReader(startSeconds: Double) {
        guard let track = asset.tracks(withMediaType: .video).first else { return }
        guard let r = try? AVAssetReader(asset: asset) else { return }
        let dur = CMTimeGetSeconds(asset.duration)
        let safeStart = (dur > startSeconds + 5.0) ? startSeconds : 0.0
        r.timeRange = CMTimeRange(
            start: CMTime(seconds: safeStart, preferredTimescale: 600),
            duration: CMTime(seconds: max(12.0, dur - safeStart), preferredTimescale: 600)
        )
        let settings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        let out = AVAssetReaderTrackOutput(track: track, outputSettings: settings)
        out.alwaysCopiesSampleData = false
        if r.canAdd(out) {
            r.add(out)
            r.startReading()
            self.reader = r
            self.output = out
        }
    }

    func nextFrame() -> CGImage? {
        guard let out = output else { return lastFrame }
        if let sb = out.copyNextSampleBuffer(), let pb = CMSampleBufferGetImageBuffer(sb) {
            // Desaturate + warm-sepia grade via CoreImage
            var ci = CIImage(cvPixelBuffer: pb)
            if let ctrl = CIFilter(name: "CIColorControls") {
                ctrl.setValue(ci, forKey: kCIInputImageKey)
                ctrl.setValue(0.28, forKey: kCIInputSaturationKey)
                ctrl.setValue(1.06, forKey: kCIInputContrastKey)
                ctrl.setValue(-0.04, forKey: kCIInputBrightnessKey)
                if let o = ctrl.outputImage { ci = o }
            }
            if let cg = ciContext.createCGImage(ci, from: ci.extent) {
                lastFrame = cg
                return cg
            }
        }
        return lastFrame
    }
}

func smoothStep(_ edge0: CGFloat, _ edge1: CGFloat, _ x: CGFloat) -> CGFloat {
    if edge1 <= edge0 { return x >= edge1 ? 1.0 : 0.0 }
    let t = max(0.0, min(1.0, (x - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)
}

func cgColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    return CGColor(srgbRed: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}

func nsColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> NSColor {
    return NSColor(srgbRed: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}

//Bienac Palette
let colIvory = nsColor(242, 239, 233)
let colWarmGray = nsColor(184, 178, 166)
let colSlateBlue = nsColor(124, 152, 176)
let colGold = nsColor(229, 201, 123)
let colCrimson = nsColor(217, 83, 79)
let colFluorine = nsColor(74, 222, 128)

// Draw text helper using NSGraphicsContext over CGContext (bottom-left origin)
func drawText(
    _ ctx: CGContext,
    _ text: String,
    x: CGFloat,
    y: CGFloat,
    size: CGFloat,
    weight: NSFont.Weight = .medium,
    color: NSColor = colIvory,
    alpha: CGFloat = 1.0,
    mono: Bool = false,
    alignRight: Bool = false
) {
    if alpha <= 0.01 { return }
    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSGraphicsContext.current = nsCtx

    let font = mono
        ? NSFont.monospacedSystemFont(ofSize: size, weight: weight)
        : NSFont.systemFont(ofSize: size, weight: weight)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(calibratedWhite: 0.0, alpha: 0.65 * alpha)
    shadow.shadowBlurRadius = 8.0
    shadow.shadowOffset = NSSize(width: 0, height: -2)

    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color.withAlphaComponent(color.alphaComponent * alpha),
        .shadow: shadow
    ]
    let attrStr = NSAttributedString(string: text, attributes: attrs)
    let sz = attrStr.size()
    let drawX = alignRight ? (x - sz.width) : x
    attrStr.draw(at: NSPoint(x: drawX, y: y))
    NSGraphicsContext.restoreGraphicsState()
}

// Draw Bienac 3-tier label block + optional left accent bar
func drawBienacLabel(
    _ ctx: CGContext,
    tier1: String,
    tier2: String,
    tier3: String,
    x: CGFloat,
    y: CGFloat,
    progress: CGFloat,
    goldTitle: Bool = false
) {
    let a1 = smoothStep(0.0, 0.35, progress)
    let a2 = smoothStep(0.18, 0.55, progress)
    let a3 = smoothStep(0.35, 0.75, progress)
    let slide = (1.0 - a1) * 18.0

    // Thin vertical gold rule
    ctx.saveGState()
    ctx.setFillColor(cgColor(229, 201, 123, 0.85 * a1))
    ctx.fill(CGRect(x: x - 18, y: y - 54 - slide, width: 3.0, height: 96.0))
    ctx.restoreGState()

    drawText(ctx, tier1, x: x, y: y - slide, size: 42, weight: .semibold, color: goldTitle ? colGold : colIvory, alpha: a1)
    drawText(ctx, tier2, x: x, y: y - 36 - slide, size: 24, weight: .regular, color: colWarmGray, alpha: a2)
    drawText(ctx, tier3, x: x, y: y - 64 - slide, size: 19, weight: .regular, color: colSlateBlue, alpha: a3)
}

// Draw Aspect-Fill image inside rect
func drawImageAspectFill(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0, alpha: CGFloat = 1.0) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.setAlpha(alpha)
    ctx.addRect(rect)
    ctx.clip()

    let iw = CGFloat(img.width)
    let ih = CGFloat(img.height)
    let scale = max(rect.width / iw, rect.height / ih) * zoom
    let dw = iw * scale
    let dh = ih * scale
    let dx = rect.midX - dw * 0.5
    let dy = rect.midY - dh * 0.5
    ctx.draw(img, in: CGRect(x: dx, y: dy, width: dw, height: dh))
    ctx.restoreGState()
}

// Draw Bienac Vintage White-Bordered Archival Photo Card with 2.5D tilt & metadata stamp
func drawArchivalCard(
    _ ctx: CGContext,
    image: CGImage?,
    center: CGPoint,
    size: CGSize,
    angleDeg: CGFloat,
    zoom: CGFloat,
    alpha: CGFloat,
    stamp: String
) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    ctx.rotate(by: angleDeg * .pi / 180.0)

    let outer = CGRect(x: -size.width * 0.5, y: -size.height * 0.5, width: size.width, height: size.height)
    let pad: CGFloat = 14.0
    let bottomPad: CGFloat = 38.0
    let inner = CGRect(
        x: outer.minX + pad,
        y: outer.minY + bottomPad,
        width: outer.width - pad * 2,
        height: outer.height - pad - bottomPad
    )

    // Drop shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 32, color: cgColor(0, 0, 0, 0.72 * alpha))
    ctx.setFillColor(cgColor(240, 236, 226, alpha))
    let path = CGPath(roundedRect: outer, cornerWidth: 4, cornerHeight: 4, transform: nil)
    ctx.addPath(path)
    ctx.fillPath()
    ctx.restoreGState()

    if let img = image {
        drawImageAspectFill(ctx, img, in: inner, zoom: zoom, alpha: alpha)
        // Subtle inner border
        ctx.setStrokeColor(cgColor(40, 35, 28, 0.25 * alpha))
        ctx.setLineWidth(1.0)
        ctx.stroke(inner)
    }

    // Archival catalog stamp on bottom paper margin
    drawText(
        ctx,
        stamp,
        x: outer.minX + pad,
        y: outer.minY + 11,
        size: 13,
        weight: .medium,
        color: nsColor(65, 58, 48),
        alpha: alpha * 0.88,
        mono: true
    )
    ctx.restoreGState()
}

// Draw thin curved vector leader line with glowing circular endpoint (Bienac signature)
func drawLeaderArc(_ ctx: CGContext, from p0: CGPoint, control pc: CGPoint, to p1: CGPoint, progress: CGFloat, color: CGColor) {
    let p = smoothStep(0.0, 1.0, progress)
    if p <= 0.01 { return }
    ctx.saveGState()
    ctx.setStrokeColor(color)
    ctx.setLineWidth(1.8)
    let steps = max(2, Int(40.0 * p))
    ctx.beginPath()
    for i in 0...steps {
        let t = (CGFloat(i) / 40.0)
        let mt = 1.0 - t
        let x = mt * mt * p0.x + 2 * mt * t * pc.x + t * t * p1.x
        let y = mt * mt * p0.y + 2 * mt * t * pc.y + t * t * p1.y
        if i == 0 { ctx.move(to: CGPoint(x: x, y: y)) }
        else { ctx.addLine(to: CGPoint(x: x, y: y)) }
    }
    ctx.strokePath()

    // Endpoint circle at current tip
    let t = p
    let mt = 1.0 - t
    let tx = mt * mt * p0.x + 2 * mt * t * pc.x + t * t * p1.x
    let ty = mt * mt * p0.y + 2 * mt * t * pc.y + t * t * p1.y
    ctx.setFillColor(color)
    ctx.fillEllipse(in: CGRect(x: tx - 4.5, y: ty - 4.5, width: 9.0, height: 9.0))
    ctx.restoreGState()
}

// Draw Plane 0: Warm dark sepia/charcoal archival canvas + subtle architectural grid + vignette
func drawBaseCanvas(_ ctx: CGContext, frameIdx: Int) {
    let rect = CGRect(x: 0, y: 0, width: W, height: H)
    let cs = CGColorSpaceCreateDeviceRGB()
    let gradColors = [
        cgColor(34, 28, 22, 1.0),
        cgColor(19, 16, 13, 1.0),
        cgColor(10, 9, 8, 1.0)
    ] as CFArray
    let locs: [CGFloat] = [0.0, 0.62, 1.0]
    if let grad = CGGradient(colorsSpace: cs, colors: gradColors, locations: locs) {
        let c = CGPoint(x: CGFloat(W) * 0.5, y: CGFloat(H) * 0.54)
        ctx.drawRadialGradient(grad, startCenter: c, startRadius: 0, endCenter: c, endRadius: 1120, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    } else {
        ctx.setFillColor(cgColor(18, 15, 12, 1.0))
        ctx.fill(rect)
    }

    // Subtle 48px notebook/architectural grid (Bienac scroll collage signature)
    ctx.saveGState()
    ctx.setStrokeColor(cgColor(242, 239, 233, 0.038))
    ctx.setLineWidth(1.0)
    let gridStep: CGFloat = 48.0
    let drift = CGFloat(frameIdx % 240) * 0.2
    var gx = -gridStep + drift
    while gx < CGFloat(W) + gridStep {
        ctx.move(to: CGPoint(x: gx, y: 0))
        ctx.addLine(to: CGPoint(x: gx, y: CGFloat(H)))
        gx += gridStep
    }
    var gy: CGFloat = 0
    while gy < CGFloat(H) {
        ctx.move(to: CGPoint(x: 0, y: gy))
        ctx.addLine(to: CGPoint(x: CGFloat(W), y: gy))
        gy += gridStep
    }
    ctx.strokePath()
    ctx.restoreGState()
}

// Draw Soft Vignette + Top/Bottom Cinema Subtle Gradient + Bottom-Right 'Lu' Watermark
func drawForegroundPolish(_ ctx: CGContext, chapterText: String, globalSec: Double) {
    let cs = CGColorSpaceCreateDeviceRGB()
    let vigColors = [
        cgColor(0, 0, 0, 0.0),
        cgColor(0, 0, 0, 0.48)
    ] as CFArray
    let locs: [CGFloat] = [0.52, 1.0]
    if let grad = CGGradient(colorsSpace: cs, colors: vigColors, locations: locs) {
        let c = CGPoint(x: CGFloat(W) * 0.5, y: CGFloat(H) * 0.5)
        ctx.drawRadialGradient(grad, startCenter: c, startRadius: 300, endCenter: c, endRadius: 1120, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    // Minimalist horizontal U-bracket timeline progress bar along top-right
    let bx: CGFloat = 1450
    let by: CGFloat = 1018
    let bw: CGFloat = 390
    ctx.saveGState()
    ctx.setStrokeColor(cgColor(229, 201, 123, 0.38))
    ctx.setLineWidth(1.5)
    ctx.move(to: CGPoint(x: bx, y: by + 7))
    ctx.addLine(to: CGPoint(x: bx, y: by))
    ctx.addLine(to: CGPoint(x: bx + bw, y: by))
    ctx.addLine(to: CGPoint(x: bx + bw, y: by + 7))
    ctx.strokePath()

    let prog = CGFloat(globalSec / DURATION_SEC)
    ctx.setFillColor(cgColor(229, 201, 123, 0.72))
    ctx.fill(CGRect(x: bx + 3, y: by + 3, width: (bw - 6) * prog, height: 3.5))
    ctx.restoreGState()

    drawText(ctx, chapterText, x: bx + bw, y: by + 13, size: 14, weight: .medium, color: colWarmGray, alpha: 0.72, mono: true, alignRight: true)

    // Subtle 'Lu' translucent watermark bottom-right (matching Bienac corner mark)
    drawText(ctx, "Lu · LUCIDOME ARCHIVE", x: 1852, y: 36, size: 15, weight: .semibold, color: colIvory, alpha: 0.34, alignRight: true)
}

print("Loading archival images & B-roll videos...")
let ciCtx = CIContext(options: [.useSoftwareRenderer: false])

let imgBlood = loadImage(slug: "act01_01_blood_vials_lab")
let imgKorea = loadImage(slug: "act01_02_korean_war_medics_1950")
let imgPFOA  = loadImage(slug: "act01_03_pfoa_3d_molecule")
let imgK25   = loadImage(slug: "act02_02_oak_ridge_k25_aerial")
let imgOakW  = loadImage(slug: "act02_03_oak_ridge_workers_1945")
let imgPan   = loadImage(slug: "act03_01_teflon_nonstick_pan")
let imgOhio  = loadImage(slug: "act04_01_ohio_river_parkersburg")
let imgPFOS  = loadImage(slug: "act04_02_pfos_3d_structure")
let imgCows  = loadImage(slug: "act05_01_hereford_cattle_pasture")
let imgFoam  = loadImage(slug: "act05_02_chemical_foam_polluted_creek")
let imgBoxes = loadImage(slug: "act06_02_archival_document_boxes")
let imgPolar = loadImage(slug: "act09_01_antarctica_tibetan_rain_ice")

let brollLab   = BRollClip(filename: "vid07_medical_blood_laboratory_research.mp4", ciContext: ciCtx)
let brollAtom  = BRollClip(filename: "vid02_atomic_manhattan_project_oak_ridge.mp4", ciContext: ciCtx)
let brollRiver = BRollClip(filename: "vid05_industrial_river_pollution_epa.mp4", ciContext: ciCtx)
let brollChem  = BRollClip(filename: "vid01_1950s_chemical_industry_dupont.mp4", ciContext: ciCtx)

// Set up AVAssetWriter (1920x1080 H.264 High Profile)
let tempVideoURL = URL(fileURLWithPath: "\(projDir)/_temp_video_only.mp4")
try? FileManager.default.removeItem(at: tempVideoURL)
try? FileManager.default.removeItem(atPath: outPath)

let writer = try AVAssetWriter(outputURL: tempVideoURL, fileType: .mp4)
let videoSettings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: W,
    AVVideoHeightKey: H,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 14_000_000,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ]
]
let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
writerInput.expectsMediaDataInRealTime = false

let adaptorAttrs: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
    kCVPixelBufferWidthKey as String: W,
    kCVPixelBufferHeightKey as String: H,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
]
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: writerInput, sourcePixelBufferAttributes: adaptorAttrs)
writer.add(writerInput)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

let rgbSpace = CGColorSpaceCreateDeviceRGB()
let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue

print("Rendering \(TOTAL_FRAMES) Full HD 1080p frames in Bienac documentary style...")

for frame in 0..<TOTAL_FRAMES {
    autoreleasepool {
        while !writerInput.isReadyForMoreMediaData {
            Thread.sleep(forTimeInterval: 0.002)
        }
        guard let pool = adaptor.pixelBufferPool else { return }
        var pbOut: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pbOut)
        guard let pb = pbOut else { return }

        CVPixelBufferLockBaseAddress(pb, [])
        if let base = CVPixelBufferGetBaseAddress(pb),
           let ctx = CGContext(
               data: base,
               width: W,
               height: H,
               bitsPerComponent: 8,
               bytesPerRow: CVPixelBufferGetBytesPerRow(pb),
               space: rgbSpace,
               bitmapInfo: bitmapInfo
           ) {
            let t = Double(frame) / Double(FPS)
            drawBaseCanvas(ctx, frameIdx: frame)

            // ================================================================
            // SCENE 1 (00s - 10s): ACT I COLD OPEN — 99% HUMAN BLOOD & PFOS PEAK
            // ================================================================
            if t < 10.0 {
                let lt = CGFloat(t)
                if let bg = brollLab?.nextFrame() ?? imgBlood {
                    drawImageAspectFill(ctx, bg, in: CGRect(x: 0, y: 0, width: W, height: H), zoom: 1.0 + lt * 0.006, alpha: 0.28)
                }
                // Beat 1 (0s): Blood vials archival card glides in on left
                let cardAlpha = smoothStep(0.2, 1.1, lt)
                drawArchivalCard(
                    ctx,
                    image: imgBlood,
                    center: CGPoint(x: 520, y: 530 + lt * 2.2),
                    size: CGSize(width: 680, height: 470),
                    angleDeg: -2.0 + lt * 0.08,
                    zoom: 1.02 + lt * 0.008,
                    alpha: cardAlpha,
                    stamp: "3M ENVIRONMENTAL LAB // RED CROSS SERUM SCREENING (1997)"
                )

                // Beat 2 (3.0s): Mass-Spectrometer Chromatogram draws dynamically on right
                if lt > 2.6 {
                    let cp = smoothStep(2.6, 5.2, lt)
                    let gx: CGFloat = 960
                    let gy: CGFloat = 460
                    let gw: CGFloat = 820
                    ctx.saveGState()
                    ctx.setStrokeColor(cgColor(242, 239, 233, 0.25))
                    ctx.setLineWidth(1.5)
                    ctx.move(to: CGPoint(x: gx, y: gy))
                    ctx.addLine(to: CGPoint(x: gx + gw, y: gy))
                    ctx.strokePath()

                    // Chromatogram curve with sharp red spike at x = 0.68
                    ctx.setStrokeColor(cgColor(217, 83, 79, 0.95))
                    ctx.setLineWidth(3.2)
                    ctx.beginPath()
                    let maxSteps = Int(160.0 * cp)
                    for s in 0...maxSteps {
                        let u = CGFloat(s) / 160.0
                        let px = gx + u * gw
                        let dist = (u - 0.66) * 24.0
                        let spike = exp(-dist * dist) * 255.0
                        let noise = sin(u * 48.0) * 4.0 + cos(u * 19.0) * 3.0
                        let py = gy + 10.0 + max(0, noise) + spike
                        if s == 0 { ctx.move(to: CGPoint(x: px, y: py)) }
                        else { ctx.addLine(to: CGPoint(x: px, y: py)) }
                    }
                    ctx.strokePath()
                    ctx.restoreGState()

                    if lt > 4.4 {
                        let lp = smoothStep(4.4, 5.5, lt)
                        let peakPt = CGPoint(x: gx + 0.66 * gw, y: gy + 265)
                        drawLeaderArc(ctx, from: peakPt, control: CGPoint(x: peakPt.x + 60, y: peakPt.y + 85), to: CGPoint(x: peakPt.x + 130, y: peakPt.y + 95), progress: lp, color: cgColor(229, 201, 123, 0.9))
                        drawText(ctx, "m/z = 499 · PFOS (C8 Sulfonate)", x: peakPt.x - 90, y: peakPt.y + 112, size: 22, weight: .semibold, color: colGold, alpha: lp)
                        drawText(ctx, "Detected in 98% – 99% of modern human blood banks", x: peakPt.x - 90, y: peakPt.y + 86, size: 18, weight: .regular, color: colWarmGray, alpha: lp)
                    }
                }

                // Beat 3 (6.2s): Bienac 3-Tier Bottom-Right Title Hierarchy
                drawBienacLabel(
                    ctx,
                    tier1: "The Missing Control Group",
                    tier2: "St. Paul, Minnesota · Kris Hansen Mass Spectrometry Audit",
                    tier3: "Every modern U.S. Red Cross blood bank sample tested positive",
                    x: 980,
                    y: 250,
                    progress: (lt - 1.2) / 2.2
                )
                drawForegroundPolish(ctx, chapterText: "ACT I · 00:00 / 60:00 · THE MISSING CONTROL GROUP", globalSec: t)
            }

            // ================================================================
            // SCENE 2 (10s - 20s): 1950 KOREAN WAR ARCHIVE BASELINE COMPARISON
            // ================================================================
            else if t < 20.0 {
                let lt = CGFloat(t - 10.0)
                if let bg = imgKorea {
                    drawImageAspectFill(ctx, bg, in: CGRect(x: 0, y: 0, width: W, height: H), zoom: 1.08 - lt * 0.004, alpha: 0.14)
                }

                // Left Card: 1950 Korean War Plasma Photo
                drawArchivalCard(
                    ctx,
                    image: imgKorea ?? imgBlood,
                    center: CGPoint(x: 540, y: 575 - lt * 1.8),
                    size: CGSize(width: 720, height: 490),
                    angleDeg: 1.6 - lt * 0.06,
                    zoom: 1.01 + lt * 0.007,
                    alpha: smoothStep(0.0, 1.0, lt),
                    stamp: "U.S. ARMY SIGNAL CORPS SC-348679 // NAKTONG RIVER, KOREA · 19 SEP 1950"
                )

                // Beat 2 (3.2s): Quantitative Pre-1950 vs Modern Serum Comparison Bars
                if lt > 2.4 {
                    let bp = smoothStep(2.4, 4.6, lt)
                    let bx: CGFloat = 1000
                    let by: CGFloat = 650

                    drawText(ctx, "1948–1951 Korean War Recruit Archive", x: bx, y: by + 44, size: 24, weight: .medium, color: colIvory, alpha: bp)
                    ctx.setFillColor(cgColor(74, 222, 128, 0.9 * bp))
                    ctx.fill(CGRect(x: bx, y: by + 10, width: 10, height: 22))
                    drawText(ctx, "0.0 ppb PFOS / PFOA  (Clean Human Baseline)", x: bx + 24, y: by + 11, size: 21, weight: .semibold, color: colFluorine, alpha: bp, mono: true)

                    if lt > 5.0 {
                        let bp2 = smoothStep(5.0, 7.2, lt)
                        let by2: CGFloat = 515
                        drawText(ctx, "1997–2000 General U.S. Civilian Blood", x: bx, y: by2 + 44, size: 24, weight: .medium, color: colIvory, alpha: bp2)
                        ctx.setFillColor(cgColor(217, 83, 79, 0.88 * bp2))
                        ctx.fill(CGRect(x: bx, y: by2 + 10, width: 490 * bp2, height: 22))
                        drawText(ctx, "29.4 ppb Mean PFOS  (Global Bioaccumulation)", x: bx, y: by2 - 24, size: 21, weight: .semibold, color: colCrimson, alpha: bp2, mono: true)
                    }
                }

                drawBienacLabel(
                    ctx,
                    tier1: "1950 · The Last Uncontaminated Blood",
                    tier2: "Frozen U.S. Military Serum Vault (Pre-Commercial Fluorochemicals)",
                    tier3: "In 50 years, synthetic C–F chains entered 99% of humanity",
                    x: 1000,
                    y: 255,
                    progress: (lt - 0.8) / 2.2,
                    goldTitle: true
                )
                drawForegroundPolish(ctx, chapterText: "ACT I · 02:15 / 60:00 · KOREAN WAR SERUM ARCHIVE", globalSec: t)
            }

            // ================================================================
            // SCENE 3 (20s - 30s): MANHATTAN PROJECT K-25 & C-F BOND FORTRESS
            // ================================================================
            else if t < 30.0 {
                let lt = CGFloat(t - 20.0)
                if let bg = brollAtom?.nextFrame() ?? brollChem?.nextFrame() ?? imgK25 {
                    drawImageAspectFill(ctx, bg, in: CGRect(x: 0, y: 0, width: W, height: H), zoom: 1.02 + lt * 0.005, alpha: 0.25)
                }

                drawArchivalCard(
                    ctx,
                    image: imgK25 ?? imgOakW,
                    center: CGPoint(x: 530, y: 580 + lt * 1.5),
                    size: CGSize(width: 710, height: 470),
                    angleDeg: -1.5,
                    zoom: 1.0 + lt * 0.008,
                    alpha: smoothStep(0.0, 1.0, lt),
                    stamp: "MANHATTAN PROJECT // OAK RIDGE K-25 GASEOUS DIFFUSION PLANT (1944)"
                )

                // Beat 2 (3.0s): 3D Molecule Cutout + Bond Dissociation Energy Comparison
                if let mol = imgPFOS ?? imgPFOA, lt > 2.2 {
                    let ma = smoothStep(2.2, 3.8, lt)
                    let mRect = CGRect(x: 1020, y: 625, width: 520, height: 240)
                    ctx.saveGState()
                    ctx.setAlpha(ma)
                    let scale = min(mRect.width / CGFloat(mol.width), mRect.height / CGFloat(mol.height)) * (0.94 + lt * 0.006)
                    let dw = CGFloat(mol.width) * scale
                    let dh = CGFloat(mol.height) * scale
                    ctx.draw(mol, in: CGRect(x: mRect.midX - dw * 0.5, y: mRect.midY - dh * 0.5, width: dw, height: dh))
                    ctx.restoreGState()
                }

                if lt > 4.2 {
                    let ep = smoothStep(4.2, 6.8, lt)
                    let bx: CGFloat = 1020
                    drawText(ctx, "Single Covalent Bond Dissociation Energy", x: bx, y: 560, size: 22, weight: .semibold, color: colGold, alpha: ep)

                    let bonds: [(String, CGFloat, NSColor, CGColor)] = [
                        ("C – C   347 kJ/mol", 0.63, colWarmGray, cgColor(150, 145, 136, 0.75 * ep)),
                        ("C – H   413 kJ/mol", 0.76, colIvory, cgColor(210, 205, 195, 0.82 * ep)),
                        ("C – F   544 kJ/mol  (Organic Chemistry's Strongest)", 1.00, colFluorine, cgColor(74, 222, 128, 0.92 * ep))
                    ]
                    for (i, b) in bonds.enumerated() {
                        let ry = 515 - CGFloat(i) * 48
                        ctx.setFillColor(b.3)
                        ctx.fill(CGRect(x: bx, y: ry, width: 520 * b.1 * ep, height: 14))
                        drawText(ctx, b.0, x: bx, y: ry + 18, size: 17, weight: .medium, color: b.2, alpha: ep, mono: true)
                    }
                }

                drawBienacLabel(
                    ctx,
                    tier1: "Oak Ridge K-25 · Code Name 'Joe's Stuff'",
                    tier2: "PTFE Seals vs. Corrosive Uranium Hexafluoride (UF₆) Gas",
                    tier3: "Roy Plunkett's 1938 accidental cylinder became an atomic secret",
                    x: 1020,
                    y: 235,
                    progress: (lt - 0.7) / 2.0
                )
                drawForegroundPolish(ctx, chapterText: "ACT II · 08:15 / 60:00 · BORN IN AN ATOMIC VAULT", globalSec: t)
            }

            // ================================================================
            // SCENE 4 (30s - 40s): DECLASSIFIED DUPONT MEMOS & HIGHLIGHTER SWEEP
            // ================================================================
            else if t < 40.0 {
                let lt = CGFloat(t - 30.0)
                if let bg = imgOhio {
                    drawImageAspectFill(ctx, bg, in: CGRect(x: 0, y: 0, width: W, height: H), zoom: 1.02 + lt * 0.006, alpha: 0.24)
                }

                // Reconstructed Declassified Primary Memo Card (Bienac Document Callout Style)
                let ma = smoothStep(0.0, 1.0, lt)
                ctx.saveGState()
                ctx.translateBy(x: 590, y: 565)
                ctx.rotate(by: -1.8 * .pi / 180.0)
                let docRect = CGRect(x: -430, y: -275, width: 860, height: 550)
                ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 38, color: cgColor(0, 0, 0, 0.78 * ma))
                ctx.setFillColor(cgColor(238, 231, 213, ma))
                ctx.fill(docRect)
                ctx.restoreGState()

                // Typewriter memo text + animated amber/crimson highlighter sweeps
                let mx: CGFloat = 215
                drawText(ctx, "CONFIDENTIAL // E. I. DU PONT DE NEMOURS — WASHINGTON WORKS", x: mx, y: 775, size: 17, weight: .bold, color: nsColor(140, 35, 35), alpha: ma, mono: true)
                drawText(ctx, "SUBJECT: C-8 (AMMONIUM PERFLUOROOCTANOATE) MEDICAL & WATER SURVEILLANCE", x: mx, y: 744, size: 15, weight: .semibold, color: nsColor(45, 40, 35), alpha: ma, mono: true)

                // Highlight 1 (Beat 2 at 2.5s): 1981 Birth Defects
                let h1 = smoothStep(2.2, 4.0, lt)
                if h1 > 0 {
                    ctx.setFillColor(cgColor(217, 83, 79, 0.28 * h1))
                    ctx.fill(CGRect(x: mx - 6, y: 640, width: 760 * h1, height: 56))
                }
                drawText(ctx, "1. MARCH 1981 PREGNANCY AUDIT (TEFLON DIVISION):", x: mx, y: 672, size: 16, weight: .bold, color: nsColor(30, 28, 24), alpha: ma, mono: true)
                drawText(ctx, "   2 of 7 births exhibited severe eye & nostril defects (incl. Bucky Bailey).", x: mx, y: 648, size: 16, weight: .medium, color: nsColor(30, 28, 24), alpha: ma, mono: true)

                // Highlight 2 (Beat 3 at 5.5s): May 1984 Secret Tap Water Sampling
                let h2 = smoothStep(5.2, 7.2, lt)
                if h2 > 0 {
                    ctx.setFillColor(cgColor(229, 175, 60, 0.36 * h2))
                    ctx.fill(CGRect(x: mx - 6, y: 540, width: 760 * h2, height: 58))
                }
                drawText(ctx, "2. MAY 22, 1984 WILMINGTON CORPORATE REVIEW:", x: mx, y: 574, size: 16, weight: .bold, color: nsColor(30, 28, 24), alpha: ma, mono: true)
                drawText(ctx, "   Undercover tap samples in Lubeck WV & Little Hocking OH = 1.5 to 3.55 ppb", x: mx, y: 550, size: 16, weight: .medium, color: nsColor(30, 28, 24), alpha: ma, mono: true)
                drawText(ctx, "   (Exceeds internal 1.0 ppb limit. Abatement 'not economically attractive').", x: mx, y: 522, size: 15, weight: .regular, color: nsColor(85, 30, 30), alpha: ma, mono: true)

                drawText(ctx, "ACTION TAKEN: FEMALE WORKERS REMOVED · PUBLIC & U.S. EPA NOT NOTIFIED", x: mx, y: 450, size: 15, weight: .bold, color: nsColor(150, 30, 30), alpha: smoothStep(6.8, 8.0, lt), mono: true)

                drawBienacLabel(
                    ctx,
                    tier1: "1981–1984 · The Locked Filing Cabinets",
                    tier2: "Parkersburg, West Virginia & Wilmington Headquarters",
                    tier3: "7,100+ tons of C8 sludge discharged into Dry Run & the Ohio River",
                    x: 1120,
                    y: 265,
                    progress: (lt - 1.0) / 2.2,
                    goldTitle: true
                )
                drawForegroundPolish(ctx, chapterText: "ACT IV · 21:40 / 60:00 · THE SECRET FILES OF PARKERSBURG", globalSec: t)
            }

            // ================================================================
            // SCENE 5 (40s - 50s): COMPOSITE OHIO RIVER MAP & DRY RUN CREEK FOAM
            // ================================================================
            else if t < 50.0 {
                let lt = CGFloat(t - 40.0)
                if let bg = brollRiver?.nextFrame() ?? imgOhio {
                    drawImageAspectFill(ctx, bg, in: CGRect(x: 0, y: 0, width: W, height: H), zoom: 1.01 + lt * 0.006, alpha: 0.30)
                }

                // Bienac Composite Vector River Map overlaid directly on darkened terrain
                let mp = smoothStep(0.3, 3.8, lt)
                ctx.saveGState()
                // Ohio River sweeping curve from right-top to left-bottom
                let riverPts: [CGPoint] = [
                    CGPoint(x: 1760, y: 830),
                    CGPoint(x: 1480, y: 740),
                    CGPoint(x: 1210, y: 650), // Parkersburg / Washington Works
                    CGPoint(x: 960,  y: 590), // Little Hocking OH (north bank)
                    CGPoint(x: 740,  y: 470), // Lubeck WV (south bank)
                    CGPoint(x: 420,  y: 390),
                    CGPoint(x: 140,  y: 330)
                ]
                ctx.setStrokeColor(cgColor(242, 239, 233, 0.55 * mp))
                ctx.setLineWidth(12.0)
                ctx.setLineCap(.round)
                ctx.setLineJoin(.round)
                ctx.beginPath()
                for (i, pt) in riverPts.enumerated() {
                    if i == 0 { ctx.move(to: pt) } else { ctx.addLine(to: pt) }
                }
                ctx.strokePath()

                // Animated crimson C8 contamination plume spreading downstream from Washington Works
                let plumeP = smoothStep(1.8, 6.0, lt)
                if plumeP > 0 {
                    ctx.setStrokeColor(cgColor(217, 83, 79, 0.85))
                    ctx.setLineWidth(7.0)
                    ctx.beginPath()
                    ctx.move(to: riverPts[2])
                    let maxIdx = min(riverPts.count - 1, 2 + Int(CGFloat(riverPts.count - 3) * plumeP) + 1)
                    for i in 3...maxIdx {
                        ctx.addLine(to: riverPts[i])
                    }
                    ctx.strokePath()
                }
                ctx.restoreGState()

                // Waypoint nodes & labels (Bienac map callout style)
                let nodes: [(CGPoint, String, String, CGFloat)] = [
                    (CGPoint(x: 1210, y: 650), "Washington Works Plant", "DuPont Teflon / C8 Discharge", 1.0),
                    (CGPoint(x: 960,  y: 590), "Little Hocking, OH", "Tap Water: 3.55 ppb · Blood: 228 ng/mL", 2.8),
                    (CGPoint(x: 740,  y: 470), "Lubeck & Dry Run Creek", "Wilbur Tennant Farm · 153 Dead Cattle", 4.5)
                ]
                for (pt, title, sub, trig) in nodes {
                    let na = smoothStep(trig, trig + 1.1, lt)
                    if na > 0 {
                        ctx.setFillColor(cgColor(229, 201, 123, na))
                        ctx.fillEllipse(in: CGRect(x: pt.x - 8, y: pt.y - 8, width: 16, height: 16))
                        drawText(ctx, title, x: pt.x + 18, y: pt.y + 8, size: 22, weight: .semibold, color: colGold, alpha: na)
                        drawText(ctx, sub, x: pt.x + 18, y: pt.y - 16, size: 17, weight: .regular, color: colIvory, alpha: na)
                    }
                }

                // Inset Archival Creek Foam Photo Card (top-left)
                drawArchivalCard(
                    ctx,
                    image: imgFoam ?? imgCows,
                    center: CGPoint(x: 410, y: 770),
                    size: CGSize(width: 540, height: 340),
                    angleDeg: -2.2,
                    zoom: 1.02 + lt * 0.007,
                    alpha: smoothStep(3.2, 4.5, lt),
                    stamp: "DRY RUN CREEK RUNOFF // CHEMICAL SURFACTANT FOAM & FLUOROSIS"
                )

                drawBienacLabel(
                    ctx,
                    tier1: "Six Poisoned Water Districts",
                    tier2: "Mid-Ohio River Valley · 70,000 Residents Exposed",
                    tier3: "69,030 citizens gave blood in Rob Bilott's C8 Health Project",
                    x: 1120,
                    y: 230,
                    progress: (lt - 1.2) / 2.2
                )
                drawForegroundPolish(ctx, chapterText: "ACT V–VII · 31:00 / 60:00 · DRY RUN CREEK & THE 69,030", globalSec: t)
            }

            // ================================================================
            // SCENE 6 (50s - 60s): PLANETARY RAINWATER & $4B vs $17.5T ASYMMETRY
            // ================================================================
            else {
                let lt = CGFloat(t - 50.0)
                if let bg = imgPolar ?? imgBoxes {
                    drawImageAspectFill(ctx, bg, in: CGRect(x: 0, y: 0, width: W, height: H), zoom: 1.02 + lt * 0.006, alpha: 0.24)
                }

                drawArchivalCard(
                    ctx,
                    image: imgBoxes,
                    center: CGPoint(x: 470, y: 610 + lt * 1.4),
                    size: CGSize(width: 620, height: 420),
                    angleDeg: 1.5,
                    zoom: 1.01 + lt * 0.007,
                    alpha: smoothStep(0.0, 1.0, lt),
                    stamp: "FEDERAL DISCOVERY // 110,000 PAGES & 972-PAGE EPA EXPOSÉ (2001)"
                )

                // Beat 2 (2.5s): ChemSec $4 Billion Profit vs $17.5 Trillion Societal Cost Chart
                if lt > 2.0 {
                    let cp = smoothStep(2.0, 5.2, lt)
                    let cx: CGFloat = 980
                    let baseLine: CGFloat = 430

                    // Tiny $4B profit bar
                    ctx.setFillColor(cgColor(229, 201, 123, 0.95 * cp))
                    ctx.fill(CGRect(x: cx, y: baseLine, width: 130, height: 6))
                    drawText(ctx, "$4 Billion / yr", x: cx, y: baseLine + 24, size: 24, weight: .bold, color: colGold, alpha: cp)
                    drawText(ctx, "Top 12 PFAS Makers' Profit", x: cx, y: baseLine - 28, size: 17, weight: .regular, color: colWarmGray, alpha: cp)

                    // Towering $17.5T societal cost column (4,375x ratio!)
                    let colH = 440.0 * cp
                    ctx.setFillColor(cgColor(217, 83, 79, 0.88 * cp))
                    ctx.fill(CGRect(x: cx + 310, y: baseLine, width: 160, height: colH))
                    drawText(ctx, "$17.5 Trillion / yr", x: cx + 310, y: baseLine + colH + 20, size: 30, weight: .bold, color: colCrimson, alpha: cp)
                    drawText(ctx, "Global Healthcare & Water Cleanup Bill (ChemSec Audit)", x: cx + 310, y: baseLine - 28, size: 17, weight: .regular, color: colWarmGray, alpha: cp)
                }

                // Beat 3 (5.8s): April 2024 EPA 4.0 ppt Standard + Destruction Breakthrough
                drawBienacLabel(
                    ctx,
                    tier1: "4.0 Parts Per Trillion · The Reckoning",
                    tier2: "2024 U.S. EPA Drinking Water Limit · 2022 Rainwater Planetary Boundary",
                    tier3: "Breaking the C–F bond: Low-Temp DMSO + NaOH & Supercritical Water",
                    x: 980,
                    y: 235,
                    progress: (lt - 4.2) / 2.2,
                    goldTitle: true
                )
                drawForegroundPolish(ctx, chapterText: "ACT IX–X · 54:30 / 60:00 · BREAKING 'FOREVER'", globalSec: t)
            }
        }
        CVPixelBufferUnlockBaseAddress(pb, [])

        let pts = CMTime(value: CMTimeValue(frame), timescale: FPS)
        adaptor.append(pb, withPresentationTime: pts)
    }
}

writerInput.markAsFinished()
let sem = DispatchSemaphore(value: 0)
writer.finishWriting {
    sem.signal()
}
sem.wait()
print("Video frames written. Checking for background soundtrack in music/...")

// Optional: Mux an atmospheric YouTube Audio Library MP3 track from /music if available
let fm = FileManager.default
let musicDir = "\(baseDir)/music"
let mp3Files = (try? fm.contentsOfDirectory(atPath: musicDir).filter { $0.lowercased().hasSuffix(".mp3") }.sorted()) ?? []

if let firstMP3 = mp3Files.first {
    print("Muxing atmospheric soundtrack from music/\(firstMP3)...")
    let comp = AVMutableComposition()
    let vAsset = AVURLAsset(url: tempVideoURL)
    let aAsset = AVURLAsset(url: URL(fileURLWithPath: "\(musicDir)/\(firstMP3)"))
    let dur = CMTime(seconds: DURATION_SEC, preferredTimescale: 600)

    if let vTrack = vAsset.tracks(withMediaType: .video).first,
       let cvTrack = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) {
        try? cvTrack.insertTimeRange(CMTimeRange(start: .zero, duration: min(dur, vAsset.duration)), of: vTrack, at: .zero)
    }

    var audioMix: AVMutableAudioMix? = nil
    if let aTrack = aAsset.tracks(withMediaType: .audio).first,
       let caTrack = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) {
        let aStart = CMTime(seconds: 2.0, preferredTimescale: 600)
        let avail = CMTimeSubtract(aAsset.duration, aStart)
        let insertDur = min(dur, avail)
        try? caTrack.insertTimeRange(CMTimeRange(start: aStart, duration: insertDur), of: aTrack, at: .zero)

        let params = AVMutableAudioMixInputParameters(track: caTrack)
        params.setVolumeRamp(fromStartVolume: 0.0, toEndVolume: 0.32, timeRange: CMTimeRange(start: .zero, duration: CMTime(seconds: 2.5, preferredTimescale: 600)))
        params.setVolumeRamp(fromStartVolume: 0.32, toEndVolume: 0.0, timeRange: CMTimeRange(start: CMTime(seconds: DURATION_SEC - 3.5, preferredTimescale: 600), duration: CMTime(seconds: 3.5, preferredTimescale: 600)))
        let mix = AVMutableAudioMix()
        mix.inputParameters = [params]
        audioMix = mix
    }

    if let exporter = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetHighestQuality) {
        exporter.outputURL = URL(fileURLWithPath: outPath)
        exporter.outputFileType = .mp4
        exporter.audioMix = audioMix
        let expSem = DispatchSemaphore(value: 0)
        exporter.exportAsynchronously { expSem.signal() }
        expSem.wait()
        try? fm.removeItem(at: tempVideoURL)
        print("SUCCESS! Exported Bienac-style 1080p preview with soundtrack to: \(outPath)")
    }
} else {
    try? fm.moveItem(at: tempVideoURL, to: URL(fileURLWithPath: outPath))
    print("SUCCESS! Exported Bienac-style 1080p preview to: \(outPath)")
}
