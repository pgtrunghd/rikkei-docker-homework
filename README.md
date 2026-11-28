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

### Kết quả thực hiện

Container `quickbite-db` đã chạy thành công từ image `postgres:15-alpine`, cổng `0.0.0.0:5432->5432/tcp`. Lệnh `pg_isready` trả về `accepting connections`.

Kết quả lệnh thực tế: [verification.txt](homework/session_02/exercise_01/verification.txt).

Ảnh terminal chạy `docker ps` theo yêu cầu đề bài:

![Container quickbite-db đang hoạt động](homework/session_02/exercise_01/db_status.png)
