import AVFoundation
import Foundation

// ============================================================================
// 60-Minute Broadcast Master Audio Engine (Project 02: Forever Chemicals)
// 1. Reads exact timings & 30 Gemini TTS WAV segments from narration/timings.json
// 2. Normalizes each spoken segment cleanly to -18.5 dBFS active speech RMS
// 3. Arranges a 10-Act Dynamic YouTube Studio Soundtrack across all 10 Acts
//    with dramatic 1.5s silence drops at major revelations & seamless crossfades
// 4. Applies 40ms-lookahead / 240ms-hold / 550ms-release broadcast auto-ducking
//    + transparent soft-knee limiter (-0.7 dBFS ceiling)
// 5. Encodes 48 kHz Stereo 192 kbps AAC master-audio-60min.m4a
// ============================================================================

let SR = 48000
let baseDir = "/Users/hoangminhduc/Downloads/Youtube"
let projDir = "\(baseDir)/projects/02-forever-chemicals"
let timingsPath = "\(projDir)/narration/timings.json"
let musicDir = "\(baseDir)/music"
let buildDir = "\(projDir)/build"
let outM4A = "\(buildDir)/master-audio-60min.m4a"

try? FileManager.default.createDirectory(atPath: buildDir, withIntermediateDirectories: true)

struct ChunkTiming: Decodable {
    let index: Int
    let id: String
    let act: Int
    let part: Int
    let wav_path: String
    let speech_start_sec: Double
    let speech_duration_sec: Double
    let speech_end_sec: Double
    let visual_start_sec: Double
    let visual_end_sec: Double
}

struct TimingsPayload: Decodable {
    let total_duration_sec: Double
    let chunks: [ChunkTiming]
}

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
    samples.reserveCapacity(Int(max(10.0, CMTimeGetSeconds(asset.duration)) * Double(SR) * 2.05))
    while let sb = out.copyNextSampleBuffer(), let bb = CMSampleBufferGetDataBuffer(sb) {
        let len = CMBlockBufferGetDataLength(bb)
        let floatCount = len / 4
        var chunk = [Float](repeating: 0, count: floatCount)
        CMBlockBufferCopyDataBytes(bb, atOffset: 0, dataLength: len, destination: &chunk)
        samples.append(contentsOf: chunk)
    }
    return samples
}

