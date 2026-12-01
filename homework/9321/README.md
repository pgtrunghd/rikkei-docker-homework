# Bài 4 — Reverse Proxy với Nginx (9321)

## Nguyên nhân lỗi 502

`localhost` trong container Nginx là loopback của chính container proxy. Hai backend nằm trong container khác, nên gọi `localhost:8081` hoặc `localhost:8082` không tới được chúng; Nginx không kết nối được upstream và trả `502 Bad Gateway`.

Docker Compose cung cấp DNS theo tên service trên mạng chung. Cấu hình đã sửa:

```nginx
location /users/ {
    proxy_pass http://user_service:8081/;
}
location /products/ {
    proxy_pass http://product_service:8082/;
}
```

Hai backend và Nginx cùng tham gia mạng `storex-net`. Backend không publish cổng ra host; proxy truy cập các cổng nội bộ 8081 và 8082. Healthcheck và `depends_on: service_healthy` giúp Nginx đợi hai backend sẵn sàng trước khi khởi động.

## Quy tắc path

Dấu `/` cuối `proxy_pass` là URI thay thế phần prefix khớp `location`, vì vậy không cần thêm lệnh `rewrite`:

| Request ở proxy | Service | URI nhận được |
| --- | --- | --- |
| `/users/` | `user_service:8081` | `/` |
| `/users/42?source=proxy` | `user_service:8081` | `/42?source=proxy` |
| `/products/` | `product_service:8082` | `/` |
| `/products/42?source=proxy` | `product_service:8082` | `/42?source=proxy` |

Backend mẫu nhận path ở root, nên phải bỏ prefix `/users/` và `/products/`. Nếu backend thực tế đã khai báo các prefix đó, bỏ URI `/` cuối `proxy_pass` để giữ nguyên path. Request `/users` và `/products` được redirect 308 sang đường dẫn có dấu `/`, giữ query string. Đường dẫn không thuộc hai prefix trả 404.

## Chạy

```sh
docker compose -p storex9321 up -d --build --wait
curl http://localhost/users/
curl 'http://localhost/users/42?source=proxy'
curl http://localhost/products/
docker compose -p storex9321 exec nginx_proxy nginx -t
```

Mặc định proxy bind `127.0.0.1:80` theo URL yêu cầu trong đề. Nếu cổng 80 bận:

```sh
PROXY_PORT=18083 docker compose -p storex9321 up -d --build --wait
curl http://localhost:18083/users/
```

Đề không cung cấp image `storex-user:latest` và `storex-product:latest`. Thư mục `backend/` cung cấp HTTP service mẫu bằng Python để tự build hai image này; response JSON trả tên service, path và query thực nhận để chứng minh proxy hoạt động. Đây là backend mẫu kiểm chứng định tuyến, không phải mã nguồn StoreX được cung cấp bởi đề.

## Kiểm chứng thực tế

```sh
./verify.sh
# Nếu đổi cổng:
PROXY_PORT=18083 ./verify.sh
```

Script kiểm tra cú pháp Nginx, cả hai route, path lồng nhau, query string, redirect dấu `/`, route không tồn tại và backend không có host port mapping. Kết quả JSON và log nằm trong `evidence/`.

## Dừng

```sh
docker compose -p storex9321 down
```
