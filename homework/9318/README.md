# Bài tập 9318 — Khởi tạo môi trường với Docker Compose

## Nguyên nhân và cách sửa

Mỗi container có network namespace riêng. `localhost` trong container backend trỏ về chính backend, không phải container PostgreSQL hay máy host. Vì backend không có PostgreSQL lắng nghe trên cổng 5432 nên địa chỉ `jdbc:postgresql://localhost:5432/storex` gây lỗi `Connection refused`.

Docker Compose tạo mạng mặc định cho các service và cung cấp DNS theo tên service. Hai service trong bài dùng cùng mạng nên backend truy cập database bằng `postgres:5432`:

```yaml
SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/storex
```

Cổng 5432 là cổng bên trong container PostgreSQL. Không cần publish cổng database ra host để backend kết nối. Cấu hình biến môi trường dùng dạng mapping để tránh khoảng trắng sai quanh dấu `=`. `healthcheck` và `depends_on: condition: service_healthy` giúp backend đợi database sẵn sàng; chỉ sửa hostname không loại bỏ nguy cơ database chưa khởi động xong.

## Chạy bài

Từ thư mục chứa file này:

```sh
docker compose -p storex9318 up -d --build
docker compose -p storex9318 ps
docker compose -p storex9318 logs backend
curl http://localhost:18080/db-check
```

Đề chỉ cung cấp tên image `storex-backend:latest`, không kèm mã nguồn. Thư mục `backend/` bổ sung Spring Boot tối giản và Dockerfile để tự build image đó, kiểm tra bằng JDBC thật. Mật khẩu `secret` là thông tin mẫu phục vụ môi trường local trong đề.

Kết quả endpoint khi thành công: `Database connection successful: storex`. Log ứng dụng có `DATABASE CONNECTION SUCCESS`, địa chỉ JDBC và tên database/user. Xem log thực thi trong `evidence/` và ảnh log đính kèm tại Issue của repo.

## Dừng môi trường

```sh
docker compose -p storex9318 down
```

Volume giữ dữ liệu khi dừng. Nếu cổng host 18080 đang bận, đổi phần bên trái của ánh xạ cổng và dùng cổng đó khi gọi curl.
