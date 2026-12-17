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
│   └── mrbeast-C-eye-stop-zooming-1280x720.jpg
├── ab-test-preview.html               # Trang xem trước A/B/C Thumbnail + Title trên Desktop & Mobile 168px
├── youtube-launch-plan.md             # Chiến lược A/B/C Test, Mô tả gốc trích nguồn khoa học & Cue nhạc 5 hồi
├── 15-languages-seo-pack.md           # Mô tả SEO kênh + Bản dịch Title/Description/Chapters cho 15 ngôn ngữ
├── storyboard.md                      # Kịch bản & Storyboard mẫu
├── zoom-animation.html                # Mô phỏng Web Canvas tương tác zoom từ 10⁰ m xuống thang Planck 10⁻³⁵ m
├── music/
│   └── README.md                      # Danh mục 5 bài nhạc nền YouTube Studio Audio Library
└── scripts/                           # Công cụ Swift tự động hóa dựng cảnh, tạo thumbnail & trộn nhạc Auto-Ducking
    ├── replace_video.swift            # Render đồ họa khoa học 30fps & ghép cảnh frame-accurate
    ├── mix_music.swift                # Chuẩn hóa âm lượng + trộn 5 hồi nhạc Auto-Ducking + Passthrough MP4
    ├── make_branding.swift            # Render Logo, Watermark & Banner bằng CoreGraphics
    └── make_thumbnails.swift          # Render Thumbnail bằng CoreGraphics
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
