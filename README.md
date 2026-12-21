# Lucidome (`@LucidomeLab`) — YouTube Science Documentary Production Hub

> **"Exploring the Hidden Laws of Reality"** — Kho lưu trữ trung tâm quản lý bộ nhận diện thương hiệu, kịch bản, công cụ dựng đồ họa & mastering âm thanh tự động, bộ A/B/C Thumbnail kiểu MrBeast và gói SEO 15 ngôn ngữ cho kênh YouTube **Lucidome** (`https://www.youtube.com/@LucidomeLab`).

---

## 1. Cấu Trúc Thư Mục Dự Án

```text
Zootube/
├── README.md                          # Trang tài liệu tổng quan & hướng dẫn làm việc đa máy
├── docs/
│   └── PRODUCTION-SOP.md              # Quy trình chuẩn (SOP) & Design System cho các video tiếp theo
├── 1-Avatar-Lucidome-A3.png           # Logo Avatar chính thức (1024×1024 PNG - Chữ "Lu" 2D tiết chế)
├── 2-Banner-Lucidome-A3.jpg           # Ảnh bìa kênh chính thức (2560×1440 JPG - Chuẩn Safe Zone 1546×423)
├── branding/                          # Toàn bộ các phương án Logo, Banner, Watermark & HTML xem trước
│   ├── channel-branding-preview.html  # Giao diện mô phỏng trực tiếp Header kênh YouTube
│   └── gemini-2d/                     # Bộ thiết kế 2D Flat Vector gốc từ Gemini
├── thumbnails/                        # Các bộ Thumbnail 1280×720 dùng cho YouTube "Test & Compare"
│   ├── mrbeast-A-1x-vs-100Mx-vs-blackhole-1280x720.jpg
│   ├── mrbeast-B-microscope-too-far-1280x720.jpg
│   ├── mrbeast-C-eye-stop-zooming-1280x720.jpg
│   ├── pfas-A-1950-vs-today-blood-1280x720.jpg
│   ├── pfas-B-teflon-pan-forever-poison-1280x720.jpg
│   └── pfas-C-secret-1981-file-1280x720.jpg
├── projects/
│   └── 02-forever-chemicals/          # Video #2: Phim tài liệu 60 phút "Forever Chemicals" (Phong cách Bienac)
│       ├── deep-research-dossier.md   # Hồ sơ dữ liệu gốc 1938–2026 & trích nguồn học thuật
│       ├── script-60min-master.md     # Kiến trúc kịch bản & Storyboard 10 hồi (00:00–60:00)
│       ├── full-english-narration-script.md # Toàn văn lời bình Tiếng Anh (7,826 từ / 30 phân đoạn)
│       ├── bienac-editing-spec.md     # Đặc tả ngữ pháp dựng phim 3 lớp của kênh Bienac
│       ├── youtube-seo-and-ab-plan.md # Kế hoạch A/B Title, Thumbnail, Mô tả & 12 nguồn trích dẫn
│       ├── 15-languages-seo-pack.md   # Bản dịch SEO Tiêu đề + Mô tả + Chapters cho 15 ngôn ngữ
│       ├── exact-youtube-chapters.txt # Mốc thời gian 10 hồi khớp chính xác file master 59:02
│       ├── storyboard-preview.html    # Dashboard trực quan xem Thumbnail, B-Roll & Video hoàn chỉnh
│       ├── ASSET-MANIFEST.md          # Danh mục giấy phép ảnh tư liệu lịch sử & video B-roll
│       ├── assets/images/             # Bộ 23 ảnh tư liệu lịch sử & cấu trúc phân tử 3D
│       └── narration/                 # 30 file lời thoại .txt & bảng định thời timings.json
├── ab-test-preview.html               # Trang xem trước A/B/C Thumbnail + Title trên Desktop & Mobile 168px
├── youtube-launch-plan.md             # Chiến lược A/B/C Test, Mô tả gốc trích nguồn khoa học & Cue nhạc 5 hồi
├── 15-languages-seo-pack.md           # Mô tả SEO kênh + Bản dịch Title/Description/Chapters cho 15 ngôn ngữ (Video #1)
├── storyboard.md                      # Kịch bản & Storyboard mẫu
├── zoom-animation.html                # Mô phỏng Web Canvas tương tác zoom từ 10⁰ m xuống thang Planck 10⁻³⁵ m
├── music/
│   └── README.md                      # Danh mục 5 bài nhạc nền YouTube Studio Audio Library
└── scripts/                           # Công cụ Swift & Python tự động hóa dựng phim 1080p, TTS & Auto-Ducking
    ├── replace_video.swift            # Render đồ họa khoa học 30fps & ghép cảnh frame-accurate (Video #1)
    ├── export_1080p.swift             # Xuất master Full HD 1920×1080 (Video #1)
    ├── mix_music.swift                # Chuẩn hóa âm lượng + trộn 5 hồi nhạc Auto-Ducking + Passthrough MP4
    ├── make_branding.swift            # Render Logo, Watermark & Banner bằng CoreGraphics
    ├── make_thumbnails.swift          # Render Thumbnail bằng CoreGraphics
    ├── fetch_pfas_assets.py           # Thu thập ảnh tư liệu Wikimedia & phim lưu trữ Internet Archive
    ├── write_narration_acts_1_to_5.py # Xuất lời bình Tiếng Anh Hồi I–V
    ├── write_narration_acts_6_to_10.py# Xuất lời bình Tiếng Anh Hồi VI–X
    ├── generate_voiceover_tts.py      # Tổng hợp giọng đọc Gemini TTS + xuất timings.json
    ├── build_master_audio_60min.swift # Hòa âm 48 kHz Stereo + 10 hồi nhạc nền Auto-Ducking 60 phút
    ├── render_act_bienac_1080p.swift  # Engine dựng phim 1080p phong cách Bienac chạy đa luồng theo Hồi
    ├── render_bienac_preview.swift    # Xuất bản demo thử nghiệm 60s phong cách Bienac
    ├── assemble_full_60min.swift      # Ghép Passthrough 10 hồi 1080p + Master Audio thành MP4 hoàn chỉnh
    └── build_full_movie.sh            # Script điều phối tự động dựng trọn bộ phim 60 phút
```

