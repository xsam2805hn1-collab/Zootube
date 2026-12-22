import AVFoundation
import AppKit
import CoreGraphics
import CoreImage
import Foundation

// ============================================================================
// Phiên Bản Tiếng Việt — Engine Dựng Phim Tài Liệu 1080p Phong Cách Bienac
// Usage: render_act_bienac_1080p_vi <act_number 1..10>
// Đọc thời lượng chuẩn từ narration_vi/timings.json và xuất
// build_vi/act01.mp4 .. build_vi/act10.mp4 (1920x1080 @ 30fps H.264 High Profile)
// ============================================================================

guard CommandLine.arguments.count >= 2, let targetAct = Int(CommandLine.arguments[1]), (1...10).contains(targetAct) else {
    fatalError("Usage: render_act_bienac_1080p_vi <act_number 1..10>")
}

let W = 1920
let H = 1080
let FPS: Int32 = 30

let baseDir = "/Users/hoangminhduc/Downloads/Youtube"
let projDir = "\(baseDir)/projects/02-forever-chemicals"
let imgDir = "\(projDir)/assets/images"
let vidDir = "\(projDir)/assets/videos"
let timingsPath = "\(projDir)/narration_vi/timings.json"
let buildDir = "\(projDir)/build_vi"
try? FileManager.default.createDirectory(atPath: buildDir, withIntermediateDirectories: true)

let outPath = String(format: "%@/act%02d.mp4", buildDir, targetAct)

