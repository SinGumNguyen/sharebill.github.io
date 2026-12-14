-- SHAREBILL: chạy trong Supabase > SQL Editor.
-- Script tương thích với schema profiles/user_data của phiên bản ShareBill trước.
-- Có thể chạy lại: các bảng/policy/trigger được tạo hoặc thay thế an toàn.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  full_name text,
  role text not null default 'user' check (role in ('user','admin')),
  plan text not null default 'Free' check (plan in ('Free','Premium','Business')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{"groups":[],"current":null}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.user_data enable row level security;

-- Chỉ Admin đang hoạt động mới có quyền quản trị.
create or replace function public.sharebill_is_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and is_active = true
  );
$$;

-- Người dùng bị khóa sẽ mất quyền truy cập dữ liệu đám mây ngay cả khi phiên đăng nhập còn mở.
create or replace function public.sharebill_is_active_user()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and is_active = true
  );
$$;

revoke all on function public.sharebill_is_admin() from public;
revoke all on function public.sharebill_is_active_user() from public;
grant execute on function public.sharebill_is_admin() to authenticated;
grant execute on function public.sharebill_is_active_user() to authenticated;

-- Profiles: user đọc hồ sơ của mình; Admin đang hoạt động đọc và cập nhật được tất cả.
drop policy if exists "profile self read" on public.profiles;
create policy "profile self read" on public.profiles
for select to authenticated using (auth.uid() = id);

drop policy if exists "profile admin read" on public.profiles;
create policy "profile admin read" on public.profiles
for select to authenticated using (public.sharebill_is_admin());

drop policy if exists "profile admin update" on public.profiles;
create policy "profile admin update" on public.profiles
for update to authenticated using (public.sharebill_is_admin())
with check (public.sharebill_is_admin());

-- Mỗi user chỉ đọc/ghi dữ liệu của chính mình và phải đang hoạt động.
drop policy if exists "user data own all" on public.user_data;
create policy "user data own all" on public.user_data
for all to authenticated
using (auth.uid() = user_id and public.sharebill_is_active_user())
with check (auth.uid() = user_id and public.sharebill_is_active_user());

drop policy if exists "admin data read" on public.user_data;
create policy "admin data read" on public.user_data
for select to authenticated using (public.sharebill_is_admin());

-- Tạo profile và vùng dữ liệu mặc định sau khi đăng ký Auth.
create or replace function public.sharebill_new_user()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  insert into public.profiles(id,email,full_name)
  values(new.id,new.email,coalesce(new.raw_user_meta_data->>'full_name',''))
  on conflict (id) do nothing;
  insert into public.user_data(user_id,data)
  values(new.id,'{"groups":[],"current":null}'::jsonb)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists sharebill_auth_user_created on auth.users;
create trigger sharebill_auth_user_created
after insert on auth.users
for each row execute procedure public.sharebill_new_user();

-- CẤP ADMIN: chỉ chủ dự án chạy thủ công sau khi tài khoản đã đăng ký.
-- update public.profiles set role='admin' where email='email-cua-ban@example.com';
