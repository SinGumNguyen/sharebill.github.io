# ShareBill – bản hoàn chỉnh để đưa lên GitHub Pages

Bộ này giữ lại giao diện và nghiệp vụ ShareBill hiện có: Tổng quan, Khoản chi, Đối soát, Thành viên, Nhóm của tôi, xuất CSV; đồng thời bổ sung đăng ký/đăng nhập, đồng bộ dữ liệu đám mây và phân quyền User/Admin.

## Những gì hoạt động
- Đăng ký và đăng nhập bằng email/mật khẩu (Supabase Auth).
- User: tạo nhiều nhóm, thêm thành viên, ghi khoản chi, chia đều, xem số dư, xác nhận thanh toán, xuất CSV.
- Dữ liệu nhóm và khoản chi được đồng bộ vào tài khoản trên Supabase, không chỉ nằm trong trình duyệt; bộ nhớ đệm trên trình duyệt được tách theo tài khoản.
- Admin: xem danh sách tài khoản, gán gói Free/Premium/Business, khóa/mở khóa.
- Admin được cấp quyền thủ công trong database, user không thể tự cấp quyền Admin từ giao diện.
- Giao diện chạy tĩnh trên GitHub Pages, không cần Node.js.

## Bạn cần làm đúng 4 bước (không thể bỏ qua)
GitHub Pages không cung cấp database hay hệ thống tài khoản. Vì vậy cần tạo một dịch vụ backend/database. Bộ này dùng Supabase (có gói miễn phí). Mỗi dự án Supabase có URL và public anon key riêng của chủ tài khoản; không thể tạo thay bạn vì cần quyền truy cập tài khoản của bạn.

### 1. Tạo database Supabase
1. Mở https://supabase.com/ và tạo tài khoản/project.
2. Vào SQL Editor → New query.
3. Mở `supabase-setup.sql`, sao chép toàn bộ nội dung, dán vào SQL Editor và bấm Run.
4. Vào Project Settings → API (hoặc Data API), lấy Project URL và anon/public key.

### 2. Điền cấu hình
Mở `index.html`, tìm:
```js
const SB_URL = "YOUR_SUPABASE_URL";
const SB_ANON_KEY = "YOUR_SUPABASE_ANON_KEY";
```
Thay hai giá trị bằng URL và anon/public key của project Supabase. Chỉ dùng anon/public key. Tuyệt đối không đưa `service_role` key hoặc mật khẩu database vào HTML/GitHub.

### 3. Tạo tài khoản Admin
1. Đưa website lên tạm hoặc mở bằng Live Server.
2. Đăng ký tài khoản bằng email của bạn và xác nhận email nếu được yêu cầu.
3. Vào Supabase → SQL Editor, chạy lệnh (đổi email thành email vừa đăng ký):
```sql
update public.profiles set role='admin' where email='email-cua-ban@example.com';
```
4. Đăng xuất rồi đăng nhập lại. Mục Quản trị sẽ hiện với tài khoản Admin.

### 4. Đưa website lên GitHub Pages
1. Tạo repository mới trên GitHub.
2. Upload `index.html`, `supabase-setup.sql`, `README.md` vào thư mục gốc.
3. Mở Settings → Pages.
4. Chọn Deploy from a branch → branch `main` → folder `/ (root)` → Save.
5. Chờ GitHub cấp địa chỉ website và truy cập.

## Lưu ý quan trọng
- Không thể có đăng nhập thật, nhiều người dùng, dữ liệu chung và phân quyền an toàn chỉ với một file HTML trên GitHub Pages. Supabase là phần backend/database bắt buộc.
- Không commit `service_role` key, database password hay thông tin bí mật.
- Gói Premium/Business hiện là quyền lợi do Admin gán. Chưa có cổng thanh toán, hóa đơn, tự gia hạn hay xác thực thanh toán.
- Phần chia khoản chi hiện đang chia đều cho các thành viên được chọn.
- Thành viên trong một nhóm hiện là tên thành viên do người tạo nhóm nhập; chưa phải lời mời tài khoản khác cùng cộng tác trực tiếp.
- Đây là bản MVP triển khai được, chưa phải hệ thống đã kiểm thử bảo mật độc lập cho quy mô thương mại.
