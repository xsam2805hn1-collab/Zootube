import Foundation
import AVFoundation

let SR = 48000
let videoPath = "/Users/hoangminhduc/Downloads/Youtube/Can You Keep Zooming In Infinitely (Fixed).mp4"
let musicDir  = "/Users/hoangminhduc/Downloads/Youtube/music"
let tempM4A   = "/Users/hoangminhduc/.gemini/antigravity/brain/f0d3bb74-1ea1-434a-9457-caae9d2ac688/scratch/mixed_master.m4a"
let finalMP4  = "/Users/hoangminhduc/Downloads/Youtube/Can You Keep Zooming In Infinitely (YouTube Ready).mp4"

// Decode entire audio asset to interleaved 48 kHz stereo Float32 [L0, R0, L1, R1, ...]
func decodeStereo48k(_ path: String) -> [Float] {
    let url = URL(fileURLWithPath: path)
    let asset = AVURLAsset(url: url)
    guard let track = asset.tracks(withMediaType: .audio).first else {
        fatalError("No audio track in \(path)")
    }
    let reader = try! AVAssetReader(asset: asset)
    let out = AVAssetReaderTrackOutput(track: track, outputSettings: [
        AVFormatIDKey: kAudioFormatLinearPCM,
        AVSampleRateKey: SR,
        AVNumberOfChannelsKey: 2,
        AVLinearPCMBitDepthKey: 32,
        AVLinearPCMIsFloatKey: true,
        AVLinearPCMIsNonInterleaved: false
    ])
    reader.add(out)
    reader.startReading()

    var samples = [Float]()
    samples.reserveCapacity(Int(CMTimeGetSeconds(asset.duration) * Double(SR) * 2.05))
    while let sb = out.copyNextSampleBuffer(), let bb = CMSampleBufferGetDataBuffer(sb) {
        let len = CMBlockBufferGetDataLength(bb)
        let floatCount = len / 4
        var chunk = [Float](repeating: 0, count: floatCount)
        CMBlockBufferCopyDataBytes(bb, atOffset: 0, dataLength: len, destination: &chunk)
        samples.append(contentsOf: chunk)
    }
    return samples
}

// Compute active RMS (ignoring near-silent frames < -55 dBFS) and normalize track to targetDb
func normalizeMusic(_ raw: inout [Float], targetDb: Double = -20.0) {
    var sumSq = 0.0
    var activeCount = 0
    let step = 2400 // 25ms stereo
    var i = 0
    while i + step <= raw.count {
        var wSq = 0.0
        for j in 0..<step {
            let d = Double(raw[i + j])
            wSq += d * d
        }
        let wRms = sqrt(wSq / Double(step))
        if wRms > 0.0018 {
            sumSq += wSq
            activeCount += step
        }
        i += step
    }
    let rms = sqrt(sumSq / Double(max(1, activeCount)))
    let currentDb = 20.0 * log10(max(1e-7, rms))
    let gain = Float(pow(10.0, (targetDb - currentDb) / 20.0))
    for k in 0..<raw.count {
        raw[k] *= gain
    }
    print(String(format: "Normalized track from %.1f dBFS -> %.1f dBFS (gain=%.2fx)", currentDb, targetDb, gain))
}

print("Decoding voiceover...")
var voice = decodeStereo48k(videoPath)
let origAsset = AVURLAsset(url: URL(fileURLWithPath: videoPath))
let totalSec = CMTimeGetSeconds(origAsset.duration)
let totalFrames = Int(ceil(totalSec * Double(SR)))
if voice.count < totalFrames * 2 {
    voice.append(contentsOf: [Float](repeating: 0, count: totalFrames * 2 - voice.count))
} else if voice.count > totalFrames * 2 {
    voice.removeSubrange((totalFrames * 2)..<voice.count)
}

// Boost voiceover by +7.0 dB (from -29.5 dBFS RMS to crisp YouTube ~ -22.5 dBFS RMS / -18 LUFS)
let voiceBoost: Float = 2.24
for i in 0..<voice.count {
    voice[i] *= voiceBoost
}

print("Decoding & loudness-normalizing 5 YouTube Studio tracks...")
var act1 = decodeStereo48k("\(musicDir)/Spenta_Mainyu_-_Jesse_Gallagher.mp3")
normalizeMusic(&act1, targetDb: -20.0)

var act2 = decodeStereo48k("\(musicDir)/Ether_Oar_-_The_Whole_Other.mp3")
normalizeMusic(&act2, targetDb: -20.0)

