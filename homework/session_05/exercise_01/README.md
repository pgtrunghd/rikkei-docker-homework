# Session 05 — Exercise 01: Đóng gói 4 dịch vụ Spring Boot

Bộ ứng dụng mẫu gồm user-service, restaurant-service, order-service và notification-service. Mỗi ứng dụng độc lập dùng Spring Boot 3.5.14, Java 17 và Gradle Wrapper; cung cấp GET /health để kiểm tra image. Đây là ứng dụng tối giản phục vụ bài đóng gói, không triển khai nghiệp vụ QuickBite.

## Dockerfile

Mỗi thư mục dịch vụ có Dockerfile sử dụng eclipse-temurin:17-jre-alpine, WORKDIR /app, sao chép build/libs/app.jar thành app.jar và khởi chạy bằng ENTRYPOINT ["java", "-jar", "app.jar"]. bootJar đặt tên cố định app.jar và tắt JAR thường để tránh sao chép nhầm. .dockerignore giới hạn build context vào JAR cần thiết.

## Build

Từ thư mục gốc repository, với JDK 17 và Docker đang chạy:

```bash
bash homework/session_05/exercise_01/build.sh
```

Hoặc trong từng dịch vụ:

```bash
./gradlew bootJar
docker build --platform linux/amd64 -t quickbite-user-service:latest .
```

Thay tên image tương ứng cho ba dịch vụ còn lại.

## Kiểm tra

```bash
docker images | grep quickbite
```

Kết quả thực tế lưu trong verification.txt; ảnh terminal lưu trong build_images.png. Các image được chạy kiểm tra GET /health; kết quả lưu trong smoke-tests.txt.

Máy thực hiện là Apple Silicon. Tag nền yêu cầu không có manifest ARM phù hợp tại thời điểm build, nên script build image cho linux/amd64; Docker Desktop chạy bằng mô phỏng.

Ảnh chụp Terminal thực tế do người dùng cung cấp, hiển thị đủ 4 image với tag latest:

![Kết quả build 4 Docker image](build_images.png)
