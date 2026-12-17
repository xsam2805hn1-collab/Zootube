import AVFoundation
import Vision
import AppKit

let url = URL(fileURLWithPath: "/Users/hoangminhduc/Downloads/Can You Keep Zooming In Infinitely.mp4")
let asset = AVURLAsset(url: url)
guard let track = asset.tracks(withMediaType: .video).first else { exit(1) }

let reader = try! AVAssetReader(asset: asset)
let settings: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
    kCVPixelBufferWidthKey as String: 160,
    kCVPixelBufferHeightKey as String: 90
]
let out = AVAssetReaderTrackOutput(track: track, outputSettings: settings)
reader.add(out)
reader.startReading()

var prevBuf = [UInt8](repeating: 0, count: 160 * 90 * 4)
var hasPrev = false
var cuts: [Double] = [0.0]
var lastCutTime = -1.0

while let sample = out.copyNextSampleBuffer() {
    let pts = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sample))
    guard let pb = CMSampleBufferGetImageBuffer(sample) else { continue }
    CVPixelBufferLockBaseAddress(pb, .readOnly)
    let base = CVPixelBufferGetBaseAddress(pb)!.assumingMemoryBound(to: UInt8.self)
    let bpr = CVPixelBufferGetBytesPerRow(pb)
    var diffSum = 0
    var idx = 0
    for y in 0..<90 {
        let row = base + y * bpr
        let wy = (y < 14) ? 6 : 1
        for x in 0..<160 {
            let p = row + x * 4
            let b = p[0], g = p[1], r = p[2]
            if hasPrev {
                let w = (wy == 6 && x < 95) ? 6 : 1
                diffSum &+= (abs(Int(b) - Int(prevBuf[idx])) + abs(Int(g) - Int(prevBuf[idx+1])) + abs(Int(r) - Int(prevBuf[idx+2]))) * w
            }
            prevBuf[idx] = b; prevBuf[idx+1] = g; prevBuf[idx+2] = r
            idx &+= 4
        }
    }
    CVPixelBufferUnlockBaseAddress(pb, .readOnly)
    if hasPrev {
        let avgDiff = Double(diffSum) / Double(160 * 90 * 3)
        if avgDiff > 11.0 && (pts - lastCutTime) > 1.5 {
            cuts.append(pts)
            lastCutTime = pts
        }
    }
    hasPrev = true
}
let totalDur = CMTimeGetSeconds(asset.duration)
cuts.append(totalDur)
print("Detected \(cuts.count - 1) scenes (total \(String(format: "%.2f", totalDur))s):")

let gen = AVAssetImageGenerator(asset: asset)
gen.appliesPreferredTrackTransform = true
gen.requestedTimeToleranceBefore = .zero
gen.requestedTimeToleranceAfter = .zero

func centerHash(_ cgImg: CGImage) -> UInt64 {
    let w = cgImg.width, h = cgImg.height
    let crop = CGRect(x: Int(Double(w)*0.28), y: Int(Double(h)*0.15), width: Int(Double(w)*0.44), height: Int(Double(h)*0.70))
    guard let sub = cgImg.cropping(to: crop) else { return 0 }
    let ctx = CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: 8, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    ctx.draw(sub, in: CGRect(x: 0, y: 0, width: 8, height: 8))
    let ptr = ctx.data!.assumingMemoryBound(to: UInt8.self)
    var sum = 0
    for i in 0..<64 { sum += Int(ptr[i]) }
    let avg = sum / 64
    var bits: UInt64 = 0
    for i in 0..<64 { if Int(ptr[i]) >= avg { bits |= (1 << i) } }
    return bits
}

for i in 0..<(cuts.count - 1) {
    let s = cuts[i], e = cuts[i+1]
    let mid = min(s + 1.0, (s + e) / 2.0)
    if let cg = try? gen.copyCGImage(at: CMTime(seconds: mid, preferredTimescale: 600), actualTime: nil) {
        let req = VNRecognizeTextRequest()
        req.recognitionLevel = .accurate
        req.regionOfInterest = CGRect(x: 0.0, y: 0.88, width: 0.65, height: 0.12)
        let handler = VNImageRequestHandler(cgImage: cg, options: [:])
        try? handler.perform([req])
        let txt = (req.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
        let h = centerHash(cg)
        print(String(format: "#%02d [%7.2fs - %7.2fs | dur=%5.1fs] hash=%016llx | %@", i+1, s, e, e-s, h, txt))
    }
}
