# Bài 3 — Tối ưu biến môi trường và custom network

## Cách chạy

```sh
cp .env.example .env
# Sửa DB_PASS trong .env thành mật khẩu local của bạn.
docker compose -p storex9320 up -d --build --wait
docker compose -p storex9320 logs backend
curl --fail http://localhost:18082/db-check
```

`.env` thật được tạo và sử dụng trên máy local, đã được `.gitignore` loại trừ. Repo chỉ chứa `.env.example` với giá trị minh họa; không commit mật khẩu thật. Không ghi kết quả `docker compose config` đầy đủ hoặc `docker inspect` đầy đủ vào log công khai vì có thể lộ biến môi trường.

## Giải thích cấu hình

Compose đọc `.env` bên cạnh file Compose và nội suy `${DB_USER}`, `${DB_PASS}`, `${DB_NAME}` vào phần `environment` tương ứng của backend và PostgreSQL. Chỉ lưu trong `.env` không tự động đưa biến vào container; phần `environment` thực hiện việc đó. Cú pháp `${DB_PASS:?...}` báo lỗi nếu thiếu mật khẩu. Spring Boot dùng các biến `SPRING_DATASOURCE_*` được ánh xạ từ cùng cấu hình DB.

PostgreSQL không có `ports`, nên không được publish cổng 5432 ra host. Backend kết nối trực tiếp tới `postgres:5432` qua DNS theo tên service trong `storex-net`. Cổng backend mặc định là `127.0.0.1:18082:8080`, dành cho truy cập local và tránh xung đột cổng 8080 trên máy.

Cả hai service được gắn rõ ràng vào custom bridge network có tên thực tế `storex-net`. Container không tham gia mạng này không có DNS/kết nối trực tiếp tới DB theo tuyến mạng riêng đó. Không publish port không phải là quy tắc chặn tuyệt đối đối với quản trị viên Docker/host: người có quyền Docker vẫn có thể exec vào container hoặc gắn container khác vào mạng. File `.env` cũng không mã hóa secret; đây là cách tách cấu hình local khỏi mã nguồn, không thay thế secret manager.

Lưu ý về tình huống trong đề: Compose mặc định đã tạo bridge network theo project (khác mạng `bridge` mặc định của Docker Engine). Custom network ở đây làm rõ ranh giới thành viên mạng theo yêu cầu bài, không có nghĩa mọi project Compose mặc định đều dùng chung một mạng.

Healthcheck PostgreSQL và `depends_on: service_healthy` bảo đảm thứ tự khởi động. `$$POSTGRES_USER` và `$$POSTGRES_DB` được mở rộng trong container thay vì nội suy sớm ở phía Compose. Named volume giữ dữ liệu khi tạo lại container.

Đề không cung cấp image `storex-backend:v3`, nên `backend/` bổ sung Spring Boot tối giản tự build để chạy truy vấn PostgreSQL thật. Endpoint `/db-check` trả tên database, không trả mật khẩu.

## Kiểm chứng

```sh
./verify.sh
```

Script kiểm tra backend kết nối DB, hai service chỉ tham gia `storex-net`, database không có host port mapping, `.env` bị Git bỏ qua và không được theo dõi. Kết quả không chứa mật khẩu được lưu trong `evidence/`.

## Dừng

```sh
docker compose -p storex9320 down
```

Dữ liệu vẫn nằm trong named volume. Không dùng `down -v` nếu cần giữ dữ liệu.