struct ChunkTiming: Decodable {
    let index: Int
    let id: String
    let act: Int
    let part: Int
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

enum VisualModule {
    case chromatogram(title: String, peakLabel: String, subLabel: String)
    case serumBars(rows: [(String, String, CGFloat, Bool)])
    case bondEnergy(showDecarb: Bool)
    case schematic(title: String, steps: [(String, String)])
    case thresholdCurve(title: String, thresholdLabel: String, items: [(String, CGFloat, Bool)])
    case memoCard(header: String, subject: String, line1A: String, line1B: String, line2A: String, line2B: String, footer: String)
    case riverMap(riverName: String, nodes: [(String, String)])
    case diseaseMatrix(showVerdicts: Bool)
    case kidneyLoop(showPlasmaTrial: Bool)
    case planetaryScale(showEPALimit: Bool)
}

struct CaptionBeat {
    let t1: String
    let t2: String
    let t3: String
    let gold: Bool
}

struct SegmentSpec {
    let chapterBanner: String
    let brollFile: String
    let brollOffset: Double
    let imgA: String
    let stampA: String
    let imgB: String
    let stampB: String
    let module: VisualModule
    let beats: [CaptionBeat]
}

func cgColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    return CGColor(srgbRed: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}
func nsColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> NSColor {
    return NSColor(srgbRed: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}

let colIvory    = nsColor(242, 239, 233)
let colWarmGray = nsColor(184, 178, 166)
let colSlate    = nsColor(124, 152, 176)
let colGold     = nsColor(229, 201, 123)
let colCrimson  = nsColor(217, 83, 79)
let colFluorine = nsColor(74, 222, 128)

func smoothStep(_ e0: CGFloat, _ e1: CGFloat, _ x: CGFloat) -> CGFloat {
    if e1 <= e0 { return x >= e1 ? 1.0 : 0.0 }
    let t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3.0 - 2.0 * t)
}

// Trọn bộ 30 phân cảnh Việt hóa chuẩn học thuật phong cách Bienac (act01_p1 .. act10_p3)
let SPECS: [String: SegmentSpec] = [
    "act01_p1": SegmentSpec(
        chapterBanner: "HỒI I · MẪU MÁU ĐỐI CHỨNG BIẾN MẤT",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 65.0,
        imgA: "act01_01_blood_vials_lab", stampA: "PHÒNG THÍ NGHIỆM 3M // ST. PAUL, MINNESOTA (MÙA THU 1997)",
        imgB: "act07_01_epidemiology_blood_centrifuge", stampB: "HUYẾT THANH CHỮ THẬP ĐỎ MỸ // SÀNG LỌC 6 TIỂU BANG",
        module: .chromatogram(title: "Phổ Khối Lượng LC-MS · Sàng Lọc Mẫu Máu Đối Chứng", peakLabel: "m/z = 499 · PFOS (Hợp chất 8 Carbon)", subLabel: "100% mẫu ngân hàng máu Chữ Thập Đỏ hiện đại đều dương tính"),
        beats: [
            CaptionBeat(t1: "Mùa Thu 1997 · Saint Paul, Minnesota", t2: "Nhà Hóa Học Kris Hansen & Phép Hiệu Chuẩn Bất Khả Thi", t3: "Đi tìm một mẫu huyết thanh máu người sạch để làm mốc chuẩn 0", gold: true),
            CaptionBeat(t1: "Khối Lượng Phân Tử 499 · PFOS", t2: "Hoạt Chất Cốt Lõi Của Scotchgard & Bọt Chữa Cháy Quân Sự", t3: "Mẫu nước cất chạy phẳng tuyệt đối — chỉ có máu người vọt đỉnh đỏ", gold: false),
            CaptionBeat(t1: "Ngân Hàng Máu Khắp 6 Tiểu Bang", t2: "Đô Thị Công Nghiệp, Nông Thôn, Ven Biển & Thung Lũng Núi", t3: "Không sót một ống máu hiện đại nào thoát khỏi đỉnh hóa chất nhân tạo", gold: true)
        ]
    ),
    "act01_p2": SegmentSpec(
        chapterBanner: "HỒI I · KHO HUYẾT THANH CHIẾN TRANH TRIỀU TIÊN 1950",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 145.0,
        imgA: "act01_02_korean_war_medics_1950", stampA: "QUÂN Y HOA KỲ SC-348679 // SÔNG NAKTONG, TRIỀU TIÊN · 19/09/1950",
        imgB: "act09_01_antarctica_tibetan_rain_ice", stampB: "KHẢO SÁT SINH QUYỂN // GẤU BẮC CỰC & HẢI ÂU THÁI BÌNH DƯƠNG",
        module: .serumBars(rows: [
            ("Huyết Thanh Tân Binh Năm 1948–1951", "0.0 ppb (Mẫu Máu Sạch Cuối Cùng)", 0.02, false),
            ("Gấu Bắc Cực & Hải Âu Giữa Đại Dương", "12.8 ppb PFOS Trong Huyết Quản", 0.44, true),
            ("Ngân Hàng Máu Người Hiện Đại (1997–2000)", "29.4 ppb PFOS Trung Bình (99% Nhân Loại)", 0.96, true)
        ]),
        beats: [
            CaptionBeat(t1: "Không Còn Loài Hoang Dã Nào Sạch", t2: "Đại Bàng Đầu Trắng, Gấu Bắc Cực & Hải Âu Thái Bình Dương", t3: "Chuỗi C–F nhân tạo hiện diện cách ống khói gần nhất hơn 3,000 km", gold: false),
            CaptionBeat(t1: "Kho Huyết Thanh Đông Lạnh 1948–1951", t2: "Máu Tân Binh Mỹ Trước Kỷ Nguyên Thương Mại Hóa Fluorocarbon", t3: "Đường kẻ máy khối phổ nằm phẳng lặng: 0.0 phần tỷ", gold: true),
            CaptionBeat(t1: "99% Máu Nhân Loại Bị Viết Lại Sau 50 Năm", t2: "Không Một Cuộc Bỏ Phiếu · Không Một Nhãn Cảnh Báo", t3: "Từ cá voi đáy biển sâu tới máu cuống rốn trẻ sơ sinh", gold: true)
        ]
    ),
    "act01_p3": SegmentSpec(
        chapterBanner: "HỒI I · PHÁO ĐÀI LIÊN KẾT CARBON – FLUORINE",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 70.0,
        imgA: "act04_02_pfos_3d_structure", stampA: "PERFLUOROOCTANESULFONATE (C₈F₁₇SO₃⁻) // GIÁP XOẮN FLUORINE",
        imgB: "act01_03_pfoa_3d_molecule", stampB: "NGUYÊN TỐ SỐ 9: FLUORINE // ĐỘ ÂM ĐIỆN 3.98 PAULING",
        module: .bondEnergy(showDecarb: false),
        beats: [
            CaptionBeat(t1: "Ô Số 9 · Nguyên Tố Fluorine", t2: "Độ Âm Điện 3.98 Pauling — Nam Châm Hút Điện Tử Mạnh Nhất", t3: "Đặc tính bán ion ép chặt hạt nhân Carbon và Fluorine như ê-tô từ trường", gold: true),
            CaptionBeat(t1: "544 Kilojoule Trên Mỗi Mol", t2: "Liên Kết Đơn Cộng Hóa Trị Bền Nhất Hóa Học Hữu Cơ", t3: "Kháng nước, dầu, lửa, tia cực tím và 3.8 tỷ năm tiến hóa của vi sinh vật", gold: false),
            CaptionBeat(t1: "Hóa Chất Vĩnh Cửu · 60 Năm Che Giấu", t2: "15,000 Phân Tử Bất Tử Do Con Người Rèn Ra", t3: "Các tập đoàn đã biết độc tính trên cơ thể sống trước công chúng 40 năm", gold: true)
        ]
    ),
    "act02_p1": SegmentSpec(
        chapterBanner: "HỒI II · 06/04/1938: CHIẾC BÌNH THÉP BỊ CƯA ĐÔI",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 130.0,
        imgA: "extra01_gas_cylinders_lab", stampA: "PHÒNG THÍ NGHIỆM JACKSON DUPONT // NEW JERSEY (06/04/1938)",
        imgB: "act02_01_dupont_experimental_station", stampB: "TS. ROY J. PLUNKETT & JACK REBOK // THÍ NGHIỆM KHÍ LÀM LẠNH TFE",
        module: .schematic(title: "Ngày 06/04/1938 · Phản Ứng Trùng Hợp TFE Bất Ngờ", steps: [
            ("1. Khí Nén Tetrafluoroethylene (C₂F₄)", "45 kg bảo quản qua đêm trong đá khô (-78°C)"),
            ("2. Áp Suất Bằng 0 Trên Đồng Hồ", "Van mở không xì hơi — nhưng bình vẫn nặng nguyên vẹn"),
            ("3. Cưa Đôi Vỏ Bình Thép", "Thành sắt xúc tác tạo lớp bột trắng trơn kỳ lạ: PTFE")
        ]),
        beats: [
            CaptionBeat(t1: "06/04/1938 · Deepwater, New Jersey", t2: "Tiến Sĩ Trẻ Roy Plunkett (27 Tuổi) & Phụ Tá Jack Rebok", t3: "Đi tìm chất làm lạnh không độc cho tủ lạnh gia đình tại DuPont", gold: true),
            CaptionBeat(t1: "Chiếc Bình Rỗng Nặng Đầy Khí", t2: "Kim Áp Suất Chỉ Vạch 0 — Mặt Cân Quả Tạ Không Đổi", t3: "Nhát cưa sắt mở ra vật liệu trơn nhất lịch sử nhân loại", gold: false)
        ]
    ),
    "act02_p2": SegmentSpec(
        chapterBanner: "HỒI II · POLYTETRAFLUOROETHYLENE (PTFE)",
        brollFile: "vid02_atomic_manhattan_project_oak_ridge.mp4", brollOffset: 55.0,
        imgA: "extra02_ptfe_chemical_structure", stampA: "BẰNG SÁNG CHẾ HOA KỲ SỐ 2,230,654 // POLYMER TFE (1941)",
        imgB: "act02_01_dupont_experimental_station", stampB: "TRẠM THỰC NGHIỆM DUPONT // THỬ THÁCH AXIT BỐC KHÓI & NHIỆT",
        module: .bondEnergy(showDecarb: false),
        beats: [
            CaptionBeat(t1: "Trơn Hơn Băng Ướt Trượt Trên Băng Ướt", t2: "Polytetrafluoroethylene — Chuỗi Khổng Lồ (CF₂–CF₂)ₙ", t3: "Bất khả xâm phạm trước axit sunfuric đặc, axit nitric và mỏ hàn điện", gold: false),
            CaptionBeat(t1: "1942 · Khủng Hoảng Làm Giàu Uranium", t2: "Tách 0.7% Đồng Vị Phân Hạch U-235 Khỏi 99.3% U-238", t3: "Thế chiến II đánh thức phát minh bị cất trong ngăn kéo của Plunkett", gold: true)
        ]
    ),
    "act02_p3": SegmentSpec(
        chapterBanner: "HỒI II · DỰ ÁN MANHATTAN: NHÀ MÁY K-25 OAK RIDGE",
        brollFile: "vid02_atomic_manhattan_project_oak_ridge.mp4", brollOffset: 115.0,
        imgA: "act02_02_oak_ridge_k25_aerial", stampA: "DỰ ÁN MANHATTAN // TỔ HỢP KHUẾCH TÁN KHÍ K-25 (RỘNG 44 MẪU ANH)",
        imgB: "act02_03_oak_ridge_workers_1945", stampB: "OAK RIDGE, TENNESSEE // MẬT DANH QUÂN SỰ: 'ĐỒ CỦA JOE'",
        module: .schematic(title: "Oak Ridge K-25 · Kìm Giữ Khí Uranium Hexafluoride (UF₆)", steps: [
            ("Ác Mộng Ăn Mòn Khí UF₆", "Ăn thủng van kim loại & kích nổ dầu mỡ bôi trơn thông thường"),
            ("Mật Danh 'Joe's Stuff'", "Gioăng đệm PTFE bão hòa fluorine giữ kín hàng nghìn dặm ống K-25"),
            ("1945–1947 · Bước Ngoặt Thời Bình", "DuPont đăng ký TEFLON · 3M mua công nghệ điện hóa (C8 & PFOS)")
        ]),
        beats: [
            CaptionBeat(t1: "Pháo Đài K-25 · 44 Mẫu Anh Dưới Một Mái Nhà", t2: "Chặn Đứng Khí Ăn Mòn Hung Hãn Uranium Hexafluoride (UF₆)", t3: "Quân đội Mỹ trưng dụng toàn bộ sản lượng dưới mật danh 'Joe's Stuff'", gold: true),
            CaptionBeat(t1: "1945 · Thương Hiệu Dân Sự TEFLON", t2: "Cùng Lúc Tại Minnesota: Giáo Sư Joseph Simons & 3M", t3: "Fluor hóa điện hóa khai sinh hai phân tử 8 carbon tan trong nước: C8 & PFOS", gold: false)
        ]
    ),
    "act03_p1": SegmentSpec(
        chapterBanner: "HỒI III · WASHINGTON WORKS & CHIẾC CHẢO CHỐNG DÍNH",
        brollFile: "vid03_1950s_kitchen_housewife_appliances.mp4", brollOffset: 65.0,
        imgA: "act04_01_ohio_river_parkersburg", stampA: "TỔ HỢP WASHINGTON WORKS (1951) // PARKERSBURG, TÂY VIRGINIA",
        imgB: "act03_01_teflon_nonstick_pan", stampB: "MARC & COLETTE GRÉGOIRE // CHẢO CHỐNG DÍNH TEFAL (1954–1956)",
        module: .schematic(title: "1951 · Vì Sao DuPont Cần 'Xà Phòng C-8' Của 3M?", steps: [
            ("Nguy Cơ Nổ Bồn Khí Khô", "Trùng hợp khí TFE tỏa nhiệt cực mạnh, dễ nổ dây chuyền"),
            ("Giải Pháp Nhũ Tương Nước", "C8 (PFOA) của 3M giữ hạt Teflon lơ lửng mịn màng trong bồn nước"),
            ("Khuyến Cáo Của 3M Năm 1951", "Phải đốt hủy hoặc thu hồi C8 — tuyệt đối không xả ra sông")
        ]),
        beats: [
            CaptionBeat(t1: "1951 · Nhà Máy Washington Works Bên Sông Ohio", t2: "DuPont Mua Từng Thùng Phuy Chất Trợ Phân Tán 'C-8' Từ 3M", t3: "3M đã dặn từ năm 1951: phải đốt hủy chất thải, không xả ra sông suối", gold: true),
            CaptionBeat(t1: "1954–1961 · Cơn Sốt Chảo Tefal & Happy Pan", t2: "Câu Hỏi Trong Bếp Của Bà Colette Grégoire Làm Đổi Đời Nội Trợ", t3: "Hàng triệu chiếc chảo chống dính tiến vào mọi gia đình Âu – Mỹ", gold: false)
        ]
    ),
    "act03_p2": SegmentSpec(
        chapterBanner: "HỒI III · SCOTCHGARD & HỒI CHUÔNG ĐỘC TÍNH ĐẦU TIÊN",
        brollFile: "vid03_1950s_kitchen_housewife_appliances.mp4", brollOffset: 140.0,
        imgA: "act03_01_teflon_nonstick_pan", stampA: "3M SCOTCHGARD (1956) & PHÒNG ĐỘC CHẤT HASKELL DUPONT (1961)",
        imgB: "act02_01_dupont_experimental_station", stampB: "BIÊN BẢN DOROTHY HOOD (1961) // 'THAO TÁC CẨN TRỌNG CAO ĐỘ'",
        module: .thresholdCurve(title: "Cảnh Báo Đỏ Nội Bộ Đầu Tiên (1950–1962)", thresholdLabel: "Ngưỡng Phân Hủy Nhiệt PTFE: > 260°C – 300°C", items: [
            ("1956 ĐH Stanford: Bám Chặt Vào Protein Huyết Tương Người", 0.55, false),
            ("1961 Dorothy Hood (DuPont): Gan Chuột & Thỏ Phình To Ở Liều Thấp", 0.78, true),
            (">260°C 'Cơn Run Teflon' (Công Nhân Sốt 40°C / Chim Cảnh Chết Ngạt)", 0.98, true)
        ]),
        beats: [
            CaptionBeat(t1: "1953–1956 · Đôi Giày Vải & Bình Xịt Scotchgard", t2: "Phát Hiện Tình Cờ Của Patsy Sherman Phủ Kín Đồ Gia Dụng", t3: "Ghế sofa, thảm sàn, áo mưa và hộp đồ ăn nhanh ngậm hoạt chất PFOS", gold: false),
            CaptionBeat(t1: "1961 · Biên Bản Bị Khóa Của Dorothy Hood", t2: "Trưởng Phòng Độc Chất DuPont Cảnh Báo Gan Động Vật Phình To", t3: "Công nhân hút thuốc dính bụi Teflon sốt run 40°C vì khói polymer", gold: true)
        ]
    ),
    "act03_p3": SegmentSpec(
        chapterBanner: "HỒI III · THẢM HỌA U.S.S. FORRESTAL & BỌT CHỮA CHÁY AFFF",
        brollFile: "vid04_military_firefighting_foam_navy.mp4", brollOffset: 65.0,
        imgA: "act03_02_uss_forrestal_1967_fire", stampA: "HẢI QUÂN MỸ USN-1124775 // CHÁY TÀU SÂN BAY FORRESTAL · 29/07/1967",
        imgB: "act03_03_afff_foam_airport_test", stampB: "BỌT TẠO MÀNG NƯỚC (AFFF) // QUY ĐỊNH BẮT BUỘC TOÀN CẦU",
        module: .schematic(title: "29/07/1967 · Bọt Chữa Cháy AFFF Lan Khắp Thế Giới", steps: [
            ("Biển Lửa Trên Tàu U.S.S. Forrestal", "134 thủy thủ thiệt mạng — nước thường bất lực trước xăng phản lực"),
            ("Hải Quân Mỹ + 3M: Bọt AFFF", "Màng lỏng PFOS dập tắt đám cháy nhiên liệu bay dưới 30 giây"),
            ("Quả Bom Nổ Chậm Dưới Lòng Đất", "Hàng triệu lít bọt diễn tập thấm thẳng xuống tầng nước ngầm đô thị")
        ]),
        beats: [
            CaptionBeat(t1: "29/07/1967 · Thảm Họa Tàu Sân Bay Forrestal", t2: "134 Thủy Thủ Thiệt Mạng Trong Biển Lửa Nhiên Liệu Phản Lực", t3: "Thúc đẩy lệnh bắt buộc dùng bọt PFOS tại sân bay quân sự & dân dụng", gold: true),
            CaptionBeat(t1: "Bọt Tạo Màng Nước A-Triple-F", t2: "Thần Hộ Mệnh Trên Đường Băng — Độc Chất Vĩnh Cửu Dưới Mạch Ngầm", t3: "Từng lớp bọt trắng trôi xuống cống sân bay ngấm nguyên vẹn vào nước uống", gold: false)
        ]
    ),
    "act04_p1": SegmentSpec(
        chapterBanner: "HỒI IV · CÚ ĐIỆN THOẠI NĂM 1975 & LUẬT TSCA",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 190.0,
        imgA: "act01_01_blood_vials_lab", stampA: "NGHIÊN CỨU MÁU TAVES & GUY // ĐẠI HỌC ROCHESTER (1975–1976)",
        imgB: "extra05_epa_washington_hq", stampB: "ĐẠO LUẬT KIỂM SOÁT CHẤT ĐỘC HẠI (1976) // CHE GIẤU ĐIỀU 8(e)",
        module: .chromatogram(title: "1976 · Xét Nghiệm Máu Tối Mật Tại Nhà Máy Chemolite 3M", peakLabel: "Nồng Độ Cao Gấp 1,000 Lần Ở Công Nhân 3M", subLabel: "3M giả vờ không biết với Taves & Guy — và giấu nhẹm khỏi cơ quan EPA"),
        beats: [
            CaptionBeat(t1: "1975 · Cuộc Điện Thoại Của Taves & Guy", t2: "Hai Học Giả Phát Hiện Fluorine Hữu Cơ Lạ Trong Ngân Hàng Máu Mỹ", t3: "3M giả vờ mù tịt — rồi âm thầm tự xét nghiệm xác nhận chính là PFOS", gold: true),
            CaptionBeat(t1: "Cao Gấp 1,000 Lần Trong Máu Công Nhân", t2: "Phớt Lờ Điều 8(e) Đạo Luật Kiểm Soát Chất Độc Hại Năm 1976", t3: "Cả 3M và DuPont đều khóa chặt hồ sơ máu vào tủ sắt nội bộ", gold: false)
        ]
    ),
    "act04_p2": SegmentSpec(
        chapterBanner: "HỒI IV · THÁNG 03/1981: DỊ TẬT TRẺ SƠ SINH DÂY CHUYỀN TEFLON",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 65.0,
        imgA: "act04_01_ohio_river_parkersburg", stampA: "HỒ SƠ Y TẾ WASHINGTON WORKS // PHÂN XƯỞNG TEFLON (01–03/1981)",
        imgB: "extra06_ohio_river_barge_industrial", stampB: "MẸ CON SUE & BUCKY BAILEY // SINH NGÀY 16/01/1981",
        module: .memoCard(
            header: "TỐI MẬT // GIÁM SÁT Y TẾ DUPONT WASHINGTON WORKS — 03/1981",
            subject: "CHỦ ĐỀ: THÍ NGHIỆM QUÁI THAI MẮT CHUỘT 3M & NỮ CÔNG NHÂN MANG THAI",
            line1A: "CẢNH BÁO TỪ 3M: Chuột mẹ phơi nhiễm C-8 sinh con bị dị tật mắt bẩm sinh.",
            line1B: "RÀ SOÁT NỘI BỘ: Theo dõi 8 nữ công nhân mang thai tại phân xưởng Teflon.",
            line2A: "KẾT QUẢ: 2 trên 7 trẻ sơ sinh (29%) bị dị tật mắt và gương mặt nghiêm trọng.",
            line2B: "CA SỐ 1 (16/01/1981): Bé Bucky Bailey — 1 lỗ mũi, đồng tử khuyết lỗ khóa.",
            footer: "TRẠNG THÁI: ĐÌNH CHỈ NGHIÊN CỨU · KHÔNG BÁO CÁO CHO CƠ QUAN EPA"
        ),
        beats: [
            CaptionBeat(t1: "1978–1979 · Máu Công Nhân & Khỉ Thí Nghiệm Chết", t2: "Giám Đốc Y Tế Bruce Karrh Xác Nhận C8 Tích Tụ Kèm Men Gan Tăng", t3: "100% khỉ nhiễm liều cao tử vong nhưng không một dòng nào gửi tới EPA", gold: false),
            CaptionBeat(t1: "16/01/1981 · Cậu Bé William 'Bucky' Bailey", t2: "2 Trên 7 Ca Sinh Ở Phân Xưởng Teflon Mang Dị Tật Mắt & Mũi", t3: "Trùng khớp rùng rợn với cảnh báo quái thai học trên chuột của 3M", gold: true)
        ]
    ),
    "act04_p3": SegmentSpec(
        chapterBanner: "HỒI IV · 22/05/1984: QUYẾT ĐỊNH TẠI TỔNG HÀNH DINH WILMINGTON",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 125.0,
        imgA: "extra06_ohio_river_barge_industrial", stampA: "LẤY MẪU NƯỚC MÁY NGẦM // LUBECK WV & LITTLE HOCKING OH (1984)",
        imgB: "act04_01_ohio_river_parkersburg", stampB: "TỔNG HÀNH DINH DUPONT WILMINGTON // BIÊN BẢN HỌP 22/05/1984",
        module: .memoCard(
            header: "BIÊN BẢN HỌP KÍN // TỔNG HÀNH DINH DUPONT — NGÀY 22/05/1984",
            subject: "CHỦ ĐỀ: Ô NHIỄM C-8 TRONG NƯỚC UỐNG CỘNG ĐỒNG & TRÁCH NHIỆM PHÁP LÝ",
            line1A: "MẪU NƯỚC MÁY DÂN CƯ: Little Hocking OH & Lubeck WV = 1.50 – 3.55 ppb C-8.",
            line1B: "(Vượt gấp 3 lần ngưỡng an toàn nội bộ tối mật 1.0 ppb của chính DuPont).",
            line2A: "KẾT LUẬN KINH TẾ: Cắt giảm phát thải 'không hấp dẫn về mặt kinh tế'.",
            line2B: "QUYẾT ĐỊNH: Bảo vệ lợi nhuận Teflon >$100M/năm · Tăng gấp đôi sản lượng.",
            footer: "HƠN 7,100 TẤN BÙN C-8 ĐỔ XUỐNG SÔNG OHIO & BÃI CHÔN LẤP DRY RUN"
        ),
        beats: [
            CaptionBeat(t1: "Tháng 04/1981 · Rút Nữ Công Nhân & Khép Hồ Sơ", t2: "Bác Sĩ Công Ty Trả Lời Mẹ Bucky Bailey: 'Không Có Liên Hệ Nào'", t3: "Dấu vết dị tật ở người bị giấu kín khỏi cả đối tác 3M lẫn chính phủ", gold: false),
            CaptionBeat(t1: "22/05/1984 · Phép Tính Lạnh Lùng Ở Wilmington", t2: "Nước Máy Người Dân Đạt 3.55 ppb — Gấp 3.5 Lần Trần Mật Nội Bộ", t3: "Lọc thải bị coi là 'không hấp dẫn kinh tế' — DuPont giữ im lặng và xả gấp đôi", gold: true)
        ]
    ),
    "act05_p1": SegmentSpec(
        chapterBanner: "HỒI V · 66 MẪU ĐẤT THƯỢNG NGUỒN SUỐI DRY RUN",
        brollFile: "vid06_cattle_ranch_agriculture.mp4", brollOffset: 65.0,
        imgA: "act05_01_hereford_cattle_pasture", stampA: "TRANG TRẠI WILBUR EARL TENNANT // SUỐI DRY RUN, PARKERSBURG WV",
        imgB: "act05_02_chemical_foam_polluted_creek", stampB: "BÃI CHÔN LẤP DRY RUN (MỞ 1984) // 7,100 TẤN BÙN HÓA CHẤT C-8",
        module: .riverMap(riverName: "Dòng Chảy Bãi Rác Dry Run → Đồng Cỏ Gia Đình Tennant", nodes: [
            ("Bãi Chôn Lấp Dry Run (66 Mẫu)", "7,100 tấn bùn đặc C-8 vùi xuống rãnh đất không lót đáy"),
            ("Cống Thoát Nước Ngầm Dưới Khe Núi", "Xả trực tiếp nước rỉ hóa chất ra dòng suối Dry Run"),
            ("Đồng Cỏ Bò Hereford Hạ Lưu", "280 con bò thịt của Wilbur Tennant uống nước mỗi chiều")
        ]),
        beats: [
            CaptionBeat(t1: "Wilbur Earl Tennant · Thung Lũng Dry Run", t2: "Gia Đình Chăn Nuôi Bò Hereford Đời Thứ Tư Tại Tây Virginia", t3: "Wilbur từ chối bán đất — nhưng người em bệnh tật Jim đành bán 66 mẫu thượng nguồn", gold: false),
            CaptionBeat(t1: "7,100 Tấn Bùn Độc Đội Lốt Gạch Vụn", t2: "Cam Kết Chỉ Đổ Phế Thải Xây Dựng Không Nguy Hại", t3: "Rãnh bùn không lót đáy xả thẳng xuống dòng suối đàn bò uống hàng ngày", gold: true)
        ]
    ),
    "act05_p2": SegmentSpec(
        chapterBanner: "HỒI V · BỌT TRẮNG CAO NỬA MÉT & 153 XÁC BÒ",
        brollFile: "vid06_cattle_ranch_agriculture.mp4", brollOffset: 135.0,
        imgA: "act05_02_chemical_foam_polluted_creek", stampA: "TẢNG BỌT HÓA CHẤT TRẮNG XÓA // SUỐI DRY RUN HẠ LƯU BÃI RÁC",
        imgB: "act05_01_hereford_cattle_pasture", stampB: "NHIỄM ĐỘC FLUORINE & KHỐI U // MẤT TỪ 153 ĐẾN GẦN 280 CON BÒ",
        module: .thresholdCurve(title: "Sự Sụp Đổ Sinh Học Dọc Suối Dry Run (1988–1998)", thresholdLabel: "Triệu Chứng Nhiễm Độc Nội Tạng & Fluorine Cấp Tính", items: [
            ("Tảng Bọt Xà Phòng Hóa Chất Cao Hơn 0.5 Mét Không Tan", 0.65, false),
            ("Răng Bò Đen Kịt Mủn Vỡ · Bê Non Chết Với Đôi Mắt Xanh Đục", 0.86, true),
            ("153 Con Bò Chết Đầu Tiên (Tổng Cộng Gần 280 Gia Súc Bị Chôn)", 1.00, true)
        ]),
        beats: [
            CaptionBeat(t1: "Sự Tĩnh Lặng Chết Chóc Bên Bờ Suối", t2: "Những Tảng Bọt Trắng Đặc Quánh Không Bao Giờ Tan Sau Cơn Mưa", t3: "Cá suối, ếch nhái, thỏ rừng và hươu đuôi trắng nằm chết rỉ máu mũi", gold: false),
            CaptionBeat(t1: "153 Con Bò Chết · Hàm Răng Đen Kịt Như Than", t2: "Bê Non Chào Đời Đã Chết Với Đôi Mắt Dị Tật Giống Hồ Sơ Năm 1981", t3: "Những con bò mẹ hiền lành bỗng mù lòa húc tung hàng rào rồi đổ gục", gold: true)
        ]
    ),
    "act05_p3": SegmentSpec(
        chapterBanner: "HỒI V · CHIẾC MÁY QUAY VHS GIỮA THỊ TRẤN TẬP ĐOÀN",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 185.0,
        imgA: "act04_01_ohio_river_parkersburg", stampA: "THỊ TRẤN CỦA DUPONT // THÚ Y & CHÍNH QUYỀN ĐỊA PHƯƠNG IM LẶNG",
        imgB: "act05_02_chemical_foam_polluted_creek", stampB: "CUỐN BĂNG VHS TỰ MỔ KHÁM NGHIỆM CỦA WILBUR TENNANT (1996–1998)",
        module: .memoCard(
            header: "BÁO CÁO CHÍNH THỨC // HỘI ĐỒNG THÚ Y BANG TÂY VIRGINIA & DUPONT",
            subject: "CHỦ ĐỀ: KẾT LUẬN NGUYÊN NHÂN BÒ CHẾT TẠI TRANG TRẠI TENNANT",
            line1A: "THÀNH PHẦN HỘI ĐỒNG: Một nửa bác sĩ thú y do chính DuPont chỉ định.",
            line1B: "XÉT NGHIỆM HÓA CHẤT: Không hề kiểm tra C-8 / PFOA từ bãi rác Dry Run.",
            line2A: "KẾT LUẬN ĐỔ LỖI: Vu khống Wilbur Tennant 'bỏ đói đàn bò & kém vệ sinh'.",
            line2B: "BẰNG CHỨNG CỦA WILBUR: Tự quay băng VHS lá gan đen & túi mật xanh ngọc.",
            footer: "TIA HY VỌNG CUỐI CÙNG: CHÁU TRAI BÀ HÀNG XÓM ALMA WHITE Ở CINCINNATI"
        ),
        beats: [
            CaptionBeat(t1: "Đơn Độc Giữa Đế Chế Parkersburg", t2: "Không Một Bác Sĩ Thú Y Địa Phương Nào Dám Ký Biên Bản Khám Nghiệm", t3: "Wilbur mua máy quay VHS tự ghi hình lá gan đen và túi mật xanh lè trên bùn", gold: false),
            CaptionBeat(t1: "Bị Vu Khống Tự Bỏ Đói Chính Đàn Bò Của Mình", t2: "Hội Đồng Liên Hợp Không Hề Xét Nghiệm Tìm C8 Dưới Bãi Rác", t3: "Cánh cửa cuối cùng: cháu nội bà hàng xóm Alma White tại Cincinnati", gold: true)
        ]
    ),
    "act06_p1": SegmentSpec(
        chapterBanner: "HỒI VI · VỊ LUẬT SƯ NỘI BỘ TẠI CINCINNATI",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 95.0,
        imgA: "act06_01_cincinnati_courthouse_law", stampA: "HÃNG LUẬT TAFT STETTINIUS & HOLLISTER // CINCINNATI, OHIO (10/1998)",
        imgB: "act05_01_hereford_cattle_pasture", stampB: "VỢ CHỒNG WILBUR & SANDRA TENNANT // THÙNG BĂNG VHS (01/1999)",
        module: .schematic(title: "Tháng 10/1998 · Người Thổi Còi Khó Ngờ Nhất Lịch Sử", steps: [
            ("Rob Bilott (33 Tuổi, Tân Hợp Danh)", "Luật sư chuyên bảo vệ các tập đoàn hóa chất lớn trước tòa"),
            ("Cuộc Gọi Nhờ Tên Bà Nội Alma White", "Kết nối người nông dân Parkersburg với hãng luật doanh nghiệp"),
            ("Đêm Xem Băng VHS Tháng 01/1999", "Thước phim bò chết làm sụp đổ thế giới quan của vị luật sư trẻ")
        ]),
        beats: [
            CaptionBeat(t1: "Tháng 10/1998 · Luật Sư Robert Bilott", t2: "Tân Luật Sư Hợp Danh Chuyên Bào Chữa Cho Giới Đại Tư Bản Hóa Chất", t3: "Anh từng sát cánh làm việc cùng chính đội ngũ luật sư của DuPont", gold: false),
            CaptionBeat(t1: "Cuốn Băng VHS Trong Phòng Họp Tắt Đèn", t2: "Tháng 01/1999 · Vợ Chồng Wilbur Lái Xe 3 Tiếng Tới Cincinnati", t3: "Hình ảnh đàn bò răng đen sùi bọt mép đã thay đổi lịch sử môi trường", gold: true)
        ]
    ),
    "act06_p2": SegmentSpec(
        chapterBanner: "HỒI VI · DÒNG CHÚ THÍCH 'C-8' & 110,000 TRANG GIẤY",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 220.0,
        imgA: "act06_02_archival_document_boxes", stampA: "TRÁT CƯỠNG CHẾ TÒA ÁN LIÊN BANG // 110,000+ TRANG TÀI LIỆU MẬT",
        imgB: "act06_01_cincinnati_courthouse_law", stampB: "TÒA ÁN QUẬN HOA KỲ // MÙA ĐÔNG 2000 XẾP LẠI DÒNG THỜI GIAN",
        module: .schematic(title: "1999–2000 · Kéo Lên Một Sợi Chỉ Chưa Từng Bị Quản Lý", steps: [
            ("Ký Hiệu Lạ Trong Chú Thích: 'C-8'", "Hoàn toàn vắng bóng trên mọi danh mục chất độc của EPA"),
            ("Con Mắt Của Người Trong Ngành", "Bilott biết rõ dữ liệu độc tính phải nằm trong kho mật của DuPont"),
            ("Biển Giấy 110,000 Trang Xáo Trộn", "Bò rạp trên sàn thảm suốt mùa đông xếp lại lịch sử 50 năm")
        ]),
        beats: [
            CaptionBeat(t1: "Hai Ký Tự Lọt Thỏm Trong Thư EPA: 'C-8'", t2: "Không Tồn Tại Trong Bất Kỳ Cơ Sở Dữ Liệu Hóa Chất Liên Bang Nào", t3: "Bilott hiểu ngay: sự thật chỉ nằm trong kho lưu trữ y tế riêng của DuPont", gold: true),
            CaptionBeat(t1: "110,000 Trang Hồ Sơ Đổ Xuống Nhằm Chôn Sống", t2: "Mùa Đông Năm 2000 · Xếp Từng Tờ Giấy Ố Vàng Trên Thảm Văn Phòng", t3: "Khôi phục từng mắt xích che giấu suốt nửa thế kỷ theo đúng ngày tháng", gold: false)
        ]
    ),
    "act06_p3": SegmentSpec(
        chapterBanner: "HỒI VI · BỨC THƯ 972 TRANG GỬI THẲNG TỚI EPA & BỘ TƯ PHÁP",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 90.0,
        imgA: "extra05_epa_washington_hq", stampA: "06/03/2001 // THƯ TỐ CÁO 972 TRANG + 139 BẰNG CHỨNG GỐC DUPONT",
        imgB: "act06_02_archival_document_boxes", stampB: "EMAIL LUẬT SƯ DUPONT (2000) // 'MỌI CHUYỆN SẮP VỠ LỞ Ở TÂY VIRGINIA'",
        module: .memoCard(
            header: "HỒ SƠ TỐ CÁO CÔNG ÍCH // ROBERT BILOTT GỬI U.S. EPA & BỘ TƯ PHÁP",
            subject: "NGÀY 06/03/2001 · 972 TRANG · 139 PHỤ LỤC TÀI LIỆU NỘI BỘ DUPONT",
            line1A: "THÍ NGHIỆM KHỈ NĂM 1998: Khỉ Rhesus tử vong ngay ở liều C-8 THẤP NHẤT.",
            line1B: "KHÔNG CÓ NGƯỠNG AN TOÀN: Chưa xác lập được mức phơi nhiễm vô hại nào.",
            line2A: "THÁNG 05/2000: 3M rút khỏi PFOS/C-8 — nhưng DuPont xây nhà máy tự đúc C-8!",
            line2B: "EMAIL NỘI BỘ (2000): 'Mọi chuyện sắp vỡ lở tung tóe ở Tây Virginia rồi.'",
            footer: "70,000 CƯ DÂN SÔNG OHIO VẪN ĐANG UỐNG NƯỚC MÁY NHIỄM ĐỘC MỖI SÁNG"
        ),
        beats: [
            CaptionBeat(t1: "Thí Nghiệm Khỉ 1998: Chết Ngay Ở Liều Thấp Nhất", t2: "Tháng 05/2000: 3M Bỏ Cuộc — DuPont Tự Xây Nhà Máy Đúc Tiếp C8", t3: "Email luật sư nội bộ: 'Mọi chuyện sắp vỡ lở tung tóe ở Tây Virginia'", gold: false),
            CaptionBeat(t1: "06/03/2001 · Quả Bom 972 Trang Nổ Tại Washington", t2: "139 Bằng Chứng Mật Gửi Thẳng Giám Đốc EPA & Bộ Trưởng Tư Pháp Mỹ", t3: "Phá tan nỗ lực xin tòa ban hành lệnh bịt miệng của DuPont", gold: true)
        ]
    ),
    "act07_p1": SegmentSpec(
        chapterBanner: "HỒI VII · VỤ KIỆN TẬP THỂ 70,000 DÂN & NGHỊCH LÝ PHÁP LÝ",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 85.0,
        imgA: "act06_01_cincinnati_courthouse_law", stampA: "LEACH KIỆN DUPONT (08/2001) // 70,000 NGUYÊN ĐƠN VÙNG SÔNG OHIO",
        imgB: "act04_01_ohio_river_parkersburg", stampB: "6 KHU CẤP NƯỚC BỊ ĐẦU ĐỘC // TÂY VIRGINIA & OHIO (>= 0.05 PPB)",
        module: .riverMap(riverName: "6 Khu Cấp Nước Bị Nhiễm C-8 Dọc Sông Ohio (70,000 Cư Dân)", nodes: [
            ("Lubeck & Hạt Mason, Tây Virginia", "Giếng ngầm cộng đồng nhiễm C-8 hạ lưu nhà máy"),
            ("Little Hocking & Belpre, Bang Ohio", "Khói ống khói + mạch ngầm dưới đáy sông Ohio"),
            ("Tuppers Plains & Pomeroy, Bang Ohio", "Ngưỡng kiện tập thể: nước máy >= 0.05 ppb (50 ppt)")
        ]),
        beats: [
            CaptionBeat(t1: "Tòa Bác Bỏ Yêu Cầu Bịt Miệng Của DuPont", t2: "Tháng 08/2001 · Đơn Kiện Tập Thể Leach Đại Diện 70,000 Người Dân", t3: "Bao trùm 6 khu cấp nước sinh hoạt dọc hai bờ Tây Virginia và Ohio", gold: false),
            CaptionBeat(t1: "Nghịch Lý Tàn Nhẫn Nhất Của Luật Môi Trường", t2: "Giấu Hóa Chất 50 Năm Để Chặn Đứng Mọi Nghiên Cứu Y Học Trên Người", t3: "Năm 2004, Bilott biến quỹ dàn xếp $70M+ thành cuộc khảo sát lịch sử", gold: true)
        ]
    ),
    "act07_p2": SegmentSpec(
        chapterBanner: "HỒI VII · 69,030 ỐNG MÁU: DỰ ÁN Y TẾ C8 LỊCH SỬ",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 175.0,
        imgA: "act07_01_epidemiology_blood_centrifuge", stampA: "DỰ ÁN Y TẾ C8 (2005–2012) // 69,030 NGƯỜI DÂN HIẾN MÁU XÉT NGHIỆM",
        imgB: "act01_01_blood_vials_lab", stampB: "HỘI ĐỒNG KHOA HỌC ĐỘC LẬP // FLETCHER · STEENLAND · SAVITZ",
        module: .serumBars(rows: [
            ("Mức Trung Vị Người Dân Mỹ Toàn Quốc", "4.0 ng/mL PFOA Trong Máu", 0.05, false),
            ("Trung Bình 69,030 Cư Dân Thung Lũng Ohio", "83.0 ng/mL (Gấp 20 Lần Toàn Quốc)", 0.42, true),
            ("Cư Dân Thị Trấn Little Hocking, Ohio", "228.0 ng/mL (Gấp Gần 60 Lần Toàn Quốc!)", 0.98, true)
        ]),
        beats: [
            CaptionBeat(t1: "69,030 Con Người Cùng Xắn Tay Áo Lấy Máu", t2: "80% Dân Số Toàn Vùng Góp Tiền Dàn Xếp Lập Hội Đồng Khoa Học Độc Lập", t3: "Máu người dân Little Hocking mang nồng độ C8 cao gấp gần 60 lần cả nước", gold: true),
            CaptionBeat(t1: "7 Năm Đằng Đẵng Chờ Khoa Học Lên Tiếng", t2: "Án Phạt Kỷ Lục $16.5M Của EPA Chưa Bằng 2 Ngày Doanh Thu Teflon", t3: "Vợ chồng ông Wilbur (2009) và bà Sandra Tennant (2011) qua đời trước ngày thắng kiện", gold: false)
        ]
    ),
    "act07_p3": SegmentSpec(
        chapterBanner: "HỒI VII · 6 CĂN BỆNH & BẢN ÁN 670.7 TRIỆU ĐÔ LA",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 155.0,
        imgA: "act06_01_cincinnati_courthouse_law", stampA: "TÒA LIÊN BANG COLUMBUS (2015–2017) // ĐẦU HÀNG VỚI $670.7 TRIỆU",
        imgB: "act07_01_epidemiology_blood_centrifuge", stampB: "PHÁN QUYẾT HỘI ĐỒNG KHOA HỌC C8 (2012) // XÁC NHẬN 6 BỆNH LÝ NẶNG",
        module: .diseaseMatrix(showVerdicts: true),
        beats: [
            CaptionBeat(t1: "Tháng 10/2012 · Xác Nhận 6 Căn Bệnh Ở Người", t2: "Ung Thư Thận & Tinh Hoàn · Đại Tràng · Tuyến Giáp · Tiền Sản Giật · Mỡ Máu", t3: "3,535 bệnh nhân nộp đơn yêu cầu bồi thường theo thỏa thuận ràng buộc 2005", gold: true),
            CaptionBeat(t1: "Đập Tan Chiến Thuật Câu Giờ 884 Năm", t2: "Bartlett ($1.6M) · Freeman ($5.6M) · Vigneron ($12.5M Phạt Ác Ý)", t3: "Tháng 02/2017: DuPont & Chemours đầu hàng, bồi thường $670.7 triệu", gold: true)
        ]
    ),
    "act08_p1": SegmentSpec(
        chapterBanner: "HỒI VIII · MÀN NGỤY TRANG AXIT BÉO TRONG MÁU NGƯỜI",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 110.0,
        imgA: "act01_03_pfoa_3d_molecule", stampA: "NGỤY TRANG PHÂN TỬ // C8 PFOA GIẢ DẠNG AXIT BÉO CAPRYLIC 8 CARBON",
        imgB: "act04_02_pfos_3d_structure", stampB: "BÁM PROTEIN ALBUMIN HUYẾT THANH // ĐI VÀO GAN, TINH HOÀN & NHAU THAI",
        module: .serumBars(rows: [
            ("Thời Gian Bán Thải Ở Chuột Cống Đực", "Chỉ 2 Đến 4 Ngày (Đào Thải Rất Nhanh)", 0.03, false),
            ("Thời Gian Bán Thải PFOA (C8) Ở Người", "2.3 Đến 3.8 Năm (Lâu Gấp 400 Lần!)", 0.68, true),
            ("Thời Gian Bán Thải PFOS Ở Máu Người", "4.8 Đến Hơn 5.4 Năm Trong Huyết Tương", 0.96, true)
        ]),
        beats: [
            CaptionBeat(t1: "Lưu Lại Trong Người Lâu Gấp 400 Lần Chuột", t2: "2–4 Ngày Ở Chuột Đực So Với 3.8 Đến 5.4 Năm Ở Cơ Thể Người", t3: "Lý do khiến các thí nghiệm đào thải trên loài gặm nhấm đánh lừa giới quản lý", gold: true),
            CaptionBeat(t1: "Đội Lốt Axit Béo Thiết Yếu Tự Nhiên", t2: "Phân Tử C8 Có Kích Thước & Điện Tích Giống Hệt Axit Caprylic 8 Carbon", t3: "Cưỡi lên tàu vận chuyển Albumin huyết thanh đi thẳng vào gan và bào thai", gold: false)
        ]
    ),
    "act08_p2": SegmentSpec(
        chapterBanner: "HỒI VIII · CHIẾC BẪY TÁI HẤP THU OAT4 Ở THẬN NGƯỜI",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 205.0,
        imgA: "act07_01_epidemiology_blood_centrifuge", stampA: "ỐNG LƯỢN GẦN THẬN NGƯỜI // KÊNH VẬN CHUYỂN ANION HỮU CƠ SỐ 4 (OAT4)",
        imgB: "act01_01_blood_vials_lab", stampB: "VÒNG LẶP SINH HỌC KHÉP KÍN // TÁI HẤP THU Ở THẬN & DỊCH MẬT RUỘT NON",
        module: .kidneyLoop(showPlasmaTrial: false),
        beats: [
            CaptionBeat(t1: "Bơm Protein OAT4 Trên Thành Ống Thận", t2: "Chính Quả Thận Của Bạn Bơm Ngược PFAS Từ Nước Tiểu Trả Về Máu", t3: "Tiến hóa để giữ dưỡng chất — nhưng bị đánh lừa giữ chặt chất độc nhân tạo", gold: true),
            CaptionBeat(t1: "Vòng Tuần Hoàn Khép Kín Hàng Thập Kỷ", t2: "Tái Hấp Thu Qua Ống Thận OAT4 + Tái Hấp Thu Dịch Mật Ở Ruột Non", t3: "Và khi C8 bị cấm năm 2016, 1 phân tử biến thành quái vật 15,000 đầu", gold: false)
        ]
    ),
    "act08_p3": SegmentSpec(
        chapterBanner: "HỒI VIII · GEN-X, SÔNG CAPE FEAR & HYDRA 15,000 PHÂN TỬ",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 150.0,
        imgA: "act08_01_cape_fear_river_nc", stampA: "SÔNG CAPE FEAR, BẮC CAROLINA // 37 NĂM XẢ THẢI GEN-X (1980–2017)",
        imgB: "extra02_ptfe_chemical_structure", stampB: "THỐNG KÊ OECD // 12,000 ĐẾN 15,000 HỢP CHẤT PFAS TRONG 200 NGÀNH",
        module: .riverMap(riverName: "Lưu Vực Sông Cape Fear · Trò Đánh Tráo 'Thay Thế Đáng Tiếc'", nodes: [
            ("Nhà Máy Fayetteville Works, NC", "Xả thẳng Gen-X & fluoroether suốt 37 năm (1980–2017)"),
            ("Nhà Máy Nước Đô Thị Wilmington", "250,000 dân uống — công nghệ lọc cũ chặn được 0% Gen-X"),
            ("15,000 Biến Thể PFAS Toàn Cầu", "Giấy gói đồ ăn, mỹ phẩm, áo mưa, chip & phân bón bùn thải")
        ]),
        beats: [
            CaptionBeat(t1: "Sự Thay Thế Đáng Tiếc · Phân Tử Gen-X", t2: "37 Năm Âm Thầm Xả Xuống Dòng Sông Cape Fear Bang Bắc Carolina", t3: "250,000 cư dân Wilmington phơi nhiễm cho tới phát hiện năm 2016–2017", gold: true),
            CaptionBeat(t1: "Từ 12,000 Đến 15,000 Hóa Chất PFAS Ngày Nay", t2: "Túi Bỏng Ngô, Mỹ Phẩm, Quần Áo Chống Thấm, Vi Mạch & Phân Bón Bùn", t3: "Bùn cống đô thị làm phân bón đầu độc hàng loạt trang trại bò sữa Mỹ", gold: false)
        ]
    ),
    "act09_p1": SegmentSpec(
        chapterBanner: "HỒI IX · KHI NƯỚC MƯA VƯỢT QUA RANH GIỚI HÀNH TINH",
        brollFile: "vid08_clean_drinking_water_treatment.mp4", brollOffset: 65.0,
        imgA: "act09_01_antarctica_tibetan_rain_ice", stampA: "NGHIÊN CỨU COUSINS ET AL. (08/2022) // ĐH STOCKHOLM & ETH ZURICH",
        imgB: "act08_01_cape_fear_river_nc", stampB: "CHU TRÌNH BỤI SÓNG ĐẠI DƯƠNG // MÂY MƯA KHÍ QUYỂN TOÀN CẦU",
        module: .schematic(title: "Tháng 08/2022 · Nước Mưa Toàn Cầu Vượt Ngưỡng An Toàn", steps: [
            ("Lớp Màng Bề Mặt Đại Dương", "Sóng biển vỡ tung bắn hàng nghìn tỷ hạt sương PFAS lên trời"),
            ("Từ Tây Tạng Tới Châu Nam Cực", "Mọi mẫu mưa & tuyết hoang sơ nhất đều vượt khuyến cáo của EPA"),
            ("Vượt Ranh Giới Hành Tinh Mới", "Vòng tuần hoàn nước Trái Đất đã bão hòa thực thể nhân tạo bất tử")
        ]),
        beats: [
            CaptionBeat(t1: "Tháng 08/2022 · ĐH Stockholm & ETH Zurich", t2: "Sóng Biển Bắn Ngược Phân Tử PFAS Lên Các Đám Mây Toàn Cầu", t3: "Ngay cả nước mưa rơi trên băng Nam Cực và Tây Tạng cũng vượt ngưỡng an toàn", gold: true),
            CaptionBeat(t1: "Chính Thức Vượt Vạch Đỏ Ranh Giới Hành Tinh", t2: "Các Thực Thể Nhân Tạo Mới Làm Bão Hòa Chu Trình Nước Trái Đất", t3: "Nhanh hơn bất kỳ quá trình lắng đọng địa chất tự nhiên nào", gold: false)
        ]
    ),
    "act09_p2": SegmentSpec(
        chapterBanner: "HỒI IX · 4 TỶ USD LỢI NHUẬN VS. 17.5 NGHÌN TỶ USD THIỆT HẠI",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 215.0,
        imgA: "act06_02_archival_document_boxes", stampA: "KIỂM TOÁN KINH TẾ CHEMSEC (05/2023) // 12 TẬP ĐOÀN PFAS LỚN NHẤT",
        imgB: "act09_01_antarctica_tibetan_rain_ice", stampB: "FOREVER POLLUTION PROJECT // HƠN 23,000 ĐIỂM NHIỄM ĐỘC TẠI CHÂU ÂU",
        module: .planetaryScale(showEPALimit: false),
        beats: [
            CaptionBeat(t1: "$4 Tỷ Lợi Nhuận vs. $17.5 Nghìn Tỷ Chi Phí", t2: "Kiểm Toán ChemSec 2023 Trên 12 Đế Chế Sản Xuất PFAS Toàn Cầu", t3: "Cứ $1 lợi nhuận tư nhân để lại $4,375 hóa đơn y tế & lọc nước cho nhân loại", gold: true),
            CaptionBeat(t1: "Hơn 23,000 Điểm Nóng Ô Nhiễm Khắp Châu Âu", t2: "Tiêu Tốn 52 Đến 84 Tỷ Euro Ngân Sách Y Tế & Nước Sạch Mỗi Năm", t3: "Khoản nợ công khổng lồ đội lốt sự tiện lợi chống dính giá rẻ", gold: false)
        ]
    ),
    "act09_p3": SegmentSpec(
        chapterBanner: "HỒI IX · THÁNG 04/2024: QUY CHUẨN QUỐC GIA 4.0 PHẦN NGHÌN TỶ",
        brollFile: "vid08_clean_drinking_water_treatment.mp4", brollOffset: 115.0,
        imgA: "extra05_epa_washington_hq", stampA: "LUẬT NƯỚC UỐNG U.S. EPA (10/04/2024) // TRẦN BẮT BUỘC 4.0 PPT",
        imgB: "act10_01_activated_carbon_water_plant", stampB: "ÁN PHẠT NƯỚC SẠCH // 3M ($10.3B–$12.5B) & DUPONT/CHEMOURS ($1.185B)",
        module: .planetaryScale(showEPALimit: true),
        beats: [
            CaptionBeat(t1: "Hơn 13 Tỷ USD Bồi Thường Nước Sạch · 3M Rút Lui", t2: "Châu Âu Đề Xuất Cấm Đồng Loạt 10,000+ Chất PFAS Như Một Nhóm Chung", t3: "Đóng sập cánh cửa lách luật bằng trò thay thế phân tử mạch ngắn", gold: false),
            CaptionBeat(t1: "10/04/2024 · Giới Hạn 4.0 Phần Nghìn Tỷ (ppt)", t2: "4 Giọt Nước Giữa 20 Bể Bơi Olympic — Khắt Khe Hơn 250 Lần Mốc 1984", t3: "Mục tiêu sức khỏe lý tưởng: 0.0 ppt cho hơn 100 triệu người dân Mỹ", gold: true)
        ]
    ),
    "act10_p1": SegmentSpec(
        chapterBanner: "HỒI X · RÚT HÓA CHẤT VĨNH CỬU KHỎI MÁU NGƯỜI",
        brollFile: "vid07_medical_blood_laboratory_research.mp4", brollOffset: 135.0,
        imgA: "act01_01_blood_vials_lab", stampA: "TẬP SAN Y KHOA JAMA (04/2022) // THỬ NGHIỆM 285 LÍNH CỨU HỎA ÚC",
        imgB: "act03_03_afff_foam_airport_test", stampB: "BS. ROBIN GASIOROWSKI // HIẾN HUYẾT TƯƠNG 6 TUẦN/LẦN (-30% PFAS)",
        module: .kidneyLoop(showPlasmaTrial: true),
        beats: [
            CaptionBeat(t1: "Thử Nghiệm Lâm Sàng Lính Cứu Hỏa Úc (2022)", t2: "Theo Dõi 285 Lính Cứu Hỏa Phơi Nhiễm Bọt AFFF Suốt 12 Tháng", t3: "Hiến tách huyết tương 6 tuần/lần kéo giảm gần 30% nồng độ PFAS trong máu", gold: true),
            CaptionBeat(t1: "Nghịch Lý Y Đức & Giải Pháp Chặn Đường Ruột", t2: "Lọc Bỏ Huyết Tương Trị Liệu + Nhựa Gắn Axit Mật & Chất Xơ Hòa Tan", t3: "Chặn đứng vòng tái hấp thu dịch mật trước khi ruột non đưa chất độc về máu", gold: false)
        ]
    ),
    "act10_p2": SegmentSpec(
        chapterBanner: "HỒI X · THẨM THẤU NGƯỢC RO & NGHỊCH LÝ BÃI RÁC",
        brollFile: "vid05_industrial_river_pollution_epa.mp4", brollOffset: 70.0,
        imgA: "act10_01_activated_carbon_water_plant", stampA: "RÀO CẢN LỌC NƯỚC // THAN HOẠT TÍNH · TRAO ĐỔI ION · MÀNG LỌC RO",
        imgB: "extra05_epa_washington_hq", stampB: "NGHỊCH LÝ LÕI LỌC THẢI // TÁCH RỜI CHƯA PHẢI LÀ TIÊU DIỆT PHÂN TỬ",
        module: .thresholdCurve(title: "Hiệu Suất Tách PFAS Khỏi Nước Uống (Mạch Dài & Mạch Ngắn)", thresholdLabel: "Lưu Ý Vật Lý: Đun Sôi Nước Làm Cô Đặc Thêm PFAS!", items: [
            ("Than Hoạt Tính Dạng Hạt GAC (Tốt Mạch Dài / Gen-X Dễ Lọt)", 0.68, false),
            ("Hạt Nhựa Trao Đổi Ion Tích Điện Dương (Ion-Exchange)", 0.88, false),
            ("Màng Thẩm Thấu Ngược Áp Suất Cao RO (Chặn 95% – 99%+ PFAS)", 0.98, true)
        ]),
        beats: [
            CaptionBeat(t1: "Tuyệt Đối Không Đun Sôi Nước Để Khử PFAS", t2: "Than Hoạt Tính GAC · Nhựa Trao Đổi Ion · Thẩm Thấu Ngược RO (99%)", t3: "Ép nước đi qua màng bán thấm siêu khít chặn đứng các chuỗi C–F", gold: false),
            CaptionBeat(t1: "Giữ Lại Trên Lõi Lọc Chưa Làm Phân Tử Chết Đi", t2: "Vứt Ra Bãi Rác Sẽ Ngấm Lại Sông · Đốt Nhiệt Thấp Sẽ Phun Khí Độc HF", t3: "Các nhà hóa học buộc phải tìm ra gót chân Achilles để đập vỡ liên kết C–F", gold: true)
        ]
    ),
    "act10_p3": SegmentSpec(
        chapterBanner: "HỒI X · ĐẬP VỠ 'VĨNH CỬU' (DMSO + NaOH & NƯỚC SIÊU TỚI HẠN)",
        brollFile: "vid01_1950s_chemical_industry_dupont.mp4", brollOffset: 115.0,
        imgA: "act01_02_korean_war_medics_1950", stampA: "TỪ ỐNG MÁU SẠCH NĂM 1950 ĐẾN ĐỘT PHÁ TẠP CHÍ SCIENCE 2022",
        imgB: "act04_02_pfos_3d_structure", stampB: "TRANG & DICHTEL (SCIENCE, 08/2022) // CHẶT ĐẦU PHÂN TỬ Ở 80–120°C",
        module: .bondEnergy(showDecarb: true),
        beats: [
            CaptionBeat(t1: "18/08/2022 · Đột Phá Của Trang & Dichtel (Science)", t2: "Phản Ứng 'Chặt Đầu Phân Tử' Ở 80–120°C Bằng Dung Môi DMSO + Xút NaOH", t3: "Bẻ gãy đầu axit khiến đuôi C–F sụp đổ domino thành muối khoáng F⁻ vô hại", gold: true),
            CaptionBeat(t1: "Oxy Hóa Nước Siêu Tới Hạn (>374°C, 218 atm)", t2: "Nghiền Nát 99.99% Các Nhánh Sulfonate Cứng Đầu Như PFOS Trong Vài Giây", t3: "Trả hóa chất bất tử trở về muối khoáng tự nhiên, nước và khí CO₂", gold: false),
            CaptionBeat(t1: "Ngay Cả 'Vĩnh Cửu' Cũng Không Có Lời Cuối Cùng", t2: "Từ Chiếc Bình Thép Cưa Đôi Năm 1938 Tới Huyết Quản Toàn Nhân Loại", t3: "Lucidome · Phim Tài Liệu Khoa Học Điều Tra", gold: true)
        ]
    )
]

let rgbSpace = CGColorSpaceCreateDeviceRGB()
let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue

func buildPreCachedBaseCanvas() -> CGImage {
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: rgbSpace, bitmapInfo: bitmapInfo)!
    let gradColors = [cgColor(34, 28, 22, 1.0), cgColor(19, 16, 13, 1.0), cgColor(10, 9, 8, 1.0)] as CFArray
    let locs: [CGFloat] = [0.0, 0.62, 1.0]
    let grad = CGGradient(colorsSpace: rgbSpace, colors: gradColors, locations: locs)!
    let c = CGPoint(x: CGFloat(W) * 0.5, y: CGFloat(H) * 0.54)
    ctx.drawRadialGradient(grad, startCenter: c, startRadius: 0, endCenter: c, endRadius: 1120, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

    ctx.setStrokeColor(cgColor(242, 239, 233, 0.038))
    ctx.setLineWidth(1.0)
    var gx: CGFloat = 0
    while gx < CGFloat(W) {
        ctx.move(to: CGPoint(x: gx, y: 0))
        ctx.addLine(to: CGPoint(x: gx, y: CGFloat(H)))
        gx += 48.0
    }
    var gy: CGFloat = 0
    while gy < CGFloat(H) {
        ctx.move(to: CGPoint(x: 0, y: gy))
        ctx.addLine(to: CGPoint(x: CGFloat(W), y: gy))
        gy += 48.0
    }
    ctx.strokePath()
    return ctx.makeImage()!
}

func drawText(
    _ ctx: CGContext, _ text: String, x: CGFloat, y: CGFloat, size: CGFloat,
    weight: NSFont.Weight = .medium, color: NSColor = colIvory, alpha: CGFloat = 1.0,
    mono: Bool = false, alignRight: Bool = false
) {
    if alpha <= 0.01 { return }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let font = mono ? NSFont.monospacedSystemFont(ofSize: size, weight: weight) : NSFont.systemFont(ofSize: size, weight: weight)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(calibratedWhite: 0.0, alpha: 0.65 * alpha)
    shadow.shadowBlurRadius = 6.0
    shadow.shadowOffset = NSSize(width: 0, height: -2)
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color.withAlphaComponent(color.alphaComponent * alpha),
        .shadow: shadow
    ]
    let attrStr = NSAttributedString(string: text, attributes: attrs)
    let sz = attrStr.size()
    attrStr.draw(at: NSPoint(x: alignRight ? (x - sz.width) : x, y: y))
    NSGraphicsContext.restoreGraphicsState()
}

