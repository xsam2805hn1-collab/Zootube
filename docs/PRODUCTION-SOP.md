# Quy Trình Sản Xuất Chuẩn (SOP) — Kênh YouTube `Lucidome` (`@LucidomeLab`)

Tài liệu này giúp bất kỳ máy tính nào (hoặc AI Agent trên máy mới) giữ nguyên 100% chất lượng hình ảnh, âm thanh và chuẩn SEO của kênh **Lucidome**.

---

## 1. Nhận Diện Thương Hiệu & Visual System Trong Video

- **Tên kênh:** `Lucidome` (`@LucidomeLab`)
- **Tagline:** `Exploring the Hidden Laws of Reality`
- **Bảng màu chủ đạo:**
  - Nền vũ trụ / Kỹ thuật: `#0B132B` / `#072138` (Deep Midnight Navy)
  - Nhấn công nghệ / Lượng tử: `#38BDF8` (Electric Cyan)
  - Nhấn năng lượng / Hố đen / Điểm nhấn: `#FBBF24` / `#F59E0B` (Golden Amber)
  - Chữ chính: `#FFFFFF` (Geometric Sans-Serif Bold/Heavy)
- **Chuẩn Pill Tiêu Đề Chương (Góc trên bên trái video `1280×720` hoặc `1920×1080`):**
  - Vị trí (trên khung `1280×720`): `x = 38px`, `y = 36px`, cao `34px`, bo góc `6px`.
  - Nền `rgba(8, 18, 36, 0.90)`, viền mảnh `rgba(56, 115, 184, 0.55)`.
  - Thanh dọc bên trái bên trong pill: rộng `4px`, dùng **Màu Xanh Cyan (`#3898FF`)** cho cảnh ảnh tư liệu/chân dung lịch sử, và **Màu Vàng Cam (`#F59E0B`)** cho cảnh mô phỏng vật lý/kỹ thuật.
- **Kiểm soát Tư liệu:**
  - Tuyệt đối không để lọt cảnh quay có mặt host của kênh khác hoặc watermark hệ điều hành (*Activate Windows*), không lặp lại cùng 1 ảnh/clip cho 2 chương khác nhau, và luôn đối chiếu đúng chân dung nhà khoa học lịch sử trên Wikimedia Commons.

---

## 2. Quy Trình Mastering Âm Thanh & Nhạc Nền 5 Hồi (Auto-Ducking)

1. **Chuẩn độ lớn giọng đọc (Voiceover):**
   - Nâng RMS giọng thuyết minh về khoảng **`-21` đến `-22.5 dBFS RMS`** (tương đương `-17` đến `-18 LUFS` chuẩn YouTube), qua bộ giới hạn mềm (soft-knee limiter) khóa đỉnh an toàn dưới **`-0.7 dBFS`**.
2. **Cấu trúc Nhạc nền 5 Hồi + 3 Khoảng lặng (Silence Drops):**
   - Không dùng 1 bài nhạc lặp suốt video 15–20 phút. Chia thành **5 hồi cảm xúc** bằng nhạc miễn phí bản quyền (*No attribution required*) từ **YouTube Studio Audio Library**.
   - Chuẩn hóa RMS của tất cả các file MP3 về cùng mức `-20 dBFS` trước khi trộn.
   - **Lookahead Sidechain Auto-Ducking (`40 ms` lookahead, `45 ms` attack, `550 ms` release):** Khi có giọng nói, nhạc nền tự động hạ xuống thấp hơn lời thoại `~17 dB`; khi nghỉ câu chuyển đoạn, nhạc nâng nhẹ lên tạo mạch cuốn hút.
   - Đặt **3 điểm ngắt nhạc hoàn toàn (2.5 – 3.5 giây)** ngay trước 3 câu hỏi/bước ngoặt lớn nhất của video để kéo sự tập trung của người xem.
3. **Sạch Metadata C2PA / AI Tag:**
   - Xuất container `.mp4` sạch qua `AVAssetExportSession` (`Core Media`: `ftyp` + `moov` + `mdat`), không nhúng thẻ C2PA; khi đăng chọn *"Không"* ở mục *Sử dụng AI* đối với video đồ họa giáo dục + ảnh tư liệu thật.

---

## 3. Công Thức A/B/C Thumbnail (MrBeast × Khoa Học) & Quốc Tế Hóa 15 Ngôn Ngữ

1. **Bộ 3 Thumbnail cho tính năng `Thử nghiệm và so sánh` (`1280×720`, < 2 MB):**
   - **Mẫu A (Progression Split):** Bậc thang 3 cột `1x` (đời thường) → `100,000,000x` (khoa học cực hạn) → `???` (nghịch lý/bùng nổ).
   - **Mẫu B (Action Paradox + Red Arrow):** Hành động vật lý phá vỡ giới hạn + chữ nổi 2 từ (`TOO FAR!`) + mũi tên đỏ chỉ vào điểm bùng nổ.
   - **Mẫu C (Human Emotion + Visual Paradox):** Cận cảnh ánh mắt/biểu cảm kinh ngạc + yếu tố khoa học siêu thực phản chiếu trực tiếp + chữ cảnh báo ngắn (`STOP ZOOMING!`).
   - *Quy tắc bắt buộc:* Luôn chừa trống góc dưới bên phải để không bị đè bởi nhãn thời lượng video.
2. **Phủ sóng 15+ Ngôn Ngữ Quốc Tế:**
   - Giữ mặc định kênh: `Ngôn ngữ video = Tiếng Anh` + `Tự động lồng tiếng (Auto-dubbing) = Bật` (YouTube tự sinh voice tới 27 ngôn ngữ).
   - Mỗi video mới đều nạp đủ **15 bản dịch Tiêu đề viral + Mô tả + Chapters** (Tây Ban Nha, Bồ Đào Nha, Nhật, Hàn, Đức, Pháp, Hindi, Indonesia, Việt, Ả Rập, Ý, Nga, Thổ Nhĩ Kỳ, Thái, Ba Lan) trong mục **Phụ đề / Ngôn ngữ** trước khi bấm **Công khai**.