var act3 = decodeStereo48k("\(musicDir)/Tratak_-_Jesse_Gallagher.mp3")
normalizeMusic(&act3, targetDb: -20.0)

var act4 = decodeStereo48k("\(musicDir)/Night_Snow_-_Asher_Fulero.mp3")
normalizeMusic(&act4, targetDb: -20.0)

var act5 = decodeStereo48k("\(musicDir)/Maestro_Tlakaelel_-_Jesse_Gallagher.mp3")
normalizeMusic(&act5, targetDb: -20.0)

// Build full-length 5-Act Music Bed with seamless crossfades & 3 Dramatic Silence Drops
var musicBed = [Float](repeating: 0, count: totalFrames * 2)

func addSegment(track: [Float], trackOffsetSec: Double = 0.0,
                destStartSec: Double, destEndSec: Double,
                fadeInSec: Double, fadeOutSec: Double, baseGain: Float = 1.0) {
    let trackStartFrame = Int(trackOffsetSec * Double(SR))
    let trackFrames = (track.count / 2) - trackStartFrame
    if trackFrames <= SR * 4 { return }

    let startF = max(0, Int(destStartSec * Double(SR)))
    let endF   = min(totalFrames, Int(destEndSec * Double(SR)))
    let segLen = endF - startF
    if segLen <= 0 { return }

    let fadeInF  = max(1, Int(fadeInSec * Double(SR)))
    let fadeOutF = max(1, Int(fadeOutSec * Double(SR)))
    // Loop seamlessly with 4-second crossfade if segment is longer than source track (e.g. Act 2 Ether Oar)
    let xfadeF = 4 * SR
    let cycleF = max(SR * 5, trackFrames - xfadeF)

    for i in 0..<segLen {
        let destF = startF + i
        // Determine source position with smooth internal loop crossfade if needed
        var sL: Float = 0
        var sR: Float = 0
        if i < trackFrames {
            let srcIdx = (trackStartFrame + i) * 2
            sL = track[srcIdx]
            sR = track[srcIdx + 1]
            // If we will loop and we are in the last xfadeF frames of pass 1, crossfade into pass 2
            if segLen > trackFrames && i >= cycleF {
                let alpha = Float(i - cycleF) / Float(xfadeF)
                let idx2 = (trackStartFrame + (i - cycleF)) * 2
                sL = sL * cos(alpha * .pi * 0.5) + track[idx2] * sin(alpha * .pi * 0.5)
                sR = sR * cos(alpha * .pi * 0.5) + track[idx2 + 1] * sin(alpha * .pi * 0.5)
            }
        } else {
            let wrapped = ((i - cycleF) % cycleF) + xfadeF
            let srcIdx = (trackStartFrame + min(trackFrames - 1, wrapped)) * 2
            sL = track[srcIdx]
            sR = track[srcIdx + 1]
        }

        var env: Float = 1.0
        if i < fadeInF {
            env *= Float(i) / Float(fadeInF)
        }
        if (segLen - 1 - i) < fadeOutF {
            env *= Float(segLen - 1 - i) / Float(fadeOutF)
        }
        let g = env * baseGain
        musicBed[destF * 2]     += sL * g
        musicBed[destF * 2 + 1] += sR * g
    }
}

// 5-ACT DOCUMENTARY ARRANGEMENT + 3 SILENCE DROPS:
// Act 1: 00:00.0 -> 02:47.2 (Spenta Mainyu) -> Silence Drop #1 across 02:49.1 "Why Does Reality Blur at 200 nm?"
addSegment(track: act1, trackOffsetSec: 0.0, destStartSec: 0.0, destEndSec: 167.2, fadeInSec: 1.5, fadeOutSec: 2.4, baseGain: 1.0)

// Act 2: 02:50.8 -> 07:51.5 (Ether Oar) -> Smooth crossfade into Act 3 at Louis de Broglie (07:50)
addSegment(track: act2, trackOffsetSec: 0.0, destStartSec: 170.8, destEndSec: 472.5, fadeInSec: 2.5, fadeOutSec: 3.5, baseGain: 0.95)

// Act 3: 07:49.0 -> 11:39.5 (Tratak) -> Silence Drop #2 across 11:41.5 "First Glimpse of Atoms (1951)"
addSegment(track: act3, trackOffsetSec: 2.0, destStartSec: 469.0, destEndSec: 699.5, fadeInSec: 3.5, fadeOutSec: 2.2, baseGain: 1.0)