func buildPreCachedVignette() -> CGImage {
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: rgbSpace, bitmapInfo: bitmapInfo)!
    let vigColors = [cgColor(0, 0, 0, 0.0), cgColor(0, 0, 0, 0.48)] as CFArray
    let locs: [CGFloat] = [0.52, 1.0]
    let grad = CGGradient(colorsSpace: rgbSpace, colors: vigColors, locations: locs)!
    let c = CGPoint(x: CGFloat(W) * 0.5, y: CGFloat(H) * 0.5)
    ctx.drawRadialGradient(grad, startCenter: c, startRadius: 300, endCenter: c, endRadius: 1120, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    drawText(ctx, "Lu · LUCIDOME TƯ LIỆU", x: 1852, y: 36, size: 15, weight: .semibold, color: colIvory, alpha: 0.34, alignRight: true)
    return ctx.makeImage()!
}

var imageCache: [String: CGImage] = [:]
func loadPreScaledImage(_ slug: String) -> CGImage? {
    if let hit = imageCache[slug] { return hit }
    let fm = FileManager.default
    guard let files = try? fm.contentsOfDirectory(atPath: imgDir),
          let match = files.first(where: { $0.hasPrefix(slug) }),
          let nsImg = NSImage(contentsOfFile: "\(imgDir)/\(match)") else { return nil }
    var rect = CGRect(origin: .zero, size: nsImg.size)
    guard let raw = nsImg.cgImage(forProposedRect: &rect, context: nil, hints: nil) else { return nil }

    let maxDim: CGFloat = 1100.0
    let rw = CGFloat(raw.width), rh = CGFloat(raw.height)
    if max(rw, rh) <= maxDim {
        imageCache[slug] = raw
        return raw
    }
    let sc = maxDim / max(rw, rh)
    let nw = Int(rw * sc), nh = Int(rh * sc)
    guard let c = CGContext(data: nil, width: nw, height: nh, bitsPerComponent: 8, bytesPerRow: nw * 4, space: rgbSpace, bitmapInfo: bitmapInfo) else {
        imageCache[slug] = raw
        return raw
    }
    c.interpolationQuality = .high
    c.draw(raw, in: CGRect(x: 0, y: 0, width: nw, height: nh))
    let scaled = c.makeImage() ?? raw
    imageCache[slug] = scaled
    return scaled
}

