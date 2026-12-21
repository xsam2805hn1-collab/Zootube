import AVFoundation
import Foundation

// ============================================================================
// Lossless Passthrough 60-Minute Full HD 1080p Final Assembler
// Concatenates build/act01.mp4 .. act10.mp4 + build/master-audio-60min.m4a
// without video re-encoding (finishes in ~5 seconds!) and writes exact
// YouTube chapter timestamps matching the synthesized voiceover timeline.
// ============================================================================

let baseDir = "/Users/hoangminhduc/Downloads/Youtube"
let projDir = "\(baseDir)/projects/02-forever-chemicals"
let buildDir = "\(projDir)/build"
let timingsPath = "\(projDir)/narration/timings.json"
let finalMP4 = "\(baseDir)/They Poisoned 99% of Human Blood - Forever Chemicals (Full HD 1080p).mp4"
let chaptersOut = "\(projDir)/exact-youtube-chapters.txt"

struct ChunkTiming: Decodable {
    let index: Int
    let id: String
    let act: Int
    let part: Int
    let visual_start_sec: Double
    let visual_end_sec: Double
}

struct TimingsPayload: Decodable {
    let total_duration_sec: Double
    let chunks: [ChunkTiming]
}

let comp = AVMutableComposition()
guard let compV = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
      let compA = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create composition tracks")
}

// CRITICAL: Retain all AVURLAssets so ARC never deallocates parent assets (prevents OSStatus -12780)
var retainedAssets: [AVURLAsset] = []
var videoCursor: CMTime = .zero

for act in 1...10 {
    let actPath = String(format: "%@/act%02d.mp4", buildDir, act)
    guard FileManager.default.fileExists(atPath: actPath) else {
        fatalError("Missing \(actPath)")
    }
    let asset = AVURLAsset(url: URL(fileURLWithPath: actPath))
    retainedAssets.append(asset)
    guard let vTrack = asset.tracks(withMediaType: .video).first else {
        fatalError("No video track in \(actPath)")
    }
    let dur = asset.duration
    try compV.insertTimeRange(CMTimeRange(start: .zero, duration: dur), of: vTrack, at: videoCursor)
    print(String(format: "Appended act%02d.mp4 (%.2fs) at %.2fs", act, CMTimeGetSeconds(dur), CMTimeGetSeconds(videoCursor)))
    videoCursor = CMTimeAdd(videoCursor, dur)
}

let audioPath = "\(buildDir)/master-audio-60min.m4a"
let audioAsset = AVURLAsset(url: URL(fileURLWithPath: audioPath))
retainedAssets.append(audioAsset)
guard let aTrack = audioAsset.tracks(withMediaType: .audio).first else {
    fatalError("No audio track in \(audioPath)")
}
let finalAudioDur = min(videoCursor, audioAsset.duration)
try compA.insertTimeRange(CMTimeRange(start: .zero, duration: finalAudioDur), of: aTrack, at: .zero)

try? FileManager.default.removeItem(atPath: finalMP4)
guard let exporter = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetPassthrough) else {
    fatalError("Could not create passthrough exporter")
}
exporter.outputURL = URL(fileURLWithPath: finalMP4)
exporter.outputFileType = .mp4
exporter.shouldOptimizeForNetworkUse = true

print("Muxing 10 Full HD 1080p Acts + 48 kHz Stereo Master Audio via Passthrough...")
let sem = DispatchSemaphore(value: 0)
exporter.exportAsynchronously { sem.signal() }
sem.wait()

guard exporter.status == .completed else {
    fatalError("Export failed: \(String(describing: exporter.error))")
}

// Export exact YouTube Chapters
let actTitles = [
    1: "Act I — The Missing Control Group (The 1950 Korean War Blood Vault)",
    2: "Act II — Born in an Atomic Vault (1938 Discovery & Oak Ridge K-25)",
    3: "Act III — Miracle in Every Kitchen, Foam on Every Runway (Tefal, Scotchgard & AFFF)",
    4: "Act IV — The Secret Files of Parkersburg (1961–1984 Internal Memos)",
    5: "Act V — The Cows of Dry Run Creek (Wilbur Tennant's VHS Tapes)",
    6: "Act VI — The Insider Who Pulled One Thread (Rob Bilott & The 110,000 Pages)",
    7: "Act VII — 69,030 Vials of Blood (The C8 Health Project & Courtroom Reckoning)",
    8: "Act VIII — The Hydra of 15,000 Molecules (The OAT4 Kidney Trap & GenX)",
    9: "Act IX — When Rainwater Crossed a Planetary Boundary ($4B Profit vs $17.5T Cost)",
    10: "Act X — How Science Is Breaking 'Forever' (Plasma Trials, RO & DMSO/NaOH)"
]

if let jsonData = try? Data(contentsOf: URL(fileURLWithPath: timingsPath)),
   let payload = try? JSONDecoder().decode(TimingsPayload.self, from: jsonData) {
    var lines: [String] = []
    for act in 1...10 {
        if let first = payload.chunks.first(where: { $0.act == act }) {
            let s = act == 1 ? 0 : Int(round(first.visual_start_sec))
            let mm = s / 60
            let ss = s % 60
            lines.append(String(format: "%02d:%02d %@", mm, ss, actTitles[act] ?? "Act \(act)"))
        }
    }
    try? (lines.joined(separator: "\n") + "\n").write(toFile: chaptersOut, atomically: true, encoding: .utf8)
    print("Wrote exact YouTube chapter timestamps to: \(chaptersOut)")
}

print(String(format: "SUCCESS! Final Full HD 1080p Documentary (%.2f minutes): %@", CMTimeGetSeconds(videoCursor) / 60.0, finalMP4))