// Act 4: 11:42.8 -> 15:01.0 (Night Snow) -> Crystalline atomic wonder, crossfading into Act 5 at CERN LHC (15:00)
addSegment(track: act4, trackOffsetSec: 0.0, destStartSec: 702.8, destEndSec: 901.5, fadeInSec: 2.2, fadeOutSec: 3.5, baseGain: 1.0)

// Act 5a: 14:58.0 -> 16:50.5 (Maestro Tlakaelel, starting at 60s where deep cinematic tension builds)
// -> Silence Drop #3 right before 16:52.4 "Too Much Energy -> Microscopic Black Hole"!
addSegment(track: act5, trackOffsetSec: 60.0, destStartSec: 898.0, destEndSec: 1010.5, fadeInSec: 3.5, fadeOutSec: 1.8, baseGain: 1.05)

// Act 5b: 16:53.6 -> 18:23.8 (Maestro Tlakaelel climax section from 240s -> Planck Horizon & Finale!)
addSegment(track: act5, trackOffsetSec: 240.0, destStartSec: 1013.6, destEndSec: totalSec, fadeInSec: 2.0, fadeOutSec: 2.8, baseGain: 1.15)

// ============================================================================
// LOOKAHEAD SIDECHAIN VOICEOVER AUTO-DUCKING (20ms blocks, 40ms lookahead)
// ============================================================================
print("Applying broadcast lookahead auto-ducking & soft-knee limiter...")
let blockF = SR / 50 // 960 frames = 20ms
let numBlocks = (totalFrames + blockF - 1) / blockF
var speechActive = [Bool](repeating: false, count: numBlocks)

for b in 0..<numBlocks {
    let f0 = b * blockF
    let f1 = min(totalFrames, f0 + blockF)
    var sq = 0.0
    for f in f0..<f1 {
        let l = Double(voice[f * 2])
        let r = Double(voice[f * 2 + 1])
        sq += 0.5 * (l * l + r * r)
    }
    let rms = sqrt(sq / Double(max(1, f1 - f0)))
    speechActive[b] = (rms > 0.012) // ~ -38 dBFS post-boost voice detection threshold
}

// 40ms (2 blocks) lookahead + 220ms (11 blocks) hold so music doesn't pump between syllables!
var duckState = [Bool](repeating: false, count: numBlocks)
var holdCounter = 0
for b in 0..<numBlocks {
    let look = min(numBlocks - 1, b + 2)
    if speechActive[b] || speechActive[look] {
        holdCounter = 12 // 240ms hold
    }
    if holdCounter > 0 {
        duckState[b] = true
        holdCounter -= 1
    }
}

// Ducked music gain = 0.14 (~ -17 dB under normalized -20 dBFS = -37 dBFS bed while speaking)
// Unducked pause/intro/transition gain = 0.34 (~ -29.4 dBFS warm swell during pauses!)
let duckedGain: Float   = 0.145
let unduckedGain: Float = 0.340
var currentGain: Float  = unduckedGain
// Per-sample one-pole smoothing: ~45ms attack, ~550ms release
let attackCoeff: Float  = Float(exp(-1.0 / (0.045 * Double(SR))))
let releaseCoeff: Float = Float(exp(-1.0 / (0.550 * Double(SR))))

var master = [Float](repeating: 0, count: totalFrames * 2)
for f in 0..<totalFrames {
    let b = min(numBlocks - 1, f / blockF)
    let target = duckState[b] ? duckedGain : unduckedGain
    if target < currentGain {
        currentGain = attackCoeff * currentGain + (1.0 - attackCoeff) * target
    } else {
        currentGain = releaseCoeff * currentGain + (1.0 - releaseCoeff) * target
    }

    var outL = voice[f * 2]     + musicBed[f * 2]     * currentGain
    var outR = voice[f * 2 + 1] + musicBed[f * 2 + 1] * currentGain

    // Transparent soft-knee safety limiter ceiling at 0.92 (-0.7 dBFS)
    func softLimit(_ x: Float) -> Float {
        let ax = abs(x)
        if ax <= 0.80 { return x }
        let excess = ax - 0.80
        let compressed = 0.80 + 0.14 * tanh(excess / 0.14)
        return x >= 0 ? compressed : -compressed
    }
    master[f * 2]     = softLimit(outL)
    master[f * 2 + 1] = softLimit(outR)
}