class LoopingBRoll {
    let asset: AVURLAsset
    let startOffset: Double
    var reader: AVAssetReader?
    var output: AVAssetReaderTrackOutput?
    var lastFrame: CGImage?

    init?(filename: String, startOffset: Double) {
        let path = "\(vidDir)/\(filename)"
        guard FileManager.default.fileExists(atPath: path) else { return nil }
        self.asset = AVURLAsset(url: URL(fileURLWithPath: path))
        self.startOffset = startOffset
        openReader(at: startOffset)
    }

    func openReader(at sec: Double) {
        guard let track = asset.tracks(withMediaType: .video).first,
              let r = try? AVAssetReader(asset: asset) else { return }
        let dur = CMTimeGetSeconds(asset.duration)
        let safeStart = (dur > sec + 8.0) ? sec : min(max(0.0, dur * 0.25), max(0.0, dur - 10.0))
        r.timeRange = CMTimeRange(start: CMTime(seconds: safeStart, preferredTimescale: 600), duration: CMTime(seconds: max(10.0, dur - safeStart - 3.0), preferredTimescale: 600))
        let settings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: 960,
            kCVPixelBufferHeightKey as String: 540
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
            CVPixelBufferLockBaseAddress(pb, .readOnly)
            let pw = CVPixelBufferGetWidth(pb), ph = CVPixelBufferGetHeight(pb)
            if let base = CVPixelBufferGetBaseAddress(pb),
               let c = CGContext(data: base, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pb), space: rgbSpace, bitmapInfo: bitmapInfo),
               let cg = c.makeImage() {
                lastFrame = cg
            }
            CVPixelBufferUnlockBaseAddress(pb, .readOnly)
            return lastFrame
        } else {
            openReader(at: startOffset)
            return lastFrame
        }
    }
}

