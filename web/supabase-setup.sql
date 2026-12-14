-- Pastel calendar: Supabase setup
-- Paste all of this into Supabase > SQL Editor and press "Run".

-- 1. A table for your calendar days (one row per person per day)
create table if not exists public.calendar_days (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  day        date not null,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

grant select, insert, update, delete on public.calendar_days to authenticated;

-- 2. Each person can only see and change their own days
alter table public.calendar_days enable row level security;

create policy "Read own days" on public.calendar_days
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "Add own days" on public.calendar_days
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "Change own days" on public.calendar_days
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "Delete own days" on public.calendar_days
  for delete to authenticated using ((select auth.uid()) = user_id);

-- 3. A private place for photos
insert into storage.buckets (id, name, public)
values ('photos', 'photos', false)
on conflict (id) do nothing;

-- 4. Each person can only see and change photos in their own folder
create policy "Read own photos" on storage.objects
  for select to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Upload own photos" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Change own photos" on storage.objects
  for update to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Delete own photos" on storage.objects
  for delete to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
