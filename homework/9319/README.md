# Bài 2 — Quản lý dữ liệu và dependency (9319)

Cấu hình hoàn chỉnh nằm trong `docker-compose.yml`; phần giải thích ngắn gọn nằm trong `healthcheck-explanation.txt`.

- PostgreSQL 13 có healthcheck bằng `pg_isready` và named volume `postgres_data` tại `/var/lib/postgresql/data`.
- Redis có healthcheck bằng `redis-cli ping`.
- Backend chỉ khởi động khi cả hai dependency đạt `service_healthy`.
- Dùng cổng host 18081 để tránh cổng 8080 đang được ứng dụng khác sử dụng; cổng backend trong container vẫn là 8080.

Đề không cung cấp image `storex-backend:v2`, nên thư mục `backend/` bổ sung Spring Boot tối giản để tự build image đó và kiểm tra PostgreSQL/Redis thực tế. Tài khoản `admin/admin` là dữ liệu mẫu của đề, dùng cho môi trường local.

## Chạy và kiểm tra

Tại thư mục chứa file Compose:

```sh
docker compose -p storex9319 up -d --build
docker compose -p storex9319 ps
docker compose -p storex9319 logs backend
curl --fail http://localhost:18081/dependencies-check
```

Endpoint thành công trả `database: storex_db` và `redis: PONG`.

## Kiểm tra dữ liệu bền vững

```sh
docker compose -p storex9319 exec -T postgres psql -U admin -d storex_db -v ON_ERROR_STOP=1 <<'SQL'
CREATE TABLE IF NOT EXISTS persistence_probe (id INTEGER PRIMARY KEY, note TEXT NOT NULL);
INSERT INTO persistence_probe VALUES (9319, 'Data survives compose down/up')
ON CONFLICT (id) DO NOTHING;
SELECT * FROM persistence_probe WHERE id = 9319;
SQL

docker compose -p storex9319 down
docker compose -p storex9319 up -d --wait
docker compose -p storex9319 exec -T postgres psql -U admin -d storex_db -c 'SELECT * FROM persistence_probe WHERE id = 9319;'
```

Dùng cùng project name `storex9319` ở mọi lệnh. `down` giữ named volume; `down -v` xóa dữ liệu. Redis dùng làm cache nên bài này không cấu hình lưu bền dữ liệu Redis.

Log thực thi, trạng thái service và kết quả truy vấn trước/sau khi tạo lại container được lưu trong `evidence/`.

## Kết quả đã kiểm chứng

Chạy `./verify.sh` để lặp lại kiểm tra. Lần chạy thực tế đã đạt cả hai điều kiện: endpoint trả `{"database":"storex_db","redis":"PONG"}`, và bản ghi `9319|Data survives compose down/up` còn nguyên sau khi container PostgreSQL được tạo lại. Container ID trước/sau và log nằm trong `evidence/`.