func drawImageAspectFill(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0, alpha: CGFloat = 1.0, desaturateOverlay: Bool = false) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.setAlpha(alpha)
    ctx.addRect(rect)
    ctx.clip()
    let iw = CGFloat(img.width), ih = CGFloat(img.height)
    let sc = max(rect.width / iw, rect.height / ih) * zoom
    let dw = iw * sc, dh = ih * sc
    ctx.draw(img, in: CGRect(x: rect.midX - dw * 0.5, y: rect.midY - dh * 0.5, width: dw, height: dh))
    if desaturateOverlay {
        ctx.setBlendMode(.color)
        ctx.setFillColor(cgColor(36, 30, 24, 0.72))
        ctx.fill(rect)
    }
    ctx.restoreGState()
}

func drawImageAspectFit(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0, alpha: CGFloat = 1.0) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.setAlpha(alpha)
    let iw = CGFloat(img.width), ih = CGFloat(img.height)
    let sc = min(rect.width / iw, rect.height / ih) * zoom
    let dw = iw * sc, dh = ih * sc
    ctx.draw(img, in: CGRect(x: rect.midX - dw * 0.5, y: rect.midY - dh * 0.5, width: dw, height: dh))
    ctx.restoreGState()
}

func drawArchivalCard(_ ctx: CGContext, image: CGImage?, center: CGPoint, size: CGSize, angleDeg: CGFloat, zoom: CGFloat, alpha: CGFloat, stamp: String) {
    if alpha <= 0.01 { return }
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    ctx.rotate(by: angleDeg * .pi / 180.0)
    let outer = CGRect(x: -size.width * 0.5, y: -size.height * 0.5, width: size.width, height: size.height)
    let pad: CGFloat = 14.0, botPad: CGFloat = 38.0
    let inner = CGRect(x: outer.minX + pad, y: outer.minY + botPad, width: outer.width - pad * 2, height: outer.height - pad - botPad)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 24, color: cgColor(0, 0, 0, 0.70 * alpha))
    ctx.setFillColor(cgColor(240, 236, 226, alpha))
    ctx.fill(outer)
    ctx.restoreGState()

    if let img = image {
        drawImageAspectFill(ctx, img, in: inner, zoom: zoom, alpha: alpha)
        ctx.setStrokeColor(cgColor(40, 35, 28, 0.25 * alpha))
        ctx.setLineWidth(1.0)
        ctx.stroke(inner)
    }
    drawText(ctx, stamp, x: outer.minX + pad, y: outer.minY + 11, size: 12.0, weight: .medium, color: nsColor(65, 58, 48), alpha: alpha * 0.88, mono: true)
    ctx.restoreGState()
}

