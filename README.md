# BK-IssueLens

Ứng dụng báo hỏng thiết bị phòng học cho Trường Đại học Bách khoa, Đại học Đà Nẵng. Sinh viên và giảng viên quét mã QR ở cửa phòng, chọn lỗi, chụp ảnh rồi gửi phiếu. Kỹ thuật viên nhận việc và đóng phiếu ngay trên app.

Repo này gồm App viết bằng Flutter và Web viết bằng Next.js trong thư mục [`web-next`](web-next). API nằm ở repo `BE_BK-IssueLens`. Bản thiết kế nằm ở [`docs/Giao diện BK-IssueLens.html`](docs/Giao%20di%E1%BB%87n%20BK-IssueLens.html), tải về rồi mở bằng trình duyệt.

> **Trạng thái:** phần người báo hỏng đã chạy với API thật. Phần kỹ thuật viên chưa nối API, xem [Giới hạn hiện tại](#giới-hạn-hiện-tại).

## Chức năng

**Người báo hỏng** (không cần đăng nhập)

- Tìm phòng bằng mã QR hoặc nhập số phòng.
- Xem các lỗi đang chờ sửa của phòng, bấm "Tôi cũng gặp" thay vì gửi phiếu trùng.
- Báo lỗi theo 6 nhóm thiết bị, có cảnh báo an toàn khi lỗi nguy hiểm.
- Chụp ảnh hiện trường. App tự che khuôn mặt ngay trên máy và cho che thêm bằng tay.
- Mất mạng thì phiếu được giữ lại để gửi sau.
- Theo dõi tiến độ, nhận thông báo khi sửa xong, mở lại phiếu nếu vẫn còn lỗi.

**Kỹ thuật viên**

- Đăng nhập và xem việc của tổ theo ba mục: Mới giao, Đang sửa, Đã xong.
- Nhận việc, tạm dừng kèm lý do, hoặc trả phiếu về cán bộ điều phối.
- Đóng phiếu với ảnh sau khi sửa (bắt buộc), vật tư đã thay và ghi chú.

## Cài đặt

Cần có Flutter 3.41 trở lên (kênh stable) và Android SDK. Muốn chạy iOS thì cần thêm máy Mac có Xcode, iOS 15.5 trở lên.

1. Tải mã nguồn và thư viện:

   ```bash
   git clone https://github.com/NNA11111111/BK-IssueLens.git
   cd BK-IssueLens
   flutter pub get
   ```

2. Tạo file `.env` từ file mẫu. Thiếu file này thì app không build được.

   ```bash
   cp .env.example .env
   ```

3. Sinh code (route, model, DI). Các file sinh ra không nằm trong repo nên phải chạy bước này trước khi build, và chạy lại mỗi khi sửa route, model hoặc cubit.

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Chạy app:

   ```bash
   flutter run
   ```

### Biến môi trường

| Biến | Ý nghĩa |
|---|---|
| `API_URL_FUNCTION` | Địa chỉ API. Máy ảo Android dùng `http://10.0.2.2:8000`, điện thoại thật dùng địa chỉ IP của máy tính trong cùng Wi-Fi. |
| `LINK_HOST` | Tên miền của web, dùng trong mã QR và đường dẫn theo dõi phiếu. |
| `DEMO_TECH_EMAIL`, `DEMO_TECH_PASSWORD` | Tài khoản kỹ thuật viên dùng thử. Giá trị mẫu có trong `.env.example`. |

### Firebase

Không bắt buộc. Khi chưa có `android/app/google-services.json`, app bỏ qua Firebase và vẫn chạy bình thường.

## Dùng thử

Chạy API trước. Dữ liệu mẫu có các phòng `E201`, `E104`, `F108`, `F207`, `B305`, `C204`.

- **Nhập tay:** gõ số phòng ở trang đầu.
- **Quét QR:** tạo mã QR với nội dung `https://bk-issuelens.example/r/E201`. Mã khác định dạng này sẽ bị từ chối.
- **Kỹ thuật viên:** bấm "Dành cho kỹ thuật viên" ở trang đầu, đăng nhập bằng tài khoản thử. Tài khoản này thuộc Tổ Điện nên chỉ thấy phiếu của tổ đó.

## Cấu trúc thư mục

```text
lib/
├── common/      Hằng số, extension, màu và asset sinh tự động
├── core/        Route, DI, ngôn ngữ, dịch vụ (ảnh, thông báo, API...)
├── data/        Lưu trữ trên máy, interceptor
├── modules/     Mỗi chức năng một thư mục
│   ├── home/         Tìm phòng
│   ├── scan/         Quét mã QR
│   ├── room/         Trang phòng
│   ├── report/       Báo lỗi, chụp và che ảnh
│   ├── ticket/       Dữ liệu phiếu, theo dõi phiếu
│   ├── technician/   Các trang của kỹ thuật viên
│   ├── privacy/      Quyền riêng tư
│   └── ...           auth, main, profile, settings, splash
└── shared/      Theme và widget dùng chung
test/            Unit test và widget test
```

Công nghệ chính: `flutter_bloc` (Cubit), `auto_route`, `get_it` + `injectable`, `freezed`, `mobile_scanner`, `google_mlkit_face_detection`.

## Kiểm tra và build

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Bản release cần thêm `android/key.properties` và keystore. Hai file này không nằm trong repo.

## Giới hạn hiện tại

- Trang của kỹ thuật viên chưa nối API.
- Đã chạy thử trên máy ảo Android. Chưa kiểm tra trên iOS và điện thoại thật.
- Icon và màn hình khởi động vẫn là logo cũ. Trang quyền riêng tư còn chờ thời hạn lưu dữ liệu và email phụ trách.

## Giấy phép font

Font Be Vietnam Pro dùng theo giấy phép SIL Open Font License, xem [`OFL-LICENSE`](assets/fonts/BeVietnamPro/OFL-LICENSE).
