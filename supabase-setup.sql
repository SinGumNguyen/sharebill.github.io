-- SHAREBILL: chạy toàn bộ script trong Supabase > SQL Editor
-- Auth profile + cloud app data + Row Level Security.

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

-- Hàm security-definer tránh lỗi RLS recursion khi kiểm tra vai trò Admin.
create or replace function public.sharebill_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

-- Profiles: user đọc hồ sơ của mình, admin đọc tất cả.
drop policy if exists "profile self read" on public.profiles;
create policy "profile self read" on public.profiles for select to authenticated
using (auth.uid() = id);

drop policy if exists "profile admin read" on public.profiles;
create policy "profile admin read" on public.profiles for select to authenticated
using (public.sharebill_is_admin());

-- Chỉ Admin được cập nhật hồ sơ, gói và trạng thái.
drop policy if exists "profile admin update" on public.profiles;
create policy "profile admin update" on public.profiles for update to authenticated
using (public.sharebill_is_admin())
with check (public.sharebill_is_admin());

-- User chỉ thao tác dữ liệu của mình; Admin được đọc để tổng hợp khi cần.
drop policy if exists "user data own all" on public.user_data;
create policy "user data own all" on public.user_data for all to authenticated
using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "admin data read" on public.user_data;
create policy "admin data read" on public.user_data for select to authenticated
using (public.sharebill_is_admin());

-- Tạo hồ sơ và vùng dữ liệu mặc định khi đăng ký.
create or replace function public.sharebill_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles(id,email,full_name)
  values(new.id,new.email,coalesce(new.raw_user_meta_data->>'full_name',''));
  insert into public.user_data(user_id,data) values(new.id,'{"groups":[],"current":null}'::jsonb);
  return new;
end;
$$;

drop trigger if exists sharebill_auth_user_created on auth.users;
create trigger sharebill_auth_user_created after insert on auth.users
for each row execute procedure public.sharebill_new_user();

-- TẠO ADMIN: sau khi đăng ký tài khoản bằng giao diện, thay email bên dưới.
-- Chỉ chạy trong SQL Editor của chủ project:
-- update public.profiles set role='admin' where email='email-cua-ban@example.com';