func drawBienacCaption(_ ctx: CGContext, beat: CaptionBeat, x: CGFloat, y: CGFloat, alpha: CGFloat) {
    if alpha <= 0.01 { return }
    let slide = (1.0 - alpha) * 14.0
    ctx.saveGState()
    ctx.setFillColor(cgColor(229, 201, 123, 0.85 * alpha))
    ctx.fill(CGRect(x: x - 18, y: y - 54 - slide, width: 3.0, height: 96.0))
    ctx.restoreGState()

    drawText(ctx, beat.t1, x: x, y: y - slide, size: 35, weight: .semibold, color: beat.gold ? colGold : colIvory, alpha: alpha)
    drawText(ctx, beat.t2, x: x, y: y - 34 - slide, size: 21.5, weight: .regular, color: colWarmGray, alpha: alpha)
    drawText(ctx, beat.t3, x: x, y: y - 61 - slide, size: 18.0, weight: .regular, color: colSlate, alpha: alpha)
}

func formatMMSS(_ sec: Double) -> String {
    let s = max(0, Int(sec))
    return String(format: "%02d:%02d", s / 60, s % 60)
}

func drawModule(_ ctx: CGContext, module: VisualModule, segProgress: CGFloat, localSec: CGFloat) {
    let mp = smoothStep(0.03, 0.16, segProgress)
    let rx: CGFloat = 965

    switch module {
    case let .chromatogram(title, peakLabel, subLabel):
        drawText(ctx, title, x: rx, y: 810, size: 20.5, weight: .semibold, color: colWarmGray, alpha: mp)
        let gy: CGFloat = 490, gw: CGFloat = 820
        ctx.setStrokeColor(cgColor(242, 239, 233, 0.24 * mp))
        ctx.setLineWidth(1.5)
        ctx.move(to: CGPoint(x: rx, y: gy))
        ctx.addLine(to: CGPoint(x: rx + gw, y: gy))
        ctx.strokePath()

        let traceP = smoothStep(1.2, 8.5, localSec)
        ctx.setStrokeColor(cgColor(217, 83, 79, 0.95 * mp))
        ctx.setLineWidth(3.2)
        ctx.beginPath()
        let steps = max(2, Int(150.0 * traceP))
        for s in 0...steps {
            let u = CGFloat(s) / 150.0
            let px = rx + u * gw
            let d = (u - 0.65) * 23.0
            let spike = exp(-d * d) * 245.0
            let wob = sin(u * 44.0 + localSec * 0.6) * 3.5
            let py = gy + 10.0 + max(0, wob) + spike
            if s == 0 { ctx.move(to: CGPoint(x: px, y: py)) } else { ctx.addLine(to: CGPoint(x: px, y: py)) }
        }
        ctx.strokePath()
        if localSec > 6.5 {
            let la = smoothStep(6.5, 8.5, localSec)
            drawText(ctx, peakLabel, x: rx + 260, y: gy + 282, size: 22, weight: .bold, color: colGold, alpha: la)
            drawText(ctx, subLabel, x: rx + 260, y: gy + 254, size: 17.5, weight: .regular, color: colIvory, alpha: la)
        }

    case let .serumBars(rows):
        for (i, row) in rows.enumerated() {
            let trig = 1.0 + CGFloat(i) * 3.2
            let rp = smoothStep(trig, trig + 2.4, localSec)
            let by = 745 - CGFloat(i) * 125
            drawText(ctx, row.0, x: rx, y: by + 38, size: 21.5, weight: .medium, color: colIvory, alpha: rp)
            ctx.setFillColor(row.3 ? cgColor(217, 83, 79, 0.88 * rp) : cgColor(74, 222, 128, 0.90 * rp))
            ctx.fill(CGRect(x: rx, y: by + 8, width: max(12.0, 760.0 * row.2 * rp), height: 20))
            drawText(ctx, row.1, x: rx, y: by - 20, size: 18.0, weight: .semibold, color: row.3 ? colCrimson : colFluorine, alpha: rp, mono: true)
        }

    case let .bondEnergy(showDecarb):
        if let mol = loadPreScaledImage("act04_02_pfos_3d_structure") {
            drawImageAspectFit(ctx, mol, in: CGRect(x: rx + 30, y: 650, width: 560, height: 215), zoom: 1.0 + sin(localSec * 0.4) * 0.02, alpha: mp)
        }
        let ep = smoothStep(2.0, 5.5, localSec)
        if showDecarb {
            drawText(ctx, "Chuỗi Phản Ứng Phân Hủy Ở 80°C – 120°C Bằng DMSO + NaOH", x: rx, y: 590, size: 21.5, weight: .semibold, color: colGold, alpha: ep)
            let stages = [
                ("Bước 1: Đun ấm PFOA / Gen-X trong dung môi DMSO + xút NaOH", colIvory),
                ("Bước 2: Chặt đứt nhóm đầu axit carboxylic (-COO⁻)", colGold),
                ("Bước 3: Sụp đổ Domino → Ion khoáng Fluoride (F⁻) an toàn", colFluorine)
            ]
            for (i, st) in stages.enumerated() {
                let sa = smoothStep(3.0 + CGFloat(i) * 3.0, 5.0 + CGFloat(i) * 3.0, localSec)
                let sy = 535 - CGFloat(i) * 58
                ctx.setFillColor(cgColor(74, 222, 128, 0.16 * sa))
                ctx.fill(CGRect(x: rx, y: sy - 10, width: 810, height: 42))
                drawText(ctx, st.0, x: rx + 14, y: sy, size: 18.0, weight: .medium, color: st.1, alpha: sa)
            }
        } else {
            drawText(ctx, "Năng Lượng Phân Ly Liên Kết Đơn Cộng Hóa Trị", x: rx, y: 590, size: 21.5, weight: .semibold, color: colGold, alpha: ep)
            let bonds: [(String, CGFloat, NSColor, CGColor)] = [
                ("C – C   347 kJ/mol  (Mạch Carbon Thông Thường)", 0.63, colWarmGray, cgColor(150, 145, 136, 0.78 * ep)),
                ("C – H   413 kJ/mol  (Liên Kết Hydrocarbon)", 0.76, colIvory, cgColor(215, 210, 200, 0.85 * ep)),
                ("C – F   544 kJ/mol  (Bền Vững Nhất Hóa Học Hữu Cơ)", 1.00, colFluorine, cgColor(74, 222, 128, 0.94 * ep))
            ]
            for (i, b) in bonds.enumerated() {
                let ry = 535 - CGFloat(i) * 56
                ctx.setFillColor(b.3)
                ctx.fill(CGRect(x: rx, y: ry, width: 720 * b.1 * ep, height: 15))
                drawText(ctx, b.0, x: rx, y: ry + 20, size: 17.5, weight: .medium, color: b.2, alpha: ep)
            }
        }

    case let .schematic(title, steps):
        drawText(ctx, title, x: rx, y: 815, size: 22.0, weight: .semibold, color: colGold, alpha: mp)
        for (i, st) in steps.enumerated() {
            let trig = 1.2 + CGFloat(i) * 3.5
            let sp = smoothStep(trig, trig + 2.0, localSec)
            let sy = 710 - CGFloat(i) * 125
            ctx.setStrokeColor(cgColor(229, 201, 123, 0.42 * sp))
            ctx.setFillColor(cgColor(28, 24, 19, 0.78 * sp))
            let box = CGRect(x: rx, y: sy, width: 815, height: 94)
            ctx.fill(box)
            ctx.setLineWidth(1.4)
            ctx.stroke(box)
            drawText(ctx, st.0, x: rx + 20, y: sy + 52, size: 20.5, weight: .semibold, color: colIvory, alpha: sp)
            drawText(ctx, st.1, x: rx + 20, y: sy + 20, size: 17.0, weight: .regular, color: colWarmGray, alpha: sp)
        }

    case let .thresholdCurve(title, thresholdLabel, items):
        drawText(ctx, title, x: rx, y: 815, size: 22.0, weight: .semibold, color: colGold, alpha: mp)
        drawText(ctx, thresholdLabel, x: rx, y: 782, size: 17.5, weight: .semibold, color: colCrimson, alpha: mp)
        for (i, it) in items.enumerated() {
            let trig = 1.5 + CGFloat(i) * 3.4
            let ip = smoothStep(trig, trig + 2.2, localSec)
            let iy = 675 - CGFloat(i) * 115
            drawText(ctx, it.0, x: rx, y: iy + 32, size: 19.0, weight: .medium, color: colIvory, alpha: ip)
            ctx.setFillColor(it.2 ? cgColor(217, 83, 79, 0.88 * ip) : cgColor(229, 201, 123, 0.82 * ip))
            ctx.fill(CGRect(x: rx, y: iy + 4, width: 760 * it.1 * ip, height: 18))
        }

    case let .memoCard(header, subject, line1A, line1B, line2A, line2B, footer):
        ctx.saveGState()
        let docRect = CGRect(x: rx - 10, y: 390, width: 850, height: 465)
        ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: cgColor(0, 0, 0, 0.72 * mp))
        ctx.setFillColor(cgColor(238, 231, 213, mp))
        ctx.fill(docRect)
        ctx.restoreGState()

        let mx = rx + 16
        drawText(ctx, header, x: mx, y: 812, size: 15.5, weight: .bold, color: nsColor(145, 32, 32), alpha: mp)
        drawText(ctx, subject, x: mx, y: 782, size: 14.5, weight: .semibold, color: nsColor(45, 40, 35), alpha: mp)

        let h1 = smoothStep(2.5, 5.5, localSec)
        if h1 > 0 {
            ctx.setFillColor(cgColor(217, 83, 79, 0.28 * h1))
            ctx.fill(CGRect(x: mx - 6, y: 672, width: 795 * h1, height: 64))
        }
        drawText(ctx, line1A, x: mx, y: 710, size: 15.5, weight: .bold, color: nsColor(28, 25, 22), alpha: mp)
        drawText(ctx, line1B, x: mx, y: 684, size: 15.0, weight: .medium, color: nsColor(40, 36, 30), alpha: mp)

        let h2 = smoothStep(7.5, 11.0, localSec)
        if h2 > 0 {
            ctx.setFillColor(cgColor(229, 175, 55, 0.36 * h2))
            ctx.fill(CGRect(x: mx - 6, y: 552, width: 795 * h2, height: 64))
        }
        drawText(ctx, line2A, x: mx, y: 590, size: 15.5, weight: .bold, color: nsColor(28, 25, 22), alpha: mp)
        drawText(ctx, line2B, x: mx, y: 564, size: 15.0, weight: .medium, color: nsColor(40, 36, 30), alpha: mp)
        drawText(ctx, footer, x: mx, y: 435, size: 14.5, weight: .bold, color: nsColor(145, 30, 30), alpha: smoothStep(11.0, 13.5, localSec))

    case let .riverMap(riverName, nodes):
        drawText(ctx, riverName, x: rx, y: 825, size: 21.5, weight: .semibold, color: colGold, alpha: mp)
        let pts = [
            CGPoint(x: rx + 760, y: 765),
            CGPoint(x: rx + 530, y: 685),
            CGPoint(x: rx + 310, y: 575),
            CGPoint(x: rx + 90,  y: 465)
        ]
        ctx.saveGState()
        ctx.setStrokeColor(cgColor(242, 239, 233, 0.45 * mp))
        ctx.setLineWidth(11.0)
        ctx.setLineCap(.round)
        ctx.beginPath()
        for (i, p) in pts.enumerated() { if i == 0 { ctx.move(to: p) } else { ctx.addLine(to: p) } }
        ctx.strokePath()

        let plume = smoothStep(1.5, 9.0, localSec)
        ctx.setStrokeColor(cgColor(217, 83, 79, 0.88 * mp))
        ctx.setLineWidth(6.5)
        ctx.beginPath()
        ctx.move(to: pts[0])
        for i in 1..<pts.count {
            let segT = max(0.0, min(1.0, plume * CGFloat(pts.count - 1) - CGFloat(i - 1)))
            if segT > 0 {
                let nx = pts[i - 1].x + (pts[i].x - pts[i - 1].x) * segT
                let ny = pts[i - 1].y + (pts[i].y - pts[i - 1].y) * segT
                ctx.addLine(to: CGPoint(x: nx, y: ny))
            }
        }
        ctx.strokePath()
        ctx.restoreGState()

        for (i, nd) in nodes.prefix(3).enumerated() {
            let na = smoothStep(1.5 + CGFloat(i) * 2.8, 3.2 + CGFloat(i) * 2.8, localSec)
            let pt = pts[i + 1]
            ctx.setFillColor(cgColor(229, 201, 123, na))
            ctx.fillEllipse(in: CGRect(x: pt.x - 7, y: pt.y - 7, width: 14, height: 14))
            drawText(ctx, nd.0, x: pt.x + 18, y: pt.y + 6, size: 20.0, weight: .semibold, color: colGold, alpha: na)
            drawText(ctx, nd.1, x: pt.x + 18, y: pt.y - 17, size: 16.5, weight: .regular, color: colIvory, alpha: na)
        }

    case let .diseaseMatrix(showVerdicts):
        drawText(ctx, "Phán Quyết Hội Đồng Khoa Học C8 (69,030 Người · 6 Căn Bệnh Xác Nhận)", x: rx, y: 825, size: 20.5, weight: .semibold, color: colGold, alpha: mp)
        let diseases = [
            "1. Ung Thư Thận (Kidney Cancer)  [XÁC NHẬN LIÊN HỆ]",
            "2. Ung Thư Tinh Hoàn (Testicular Cancer)  [XÁC NHẬN LIÊN HỆ]",
            "3. Viêm Loét Đại Tràng (Ulcerative Colitis)  [XÁC NHẬN LIÊN HỆ]",
            "4. Bệnh Lý Tuyến Giáp (Thyroid Disease)  [XÁC NHẬN LIÊN HỆ]",
            "5. Tiền Sản Giật & Tăng Huyết Áp Thai Kỳ (Preeclampsia)",
            "6. Rối Loạn Mỡ Máu Cao (Hypercholesterolemia)"
        ]
        for (i, d) in diseases.enumerated() {
            let da = smoothStep(0.8 + CGFloat(i) * 1.3, 2.0 + CGFloat(i) * 1.3, localSec)
            let dy = 768 - CGFloat(i) * 46
            ctx.setFillColor(cgColor(217, 83, 79, 0.20 * da))
            ctx.fill(CGRect(x: rx, y: dy - 8, width: 810, height: 36))
            drawText(ctx, d, x: rx + 14, y: dy, size: 17.5, weight: .medium, color: colIvory, alpha: da)
        }
        if showVerdicts {
            let va = smoothStep(10.0, 13.0, localSec)
            drawText(ctx, "THÁNG 02/2017 ĐẦU HÀNG: BỒI THƯỜNG $670.7 TRIỆU CHO 3,535 NẠN NHÂN", x: rx, y: 445, size: 18.0, weight: .bold, color: colGold, alpha: va)
        }

    case let .kidneyLoop(showPlasmaTrial):
        if showPlasmaTrial {
            drawText(ctx, "Thử Nghiệm Lâm Sàng Lính Cứu Hỏa Úc Năm 2022 (Tập San JAMA)", x: rx, y: 815, size: 21.0, weight: .semibold, color: colGold, alpha: mp)
            let arms: [(String, String, CGFloat, CGColor)] = [
                ("Nhóm Đối Chứng (Chỉ Theo Dõi)", "0% Thay Đổi Nồng Độ PFAS", 0.05, cgColor(150, 145, 136, 0.8 * mp)),
                ("Hiến Máu Toàn Phần (12 Tuần / Lần)", "Giảm ~10% PFOS Trong Máu", 0.34, cgColor(229, 201, 123, 0.88 * mp)),
                ("Hiến Tách Huyết Tương (6 Tuần / Lần · 1 Năm)", "Giảm Tới ~30% PFAS Trong Máu!", 0.94, cgColor(74, 222, 128, 0.92 * mp))
            ]
            for (i, a) in arms.enumerated() {
                let ap = smoothStep(1.5 + CGFloat(i) * 3.0, 3.8 + CGFloat(i) * 3.0, localSec)
                let ay = 710 - CGFloat(i) * 115
                drawText(ctx, a.0, x: rx, y: ay + 34, size: 19.5, weight: .medium, color: colIvory, alpha: ap)
                ctx.setFillColor(a.3)
                ctx.fill(CGRect(x: rx, y: ay + 6, width: 740 * a.2 * ap, height: 18))
                drawText(ctx, a.1, x: rx, y: ay - 19, size: 17.5, weight: .semibold, color: colFluorine, alpha: ap)
            }
        } else {
            drawText(ctx, "Vì Sao Cơ Thể Người Giam Giữ PFAS Nhiều Năm: Bẫy Thận OAT4", x: rx, y: 815, size: 21.0, weight: .semibold, color: colGold, alpha: mp)
            let loopBox = CGRect(x: rx + 30, y: 470, width: 750, height: 290)
            ctx.setStrokeColor(cgColor(229, 201, 123, 0.45 * mp))
            ctx.setLineWidth(2.5)
            ctx.stroke(loopBox)
            drawText(ctx, "MẠCH MÁU (Bám Chặt Trên Tàu Vận Chuyển Albumin Huyết Thanh)", x: rx + 60, y: 715, size: 18.5, weight: .semibold, color: colIvory, alpha: mp)
            drawText(ctx, "↓  Lọc Qua Cầu Thận Đi Vào Dòng Nước Tiểu Thô Ở Ống Lượn Gần", x: rx + 60, y: 650, size: 17.5, weight: .regular, color: colWarmGray, alpha: smoothStep(2.0, 4.0, localSec))
            drawText(ctx, "↺  Bơm Protein OAT4 Tưởng Nhầm PFOA Là Axit Béo Quý Của Cơ Thể", x: rx + 60, y: 580, size: 18.5, weight: .bold, color: colCrimson, alpha: smoothStep(4.5, 7.0, localSec))
            drawText(ctx, "↑  Chủ Động Bơm Ngược Từ Nước Tiểu Trả Thẳng Về Mạch Máu!", x: rx + 60, y: 515, size: 18.5, weight: .semibold, color: colGold, alpha: smoothStep(7.5, 10.0, localSec))
        }

    case let .planetaryScale(showEPALimit):
        let cp = smoothStep(1.2, 5.5, localSec)
        let baseLine: CGFloat = 450
        ctx.setFillColor(cgColor(229, 201, 123, 0.95 * cp))
        ctx.fill(CGRect(x: rx + 20, y: baseLine, width: 140, height: 6))
        drawText(ctx, "$4 Tỷ USD / năm", x: rx + 20, y: baseLine + 22, size: 22, weight: .bold, color: colGold, alpha: cp)
        drawText(ctx, "Tổng Lợi Nhuận 12 Tập Đoàn PFAS", x: rx + 20, y: baseLine - 26, size: 16.0, weight: .regular, color: colWarmGray, alpha: cp)

        let colH = 385.0 * cp
        ctx.setFillColor(cgColor(217, 83, 79, 0.88 * cp))
        ctx.fill(CGRect(x: rx + 340, y: baseLine, width: 165, height: colH))
        drawText(ctx, "$17.5 Nghìn Tỷ USD / năm", x: rx + 310, y: baseLine + colH + 18, size: 26, weight: .bold, color: colCrimson, alpha: cp)
        drawText(ctx, "Chi Phí Y Tế & Xử Lý Nước Xã Hội Gánh (Tỷ lệ 1 : 4,375)", x: rx + 310, y: baseLine - 26, size: 16.0, weight: .regular, color: colWarmGray, alpha: cp)

        if showEPALimit {
            let ea = smoothStep(7.0, 10.0, localSec)
            drawText(ctx, "QUY CHUẨN U.S. EPA (04/2024): TỐI ĐA 4.0 PHẦN NGHÌN TỶ (4.0 PPT)", x: rx + 20, y: 385, size: 18.0, weight: .bold, color: colFluorine, alpha: ea)
        }
    }
}