func normalizeAudio(_ raw: inout [Float], targetDb: Double) {
    var sumSq = 0.0
    var activeCount = 0
    let step = 2400
    var i = 0
    while i + step <= raw.count {
        var wSq = 0.0
        for j in 0..<step {
            let d = Double(raw[i + j])
            wSq += d * d
        }
        if sqrt(wSq / Double(step)) > 0.002 {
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
}

let jsonData = try Data(contentsOf: URL(fileURLWithPath: timingsPath))
let payload = try JSONDecoder().decode(TimingsPayload.self, from: jsonData)
let totalSec = payload.total_duration_sec
let totalFrames = Int(ceil(totalSec * Double(SR)))

print(String(format: "Building 60-min master audio: %.2f min (%d stereo frames at 48 kHz)...", totalSec / 60.0, totalFrames))

var voice = [Float](repeating: 0, count: totalFrames * 2)

for ch in payload.chunks {
    var seg = decodeStereo48k(ch.wav_path)
    normalizeAudio(&seg, targetDb: -18.5)
    let startF = max(0, Int(ch.speech_start_sec * Double(SR)))
    let segFrames = seg.count / 2
    let copyFrames = min(segFrames, totalFrames - startF)
    // Gentle 15ms fade-in/out on each TTS WAV to guarantee zero click artifacts
    let edgeF = min(720, copyFrames / 4)
    for f in 0..<copyFrames {
        var env: Float = 1.0
        if f < edgeF { env = Float(f) / Float(edgeF) }
        else if (copyFrames - 1 - f) < edgeF { env = Float(copyFrames - 1 - f) / Float(edgeF) }
        voice[(startF + f) * 2]     = seg[f * 2] * env
        voice[(startF + f) * 2 + 1] = seg[f * 2 + 1] * env
    }
}
print("Placed & loudness-matched all \(payload.chunks.count) voiceover segments (-18.5 dBFS active RMS).")

print("Decoding & normalizing 5 YouTube Audio Library atmospheric tracks...")
var trSpenta  = decodeStereo48k("\(musicDir)/Spenta_Mainyu_-_Jesse_Gallagher.mp3")
var trEther   = decodeStereo48k("\(musicDir)/Ether_Oar_-_The_Whole_Other.mp3")
var trTratak  = decodeStereo48k("\(musicDir)/Tratak_-_Jesse_Gallagher.mp3")
var trNight   = decodeStereo48k("\(musicDir)/Night_Snow_-_Asher_Fulero.mp3")
var trMaestro = decodeStereo48k("\(musicDir)/Maestro_Tlakaelel_-_Jesse_Gallagher.mp3")

normalizeAudio(&trSpenta,  targetDb: -20.0)
normalizeAudio(&trEther,   targetDb: -20.0)
normalizeAudio(&trTratak,  targetDb: -20.0)
normalizeAudio(&trNight,   targetDb: -20.0)
normalizeAudio(&trMaestro, targetDb: -20.0)

var musicBed = [Float](repeating: 0, count: totalFrames * 2)

func addMusicSegment(
    track: [Float],
    trackOffsetSec: Double,
    destStartSec: Double,
    destEndSec: Double,
    fadeInSec: Double,
    fadeOutSec: Double,
    baseGain: Float = 1.0
) {
    let trackStartFrame = Int(trackOffsetSec * Double(SR))
    let trackFrames = (track.count / 2) - trackStartFrame
    if trackFrames <= SR * 4 { return }

    let startF = max(0, Int(destStartSec * Double(SR)))
    let endF   = min(totalFrames, Int(destEndSec * Double(SR)))
    let segLen = endF - startF
    if segLen <= 0 { return }

    let fadeInF  = max(1, Int(fadeInSec * Double(SR)))
    let fadeOutF = max(1, Int(fadeOutSec * Double(SR)))
    let xfadeF = 4 * SR
    let cycleF = max(SR * 5, trackFrames - xfadeF)

    for i in 0..<segLen {
        let destF = startF + i
        var sL: Float = 0
        var sR: Float = 0
        if i < trackFrames {
            let srcIdx = (trackStartFrame + i) * 2
            sL = track[srcIdx]
            sR = track[srcIdx + 1]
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
        if i < fadeInF { env *= Float(i) / Float(fadeInF) }
        if (segLen - 1 - i) < fadeOutF { env *= Float(segLen - 1 - i) / Float(fadeOutF) }
        let g = env * baseGain
        musicBed[destF * 2]     += sL * g
        musicBed[destF * 2 + 1] += sR * g
    }
}

// Compute exact start & end seconds for each of the 10 Acts from timings.json
for act in 1...10 {
    let actChunks = payload.chunks.filter { $0.act == act }
    guard let first = actChunks.first, let last = actChunks.last else { continue }
    let aStart = first.visual_start_sec
    // Leave a 1.2s dramatic breathing drop right before Acts 4, 6, and 9; smooth 2.5s overlap otherwise
    let hasSilenceDrop = (act == 3 || act == 5 || act == 8)
    let aEnd = hasSilenceDrop ? (last.visual_end_sec - 1.2) : min(totalSec, last.visual_end_sec + 1.5)

    switch act {
    case 1: // Cold Open Mystery: Spenta Mainyu
        addMusicSegment(track: trSpenta, trackOffsetSec: 0.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 1.5, fadeOutSec: 3.0, baseGain: 1.0)
    case 2: // 1938 & Manhattan Project: Ether Oar
        addMusicSegment(track: trEther, trackOffsetSec: 0.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 3.0, fadeOutSec: 3.0, baseGain: 0.95)
    case 3: // Kitchen Miracle -> Warning Cracks: Night Snow -> Silence drop before Parkersburg files
        addMusicSegment(track: trNight, trackOffsetSec: 0.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 3.0, fadeOutSec: 2.2, baseGain: 0.95)
    case 4: // Secret Files of Parkersburg (1976-1984): Maestro Tlakaelel (early dark pulse)
        addMusicSegment(track: trMaestro, trackOffsetSec: 15.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 2.0, fadeOutSec: 3.2, baseGain: 1.05)
    case 5: // Wilbur Tennant's Dying Herd: Tratak -> Silence drop before Rob Bilott
        addMusicSegment(track: trTratak, trackOffsetSec: 0.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 3.0, fadeOutSec: 2.2, baseGain: 1.0)
    case 6: // Rob Bilott & 110,000 Pages: Spenta Mainyu + Maestro tension
        addMusicSegment(track: trSpenta, trackOffsetSec: 10.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 2.0, fadeOutSec: 3.0, baseGain: 1.0)
    case 7: // 69,030 Vials of Blood & Courtroom Triumph: Maestro Tlakaelel (mid movement)
        addMusicSegment(track: trMaestro, trackOffsetSec: 360.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 3.0, fadeOutSec: 3.0, baseGain: 1.05)
    case 8: // OAT4 Kidney Trap & GenX Hydra: Ether Oar -> Silence drop before Planetary Rainwater
        addMusicSegment(track: trEther, trackOffsetSec: 12.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 3.0, fadeOutSec: 2.2, baseGain: 0.95)
    case 9: // Planetary Boundary & $17.5 Trillion Reckoning: Tratak
        addMusicSegment(track: trTratak, trackOffsetSec: 25.0, destStartSec: aStart, destEndSec: aEnd, fadeInSec: 2.0, fadeOutSec: 3.0, baseGain: 1.05)
    default: // Act 10 — Breaking Forever & Closing Reflection: Night Snow crystalline finale
        addMusicSegment(track: trNight, trackOffsetSec: 5.0, destStartSec: aStart, destEndSec: totalSec, fadeInSec: 3.0, fadeOutSec: 3.8, baseGain: 1.08)
    }
}

// Free raw music track buffers before mixing pass
trSpenta.removeAll(keepingCapacity: false)
trEther.removeAll(keepingCapacity: false)
trTratak.removeAll(keepingCapacity: false)
trNight.removeAll(keepingCapacity: false)
trMaestro.removeAll(keepingCapacity: false)

print("Applying 40ms-lookahead sidechain auto-ducking & soft-knee limiter in-place...")
let blockF = SR / 50 // 20ms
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
    speechActive[b] = (sqrt(sq / Double(max(1, f1 - f0))) > 0.011)
}

var duckState = [Bool](repeating: false, count: numBlocks)
var holdCounter = 0
for b in 0..<numBlocks {
    let look = min(numBlocks - 1, b + 2)
    if speechActive[b] || speechActive[look] {
        holdCounter = 14 // 280ms hold so music stays calm across natural comma pauses
    }
    if holdCounter > 0 {
        duckState[b] = true
        holdCounter -= 1
    }
}

let duckedGain: Float   = 0.14
let unduckedGain: Float = 0.35
var currentGain: Float  = unduckedGain
let attackCoeff: Float  = Float(exp(-1.0 / (0.045 * Double(SR))))
let releaseCoeff: Float = Float(exp(-1.0 / (0.600 * Double(SR))))

@inline(__always)
func softLimit(_ x: Float) -> Float {
    let ax = abs(x)
    if ax <= 0.80 { return x }
    let excess = ax - 0.80
    let compressed = 0.80 + 0.14 * tanh(excess / 0.14)
    return x >= 0 ? compressed : -compressed
}

for f in 0..<totalFrames {
    let b = min(numBlocks - 1, f / blockF)
    let target = duckState[b] ? duckedGain : unduckedGain
    if target < currentGain {
        currentGain = attackCoeff * currentGain + (1.0 - attackCoeff) * target
    } else {
        currentGain = releaseCoeff * currentGain + (1.0 - releaseCoeff) * target
    }
    voice[f * 2]     = softLimit(voice[f * 2]     + musicBed[f * 2]     * currentGain)
    voice[f * 2 + 1] = softLimit(voice[f * 2 + 1] + musicBed[f * 2 + 1] * currentGain)
}

musicBed.removeAll(keepingCapacity: false)

print("Encoding 48 kHz 192 kbps Stereo AAC master M4A...")
try? FileManager.default.removeItem(atPath: outM4A)
let m4aURL = URL(fileURLWithPath: outM4A)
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
CMAudioFormatDescriptionCreate(
    allocator: kCFAllocatorDefault, asbd: &asbd, layoutSize: 0, layout: nil,
    magicCookieSize: 0, magicCookie: nil, extensions: nil, formatDescriptionOut: &fmtDesc
)

let chunkFrames = 16384
var frameCursor = 0
while frameCursor < totalFrames {
    while !aInput.isReadyForMoreMediaData {
        Thread.sleep(forTimeInterval: 0.002)
    }
    let countF = min(chunkFrames, totalFrames - frameCursor)
    let byteLen = countF * 8
    var blockBuf: CMBlockBuffer?
    CMBlockBufferCreateWithMemoryBlock(
        allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: byteLen,
        blockAllocator: kCFAllocatorDefault, customBlockSource: nil,
        offsetToData: 0, dataLength: byteLen, flags: 0, blockBufferOut: &blockBuf
    )
    voice.withUnsafeBytes { rawPtr in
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
print("SUCCESS! Wrote 60-min broadcast master audio to: \(outM4A)")
