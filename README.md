# Bài tập Docker — PostgreSQL

## Session 02 — Exercise 01

Khởi chạy PostgreSQL 15 Alpine, chạy nền với tên `quickbite-db`, ánh xạ `5432:5432`.

```bash
docker run -d --name quickbite-db -p 5432:5432 \
  -e POSTGRES_PASSWORD=12345678 postgres:15-alpine
```

Mật khẩu trên là giá trị mẫu theo đề bài.

### Kiểm tra

```bash
docker ps
docker images postgres:15-alpine
docker exec quickbite-db pg_isready -U postgres
```

Kết quả cần có: container `quickbite-db` trạng thái `Up`, cổng `0.0.0.0:5432->5432/tcp`, image `postgres:15-alpine`.

Có thể chạy script: `bash homework/session_02/exercise_01/run.sh`.

### Trạng thái thực hiện

Image đã tải và container đã tạo. Chưa chạy thành công vì PostgreSQL 18 trên máy đang chiếm cổng 5432. Cần dừng dịch vụ đó bằng quyền quản trị, sau đó chạy script trên.

Sau khi chạy thành công, chụp terminal hiển thị `docker ps` và lưu ảnh tại `homework/session_02/exercise_01/db_status.png`. Ảnh này chưa được tạo.