let jsonData = try Data(contentsOf: URL(fileURLWithPath: timingsPath))
let payload = try JSONDecoder().decode(TimingsPayload.self, from: jsonData)
let totalDocSec = payload.total_duration_sec

let actChunks = payload.chunks.filter { $0.act == targetAct }.sorted { $0.part < $1.part }
guard let firstChunk = actChunks.first, let lastChunk = actChunks.last else {
    fatalError("No chunks in timings.json for Act \(targetAct)")
}

let actStartSec = firstChunk.visual_start_sec
let actEndSec   = lastChunk.visual_end_sec
let startFrameGlobal = Int(round(actStartSec * Double(FPS)))
let endFrameGlobal   = Int(round(actEndSec * Double(FPS)))
let actTotalFrames   = endFrameGlobal - startFrameGlobal

print(String(format: "[VI Act %02d] Pre-caching canvas & assets (%.1fs -> %.1fs, %d frames)...", targetAct, actStartSec, actEndSec, actTotalFrames))
let baseCanvasImg = buildPreCachedBaseCanvas()
let vignetteImg   = buildPreCachedVignette()

var brollMap: [String: LoopingBRoll] = [:]
for ch in actChunks {
    if let sp = SPECS[ch.id] {
        _ = loadPreScaledImage(sp.imgA)
        _ = loadPreScaledImage(sp.imgB)
        brollMap[ch.id] = LoopingBRoll(filename: sp.brollFile, startOffset: sp.brollOffset)
    }
}
_ = loadPreScaledImage("act04_02_pfos_3d_structure")

