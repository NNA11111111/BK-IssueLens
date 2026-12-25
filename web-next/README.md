# Web BK-IssueLens

Web Next.js cho sinh viên chưa cài app và cho cán bộ Phòng Cơ sở vật chất.

| Đường dẫn | Trang |
| --- | --- |
| `/` | Nhập số phòng khi không quét được mã |
| `/r/E201` | Trang phòng, mã QR ở cửa mở trang này |
| `/r/E201/bao` | Báo lỗi mới, không có ảnh |
| `/p/E201-0147/da-gui` | Đã gửi phiếu |
| `/p/E201-0147` | Theo dõi phiếu |
| `/du-lieu` | Dữ liệu của bạn được dùng thế nào |
| `/can-bo/dang-nhap` | Cán bộ đăng nhập |
| `/can-bo` | Hàng đợi: xếp mức, giao tổ, bỏ phiếu |
| `/can-bo/diem-nong` | Điểm nóng, thời gian sửa, vật tư, xuất Excel |
| `/can-bo/phong` | Phòng, công tắc gửi ảnh cho AI, xem tem |
| `/can-bo/in-tem` | Tờ A4 in 6 tem QR |

Tài khoản cán bộ tạo ở repo `BE_BK-IssueLens`. Mã QR lấy đúng địa chỉ đang mở trên trình duyệt, nên phải mở trang bằng tên miền thật rồi mới in tem.

## Chạy trên máy

Cần Node.js 20.9 trở lên và API ở repo `BE_BK-IssueLens` đang chạy.

```bash
npm install
npm run dev
```

Mở http://localhost:3000. Web chuyển mọi yêu cầu `/api/...` sang API, địa chỉ lấy từ biến `API_URL`, mặc định là `http://127.0.0.1:8000`. Muốn đổi thì chép `.env.example` thành `.env.local`.

## Mở thử trên điện thoại

Điện thoại và máy tính dùng chung Wi-Fi, chạy bản build rồi mở `http://<địa chỉ IP của máy tính>:3000`.

```bash
npm run build
npm start
```

## Kiểm tra

```bash
npm run lint
npm run build
```
