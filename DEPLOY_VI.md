# Đưa ChatVN lên Fly.io (Windows PowerShell)

## Nội dung gói
- `app.py`: bản ChatVN hiện tại, có admin duyệt báo cáo thủ công.
- `Dockerfile`: chạy ứng dụng bằng Gunicorn trên cổng 8080.
- `requirements.txt`: Flask và Gunicorn.
- `fly.toml`: cấu hình HTTPS, vùng Singapore và Fly Volume lưu SQLite tại `/data/chat.db`.

## 1. Cài Fly CLI và đăng nhập
Mở PowerShell, cài Fly CLI theo hướng dẫn chính thức: https://fly.io/docs/flyctl/install/

Sau đó chạy:

```powershell
fly auth login
```

## 2. Giải nén và chọn tên ứng dụng
Giải nén gói này vào một thư mục, mở PowerShell tại thư mục có `app.py` và `fly.toml`.

Mở `fly.toml`, đổi:

```toml
app = "chatvn-doi-ten-unique"
```

thành tên chưa ai dùng, ví dụ `chatvn-khanh-2026`. Tên này sẽ trở thành địa chỉ `https://TEN-APP.fly.dev`.

## 3. Tạo app và ổ dữ liệu bền vững
Thay `TEN-APP` bằng đúng tên bạn đã ghi trong `fly.toml`:

```powershell
fly apps create TEN-APP
fly volumes create chatvn_data --region sin --size 1 --app TEN-APP
```

Volume rất quan trọng: hệ thống lưu tài khoản, bài viết, tin nhắn và báo cáo trong SQLite ở `/data/chat.db`. Không bỏ bước này.

## 4. Đặt mật khẩu admin và SECRET_KEY
Chọn mật khẩu admin mạnh, không dùng mật khẩu ví dụ. Chạy trong PowerShell:

```powershell
$secret = python -c "import secrets; print(secrets.token_hex(32))"
fly secrets set SECRET_KEY=$secret ADMIN_PASSWORD="THAY_BANG_MAT_KHAU_ADMIN_MANH" --app TEN-APP
```

Thực hiện bước này trước lần khởi động đầu tiên để tài khoản `admin` được tạo với mật khẩu bạn chọn. Nếu cơ sở dữ liệu đã có tài khoản admin, `ADMIN_PASSWORD` không tự ghi đè mật khẩu đang lưu.

## 5. Triển khai

```powershell
fly deploy --app TEN-APP
```

Kiểm tra trạng thái và nhật ký:

```powershell
fly status --app TEN-APP
fly logs --app TEN-APP
fly apps open --app TEN-APP
```

Khi triển khai thành công, mở `https://TEN-APP.fly.dev`.

## 6. Cập nhật code sau này
Chép `app.py` bản mới vào thư mục deploy, rồi chạy:

```powershell
fly deploy --app TEN-APP
```

## Lưu ý quan trọng về SQLite
- Cấu hình này chỉ chạy **một Machine** để tránh mỗi máy có một SQLite database riêng. Không chạy `fly scale count 2` với cấu hình SQLite/volume hiện tại.
- Fly Volume giúp dữ liệu tồn tại qua deploy/restart nhưng không thay thế sao lưu. Hãy tải bản sao lưu database định kỳ.
- Gói này không chứa `chat.db` cũ vì file database chưa được cung cấp cùng mã nguồn. Lần chạy đầu sẽ tạo database mới. Nếu cần giữ tài khoản/bài viết/tin nhắn hiện tại, hãy sao lưu và chuyển `chat.db` cũ vào volume `/data` trước khi cho thành viên sử dụng.
- Đây là cấu hình phù hợp để đưa bản thử nghiệm/ít lưu lượng lên internet. Nếu cần HA hoặc nhiều máy, nên chuyển SQLite sang database dùng chung (ví dụ Managed PostgreSQL) trước.
- `ANTHROPIC_API_KEY` chỉ cần đặt bằng `fly secrets set` nếu bạn chủ động sử dụng tính năng AI còn trong mã nguồn; quy trình admin duyệt thủ công vẫn là quyết định cuối cùng.