try? FileManager.default.removeItem(atPath: outPath)
let writer = try AVAssetWriter(outputURL: URL(fileURLWithPath: outPath), fileType: .mp4)
let videoSettings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: W,
    AVVideoHeightKey: H,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 10_500_000,
        AVVideoMaxKeyFrameIntervalKey: 60,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ]
]
let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
writerInput.expectsMediaDataInRealTime = false

let adaptor = AVAssetWriterInputPixelBufferAdaptor(
    assetWriterInput: writerInput,
    sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
        kCVPixelBufferWidthKey as String: W,
        kCVPixelBufferHeightKey as String: H,
        kCVPixelBufferCGImageCompatibilityKey as String: true,
        kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
    ]
)
writer.add(writerInput)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

let fullRect = CGRect(x: 0, y: 0, width: W, height: H)
let t0 = Date()

for localFrame in 0..<actTotalFrames {
    autoreleasepool {
        while !writerInput.isReadyForMoreMediaData {
            Thread.sleep(forTimeInterval: 0.001)
        }
        guard let pool = adaptor.pixelBufferPool else { return }
        var pbOut: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pbOut)
        guard let pb = pbOut else { return }

        let globalSec = Double(startFrameGlobal + localFrame) / Double(FPS)
        let ch = actChunks.last(where: { globalSec >= $0.visual_start_sec }) ?? firstChunk
        guard let spec = SPECS[ch.id] else { return }

        let segLen = max(1.0, ch.visual_end_sec - ch.visual_start_sec)
        let localSec = CGFloat(max(0.0, globalSec - ch.visual_start_sec))
        let segProg = min(1.0, localSec / CGFloat(segLen))

        CVPixelBufferLockBaseAddress(pb, [])
        if let base = CVPixelBufferGetBaseAddress(pb),
           let ctx = CGContext(data: base, width: W, height: H, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pb), space: rgbSpace, bitmapInfo: bitmapInfo) {

            ctx.draw(baseCanvasImg, in: fullRect)

            if let bg = brollMap[ch.id]?.nextFrame() {
                drawImageAspectFill(ctx, bg, in: fullRect, zoom: 1.01 + segProg * 0.05, alpha: 0.27, desaturateOverlay: true)
            }

            let fadeInSeg  = smoothStep(0.0, 1.1, localSec)
            let fadeOutSeg = smoothStep(0.0, 0.9, CGFloat(ch.visual_end_sec - globalSec))
            let masterAlpha = min(fadeInSeg, fadeOutSeg)

            let switchB = smoothStep(0.46, 0.56, segProg)
            if switchB < 0.99 {
                drawArchivalCard(
                    ctx,
                    image: loadPreScaledImage(spec.imgA),
                    center: CGPoint(x: 495, y: 560 + segProg * 22.0),
                    size: CGSize(width: 720, height: 485),
                    angleDeg: -1.8 + segProg * 1.1,
                    zoom: 1.01 + segProg * 0.08,
                    alpha: masterAlpha * (1.0 - switchB),
                    stamp: spec.stampA
                )
            }
            if switchB > 0.01 {
                drawArchivalCard(
                    ctx,
                    image: loadPreScaledImage(spec.imgB),
                    center: CGPoint(x: 505, y: 575 - (segProg - 0.5) * 22.0),
                    size: CGSize(width: 720, height: 485),
                    angleDeg: 1.6 - (segProg - 0.5) * 1.2,
                    zoom: 1.01 + (segProg - 0.45) * 0.08,
                    alpha: masterAlpha * switchB,
                    stamp: spec.stampB
                )
            }

            drawModule(ctx, module: spec.module, segProgress: segProg * masterAlpha, localSec: localSec)

            let beatCount = max(1, spec.beats.count)
            let rawBeatPos = segProg * CGFloat(beatCount)
            let bIdx = min(beatCount - 1, Int(rawBeatPos))
            let subBeat = rawBeatPos - CGFloat(bIdx)
            let beatAlpha = min(smoothStep(0.0, 0.12, subBeat), smoothStep(0.0, 0.10, 1.0 - subBeat)) * masterAlpha
            drawBienacCaption(ctx, beat: spec.beats[bIdx], x: 980, y: 245, alpha: beatAlpha)

            ctx.draw(vignetteImg, in: fullRect)

            let bx: CGFloat = 1320, by: CGFloat = 1018, bw: CGFloat = 520
            ctx.setStrokeColor(cgColor(229, 201, 123, 0.38))
            ctx.setLineWidth(1.5)
            ctx.move(to: CGPoint(x: bx, y: by + 7))
            ctx.addLine(to: CGPoint(x: bx, y: by))
            ctx.addLine(to: CGPoint(x: bx + bw, y: by))
            ctx.addLine(to: CGPoint(x: bx + bw, y: by + 7))
            ctx.strokePath()

            let gProg = CGFloat(min(1.0, globalSec / max(1.0, totalDocSec)))
            ctx.setFillColor(cgColor(229, 201, 123, 0.75))
            ctx.fill(CGRect(x: bx + 3, y: by + 3, width: (bw - 6) * gProg, height: 3.5))

            let headerStr = "\(spec.chapterBanner) · \(formatMMSS(globalSec)) / \(formatMMSS(totalDocSec))"
            drawText(ctx, headerStr, x: bx + bw, y: by + 13, size: 13.0, weight: .medium, color: colWarmGray, alpha: 0.78, alignRight: true)
        }
        CVPixelBufferUnlockBaseAddress(pb, [])

        let pts = CMTime(value: CMTimeValue(localFrame), timescale: FPS)
        adaptor.append(pb, withPresentationTime: pts)
    }

    if localFrame > 0 && localFrame % 3000 == 0 {
        let elapsed = Date().timeIntervalSince(t0)
        print(String(format: "[VI Act %02d] %d / %d frames (%.1f fps)", targetAct, localFrame, actTotalFrames, Double(localFrame) / max(0.1, elapsed)))
    }
}

writerInput.markAsFinished()
let sem = DispatchSemaphore(value: 0)
writer.finishWriting { sem.signal() }
sem.wait()

let totalElapsed = Date().timeIntervalSince(t0)
print(String(format: "[VI Act %02d DONE] Wrote %d frames in %.1fs (%.1f fps) -> %@", targetAct, actTotalFrames, totalElapsed, Double(actTotalFrames) / max(0.1, totalElapsed), outPath))
