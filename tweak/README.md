# CarPlay Pro — Theos iOS Tweak (iOS 15–18, Rootless & RootHide)

Khung dự án **tweak iOS thật** viết bằng Objective-C / Logos (Theos) để build ra file `.deb`, sau đó đưa vào nguồn Sileo (`/home/antigravity/carplay-pro-repo/`) để cài đặt lên iPhone đã jailbreak.

> **Lưu ý quan trọng:** Máy ảo Linux hiện tại không có macOS/Xcode/iOS SDK nên không thể biên dịch sẵn file `.deb` đã ký hay test trực tiếp trên xe thật. Mã nguồn này cung cấp đầy đủ khung dự án Theos chuẩn (hooks, bong bóng tốc độ kéo thả dùng GPS thật, âm chào lên/xuống xe, trang Cài đặt `CarPlayProPrefs`, workflow GitHub Actions tự build `.deb` trên macOS). Các phần phức tạp hơn (như ép chạy mọi app bên thứ 3 qua private CarPlay/FrontBoard scene trên từng bản iOS 15–18, bàn phím Telex inject vào tiến trình khác, hệ thống key/license server) cần phát triển & kiểm thử dần trên thiết bị jailbreak thật.

## Cấu trúc dự án

- `Makefile` — Cấu hình Theos, hỗ trợ cả `rootless` và `roothide` (`ARCHS = arm64 arm64e`, `iOS 15+`).
- `control` — Thông tin gói `.deb` hiển thị trên Sileo.
- `CarPlayPro.plist` — Bộ lọc MobileSubstrate cho `com.apple.springboard` và `com.apple.CarPlayApp`.
- `Tweak.xm` — Mã nguồn Logos chính (gắn bong bóng tốc độ, lắng nghe GPS, phát âm chào, ghi chú hook mở rộng cho App Bridge / chia đôi màn hình / lock screen).
- `SpeedBubbleView.h/.m` — Bong bóng tốc độ kéo thả, tự đổi viền đỏ khi vượt giới hạn.
- `PreferencesManager.h/.m` — Đọc cài đặt từ plist (tương thích Rootless & RootHide).
- `CarPlayProPrefs/` — Trang **Cài đặt → CarPlay Pro** trên iPhone (kèm nút Respring).
- `.github/workflows/build-deb.yml` — Tự động build file `.deb` (cả bản `rootless` và `roothide`) bằng GitHub Actions.

## Cách build ra file `.deb`

### Cách 1: Không cần máy Mac (khuyên dùng)
1. Push thư mục `carplay-pro-tweak` lên một repo GitHub của bạn.
2. Vào tab **Actions** → chọn workflow **Build CarPlayPro .deb**.
3. Sau khi chạy xong, tải file `.deb` trong mục **Artifacts** (`CarPlayPro-rootless` và `CarPlayPro-roothide`).

### Cách 2: Build trên máy Mac / Linux đã cài Theos
```bash
# Bản Rootless (Dopamine, Palera1n rootless...)
make clean package FINALPACKAGE=1

# Bản RootHide
THEOS_PACKAGE_SCHEME=roothide make clean package FINALPACKAGE=1
```
File `.deb` sẽ xuất hiện trong thư mục `packages/`.

## Đưa file `.deb` vào Sileo repo để cài đặt

1. Copy file `.deb` vừa build vào thư mục `debs/` của repo:
   ```bash
   cp packages/*.deb /duong-dan/carplay-pro-repo/debs/
   ```
2. Chạy script cập nhật chỉ mục & checksum:
   ```bash
   cd /duong-dan/carplay-pro-repo
   bash build-repo.sh
   ```
3. Upload lại `carplay-pro-repo` lên **Cloudflare Pages** hoặc **GitHub Pages**.
4. Trên iPhone đã jailbreak, mở **Sileo** → thêm nguồn `https://<domain-của-bạn>/` → tìm **CarPlay Pro** → bấm **Cài đặt**!
