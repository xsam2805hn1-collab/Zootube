import AVFoundation
import Foundation

// ============================================================================
// Phiên Bản Tiếng Việt — Lossless Passthrough Final Assembler
// Usage: assemble_full_60min_vi [max_act_default_10] [output_mp4_path]
// ============================================================================

let baseDir = "/Users/hoangminhduc/Downloads/Youtube"
let projDir = "\(baseDir)/projects/02-forever-chemicals"
let buildDir = "\(projDir)/build_vi"
let timingsPath = "\(projDir)/narration_vi/timings.json"
let maxAct = CommandLine.arguments.count >= 2 ? (Int(CommandLine.arguments[1]) ?? 10) : 10
let finalMP4 = CommandLine.arguments.count >= 3
    ? CommandLine.arguments[2]
    : "\(baseDir)/Ho Da Dau Doc 99% Mau Nhan Loai - Hoa Chat Vinh Cuu (Ban Tieng Viet Full HD 1080p).mp4"
let audioPath = CommandLine.arguments.count >= 4
    ? CommandLine.arguments[3]
    : "\(buildDir)/master-audio-vi.m4a"
let chaptersOut = "\(projDir)/exact-youtube-chapters-vi.txt"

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

var retainedAssets: [AVURLAsset] = []
var videoCursor: CMTime = .zero

for act in 1...maxAct {
    let actPath = String(format: "%@/act%02d.mp4", buildDir, act)
    guard FileManager.default.fileExists(atPath: actPath) else { fatalError("Missing \(actPath)") }
    let asset = AVURLAsset(url: URL(fileURLWithPath: actPath))
    retainedAssets.append(asset)
    guard let vTrack = asset.tracks(withMediaType: .video).first else { fatalError("No video in \(actPath)") }
    let dur = asset.duration
    try compV.insertTimeRange(CMTimeRange(start: .zero, duration: dur), of: vTrack, at: videoCursor)
    videoCursor = CMTimeAdd(videoCursor, dur)
}

let audioAsset = AVURLAsset(url: URL(fileURLWithPath: audioPath))
retainedAssets.append(audioAsset)
guard let aTrack = audioAsset.tracks(withMediaType: .audio).first else { fatalError("No audio in \(audioPath)") }
try compA.insertTimeRange(CMTimeRange(start: .zero, duration: min(videoCursor, audioAsset.duration)), of: aTrack, at: .zero)

try? FileManager.default.removeItem(atPath: finalMP4)
let exporter = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetPassthrough)!
exporter.outputURL = URL(fileURLWithPath: finalMP4)
exporter.outputFileType = .mp4
exporter.shouldOptimizeForNetworkUse = true

let sem = DispatchSemaphore(value: 0)
exporter.exportAsynchronously { sem.signal() }
sem.wait()
guard exporter.status == .completed else { fatalError("Export failed: \(String(describing: exporter.error))") }

let actTitlesVI = [
    1: "Hồi I — Mẫu máu đối chứng biến mất (Kho huyết thanh Chiến tranh Triều Tiên 1950)",
    2: "Hồi II — Sinh ra từ hầm hạt nhân (Tai nạn bình khí 1938 & Oak Ridge K-25)",
    3: "Hồi III — Phép màu nhà bếp & bọt chữa cháy sân bay (Tefal, Scotchgard & AFFF)",
    4: "Hồi IV — Hồ sơ mật Parkersburg (Biên bản nội bộ 1961–1984)",
    5: "Hồi V — Đàn bò bên suối Dry Run (Cuốn băng VHS của Wilbur Tennant)",
    6: "Hồi VI — Luật sư nội bộ kéo một sợi chỉ (Rob Bilott & 110,000 trang tài liệu)",
    7: "Hồi VII — 69,030 ống máu lịch sử (Dự án Y tế C8 & bản án $670.7 triệu)",
    8: "Hồi VIII — Quái vật Hydra 15,000 phân tử (Bẫy thận OAT4 & Gen-X)",
    9: "Hồi IX — Khi nước mưa vượt ranh giới hành tinh ($4 tỷ lợi nhuận vs $17.5 nghìn tỷ thiệt hại)",
    10: "Hồi X — Phá vỡ 'Vĩnh cửu' (Hiến huyết tương, màng lọc RO & phản ứng DMSO/NaOH)"
]

if maxAct == 10,
   let jsonData = try? Data(contentsOf: URL(fileURLWithPath: timingsPath)),
   let payload = try? JSONDecoder().decode(TimingsPayload.self, from: jsonData) {
    var lines: [String] = []
    for act in 1...10 {
        if let first = payload.chunks.first(where: { $0.act == act }) {
            let s = act == 1 ? 0 : Int(round(first.visual_start_sec))
            lines.append(String(format: "%02d:%02d %@", s / 60, s % 60, actTitlesVI[act] ?? "Hồi \(act)"))
        }
    }
    try? (lines.joined(separator: "\n") + "\n").write(toFile: chaptersOut, atomically: true, encoding: .utf8)
}

print(String(format: "SUCCESS! Exported Vietnamese Full HD 1080p video (%.2f min): %@", CMTimeGetSeconds(videoCursor) / 60.0, finalMP4))