// ============================================================================
// WRITE 192 kbps STEREO 48kHz AAC M4A
// ============================================================================
print("Encoding mixed 48 kHz AAC audio...")
try? FileManager.default.removeItem(atPath: tempM4A)
let m4aURL = URL(fileURLWithPath: tempM4A)
let aWriter = try! AVAssetWriter(outputURL: m4aURL, fileType: .m4a)
var acl = AudioChannelLayout()
acl.mChannelLayoutTag = kAudioChannelLayoutTag_Stereo
let aclData = Data(bytes: &acl, count: MemoryLayout<AudioChannelLayout>.size)

let aInput = AVAssetWriterInput(mediaType: .audio, outputSettings: [
    AVFormatIDKey: kAudioFormatMPEG4AAC,
    AVSampleRateKey: SR,
    AVNumberOfChannelsKey: 2,
    AVEncoderBitRateKey: 192_000,
    AVChannelLayoutKey: aclData
])
aInput.expectsMediaDataInRealTime = false
aWriter.add(aInput)
aWriter.startWriting()
aWriter.startSession(atSourceTime: .zero)

var asbd = AudioStreamBasicDescription(
    mSampleRate: Float64(SR),
    mFormatID: kAudioFormatLinearPCM,
    mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
    mBytesPerPacket: 8,
    mFramesPerPacket: 1,
    mBytesPerFrame: 8,
    mChannelsPerFrame: 2,
    mBitsPerChannel: 32,
    mReserved: 0
)
var fmtDesc: CMAudioFormatDescription?
CMAudioFormatDescriptionCreate(allocator: kCFAllocatorDefault, asbd: &asbd, layoutSize: 0, layout: nil,
                               magicCookieSize: 0, magicCookie: nil, extensions: nil, formatDescriptionOut: &fmtDesc)

let chunkFrames = 8192
var frameCursor = 0
while frameCursor < totalFrames {
    while !aInput.isReadyForMoreMediaData {
        Thread.sleep(forTimeInterval: 0.002)
    }
    let countF = min(chunkFrames, totalFrames - frameCursor)
    let byteLen = countF * 8
    var blockBuf: CMBlockBuffer?
    CMBlockBufferCreateWithMemoryBlock(allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: byteLen,
                                       blockAllocator: kCFAllocatorDefault, customBlockSource: nil,
                                       offsetToData: 0, dataLength: byteLen, flags: 0, blockBufferOut: &blockBuf)
    master.withUnsafeBytes { rawPtr in
        let src = rawPtr.baseAddress!.advanced(by: frameCursor * 8)
        CMBlockBufferReplaceDataBytes(with: src, blockBuffer: blockBuf!, offsetIntoDestination: 0, dataLength: byteLen)
    }
    var sampleBuf: CMSampleBuffer?
    let pts = CMTime(value: Int64(frameCursor), timescale: Int32(SR))
    CMAudioSampleBufferCreateReadyWithPacketDescriptions(
        allocator: kCFAllocatorDefault, dataBuffer: blockBuf!, formatDescription: fmtDesc!,
        sampleCount: countF, presentationTimeStamp: pts, packetDescriptions: nil, sampleBufferOut: &sampleBuf
    )
    aInput.append(sampleBuf!)
    frameCursor += countF
}

aInput.markAsFinished()
let wSem = DispatchSemaphore(value: 0)
aWriter.finishWriting { wSem.signal() }
wSem.wait()

// ============================================================================
// LOSSLESS VIDEO PASSTHROUGH MUX INTO FINAL YOUTUBE-READY MP4
// ============================================================================
print("Muxing untouched video stream with new master soundtrack (Passthrough)...")
let m4aAsset = AVURLAsset(url: m4aURL)
let comp = AVMutableComposition()
let compV = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
let compA = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!

let vTrack = origAsset.tracks(withMediaType: .video).first!
let aTrack = m4aAsset.tracks(withMediaType: .audio).first!

try! compV.insertTimeRange(vTrack.timeRange, of: vTrack, at: .zero)
try! compA.insertTimeRange(CMTimeRange(start: .zero, duration: origAsset.duration), of: aTrack, at: .zero)

try? FileManager.default.removeItem(atPath: finalMP4)
let exporter = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetPassthrough)!
exporter.outputURL = URL(fileURLWithPath: finalMP4)
exporter.outputFileType = .mp4
exporter.shouldOptimizeForNetworkUse = true

let eSem = DispatchSemaphore(value: 0)
exporter.exportAsynchronously { eSem.signal() }
eSem.wait()

if exporter.status == .completed {
    print("SUCCESS! Exported YouTube-ready master video to: \(finalMP4)")
} else {
    print("MUX FAILED: \(String(describing: exporter.error))")
    exit(1)
}
