# Session 05 — Exercise 02: Docker Compose mạng ngoài

File docker-compose.yml ở thư mục gốc repository (đóng vai trò quickbite-project) quản lý 4 backend. Tất cả dùng mạng external quickbite-net và database quickbite-db chạy độc lập, không thuộc Compose. Cổng host/container lần lượt là 8081, 8082, 8083, 8084. SERVER_PORT đảm bảo ứng dụng lắng nghe đúng cổng.

Biến SPRING_DATASOURCE_* được khai báo trực tiếp theo yêu cầu đề. Mật khẩu 12345678 là giá trị mẫu của bài thực hành local.

## Chuẩn bị database và mạng

```bash
docker network create quickbite-net
docker start quickbite-db
docker network connect quickbite-net quickbite-db
```

Chỉ tạo mạng và kết nối nếu chưa tồn tại. Nếu chưa có container database:

```bash
docker run -d --name quickbite-db --network quickbite-net -e POSTGRES_PASSWORD=12345678 postgres:15-alpine
```

## Build và chạy

```bash
bash homework/session_05/exercise_01/build.sh
docker compose up -d --wait
docker compose ps
curl -f http://localhost:8081/health/database
curl -f http://localhost:8082/health/database
curl -f http://localhost:8083/health/database
curl -f http://localhost:8084/health/database
```

GET /health/database thực hiện SELECT current_database() và SELECT 1 bằng JDBC, xác minh kết nối thật qua tên DNS quickbite-db. Healthcheck dùng endpoint này. Các container dùng linux/amd64 để tương thích image nền Alpine được yêu cầu trong bài 1 trên Apple Silicon.

## Dừng backend

```bash
docker compose down
```

Database và mạng external tiếp tục tồn tại độc lập.

## Bằng chứng

Kết quả thực tế: compose-ps.txt, verification.txt và network-inspect.json. Ảnh chụp Terminal thực tế do người dùng cung cấp, hiển thị đủ 4 container healthy và các cổng 8081–8084:

![Docker Compose đang chạy](compose_up.png)
