# CarPlay Pro — Trang giới thiệu & Sileo Repo

Bản sao cấu trúc, giao diện (hỗ trợ Light / Dark mode) và các tệp metadata Sileo repository giống [henrydatcarplaypro.pages.dev](https://henrydatcarplaypro.pages.dev/).

## Cấu trúc thư mục

- `index.html` — Trang chủ giới thiệu sản phẩm (HTML/CSS thuần, tối ưu điện thoại & chế độ tối).
- `Release` — Thông tin nguồn APT / Sileo (tự cập nhật MD5/SHA256 bằng script).
- `Packages` — Danh sách gói (`.deb`) mẫu; tự động tạo `Packages.gz` / `Packages.bz2`.
- `depictions/carplaypro.json` — Trang chi tiết gói (native depiction) khi mở trong Sileo.
- `sileo-featured.json` — Banner nổi bật trên trang chủ Sileo (tuỳ chọn).
- `debs/` — Thư mục chứa file `.deb` thật của tweak.
- `build-repo.sh` — Script tự động quét `.deb`, nén chỉ mục và cập nhật checksum cho `Release`.

## Tuỳ chỉnh thương hiệu & nội dung

1. Mở `index.html`: sửa `<title>`, `<meta name="description">`, tên sản phẩm, danh sách tính năng, giá bán, link Facebook/TikTok và link `sileo://source/https://<domain-của-bạn>/`.
2. Mở `Release`: sửa `Origin`, `Label`, `Description`.
3. Mở `depictions/carplaypro.json` và `sileo-featured.json`: thay URL `https://henrydatcarplaypro.pages.dev/` bằng domain của bạn.

## Thêm gói `.deb` và cập nhật repo

```bash
cp /duong-dan/tweak.deb debs/
bash build-repo.sh
```

## Triển khai miễn phí (Cloudflare Pages / GitHub Pages)

- **Cloudflare Pages**: Upload trực tiếp thư mục `carplay-pro-repo` (Direct Upload) hoặc kết nối repo GitHub chứa các file này (không cần bước build).
- **GitHub Pages**: Push lên branch `main` → vào *Settings → Pages* → chọn branch `main` / `/ (root)`.

Sau khi có link `https://<domain-của-bạn>/`, người dùng có thể bấm nút **Thêm nguồn vào Sileo** hoặc dán URL trực tiếp vào Sileo.
