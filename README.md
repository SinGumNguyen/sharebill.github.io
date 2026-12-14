# ShareBill – bản đăng nhập Supabase (dùng dự án cũ)

Bản này giữ các chức năng chính của ShareBill: tổng quan, khoản chi, chia đều, đối soát, xác nhận thanh toán, thành viên, nhóm và xuất CSV. Bổ sung đăng ký/đăng nhập, đồng bộ dữ liệu theo tài khoản và trang quản trị User/Admin.

## Cấu hình đã điền

Website đã được cấu hình để kết nối dự án Supabase cũ:

- Project URL: `https://zsxrxwajyquwtrhwcurg.supabase.co`
- Dùng publishable key ở phía trình duyệt (không chứa service-role key).

Nếu dự án cũ đã có bảng `profiles` và `user_data`, hãy kiểm tra schema trước. File `supabase-setup.sql` là script tạo/cập nhật bảng, trigger và RLS tương thích với cấu trúc đó. Chạy trong Supabase → SQL Editor. Nếu đã có dữ liệu, không xóa bảng hoặc reset project.

## Cách triển khai

1. Giải nén thư mục.
2. Mở Supabase của dự án cũ → SQL Editor.
3. Sao lưu dữ liệu hiện có; sau đó chạy `supabase-setup.sql` để đồng bộ policy và trigger. Không xóa dữ liệu hiện có.
4. Đăng ký tài khoản qua website.
5. Để cấp quyền Admin, chủ dự án chạy lệnh sau trong SQL Editor, thay email bằng email đã đăng ký:

   ```sql
   update public.profiles set role='admin' where email='email-cua-ban@example.com';
   ```

6. Đăng xuất rồi đăng nhập lại để tải quyền mới.
7. Đưa `index.html` lên GitHub repository và bật Settings → Pages → Deploy from a branch → `main` → `/ (root)`.

## Gói dịch vụ

- Free: 0đ.
- Premium: 29.000đ/tháng.
- Business: 99.000đ/tháng.

Hiện tại Admin có thể gán gói cho tài khoản trong trang Quản trị. Chưa tích hợp thanh toán thật, tự gia hạn hay xác thực giao dịch; không có nút nào giả lập thanh toán thành công.

## Giới hạn hiện tại cần biết

- Dữ liệu nhóm được lưu theo tài khoản tạo nhóm. Thành viên thêm trong nhóm hiện là tên thành viên để chia chi phí, chưa phải tài khoản khác đăng nhập cùng cộng tác trong một nhóm.
- Mỗi tài khoản có vùng dữ liệu riêng trên Supabase.
- Đây là bản MVP. Cần kiểm thử thực tế trong Supabase cũ trước khi đưa vào sử dụng rộng rãi.
- Không đưa `service_role` key, mật khẩu database hoặc thông tin bí mật lên GitHub.