---

## 2. Hướng Dẫn Làm Việc Trên Nhiều Máy Tính Khác Nhau (Multi-Machine Workflow)

GitHub đóng vai trò là **Kho Tài Liệu Sống (Docs-as-Code)**: bất kỳ file `.md` nào bạn viết trong repo sẽ tự động hiển thị thành trang tài liệu đẹp ngay trên giao diện web GitHub (`https://github.com/xsam2805hn1-collab/Zootube`).

### A. Khi sang một máy tính mới lần đầu tiên
Mở Terminal và chạy:
```bash
git clone https://github.com/xsam2805hn1-collab/Zootube.git
cd Zootube
```
*(Nếu dùng với AI / Antigravity trên máy mới: chỉ cần mở đúng thư mục `Zootube` này làm Workspace — AI sẽ tự đọc `README.md` và `docs/PRODUCTION-SOP.md` để nắm 100% quy chuẩn màu sắc, phông chữ, cách trộn nhạc và phong cách thumbnail của kênh Lucidome mà không cần giải thích lại từ đầu!)*

### B. Quy tắc 3 lệnh đồng bộ hàng ngày giữa các máy
1. **Trước khi bắt đầu làm việc** (kéo bản mới nhất từ máy kia về):
   ```bash
   git pull
   ```
2. **Sau khi làm xong kịch bản, thumbnail hoặc tài liệu mới** (đẩy lên GitHub):
   ```bash
   git add .
   git commit -m "Cap nhat noi dung video moi"
   git push
   ```

### C. Lưu ý về File Video nặng (`.mp4` > 100 MB)
* GitHub giới hạn tối đa **100 MB / 1 file**, nên các file `.mp4` xuất ra (thường 150–300 MB) đã được cấu hình tự động bỏ qua trong `.gitignore` để không bao giờ làm lỗi lệnh `git push`.
* **Cách đồng bộ file `.mp4` giữa nhiều máy:** Tải bản hoàn chỉnh lên **YouTube Studio ở chế độ Không công khai (Unlisted)** hoặc lưu trên **Google Drive**, còn toàn bộ kịch bản, code đồ họa, thiết kế Thumbnail, Branding và bản dịch 15 ngôn ngữ được đồng bộ tức thì qua Git!
