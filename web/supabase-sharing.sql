-- Pastel calendar: SHARING update
-- Run this ONCE in Supabase > SQL Editor, after supabase-setup.sql.
-- It lets you invite people by email. They can view and edit your whole calendar.
-- Safe to run again: it replaces the old rules with the new ones.

-- 1. Who you shared your calendar with
create table if not exists public.calendar_shares (
  owner_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  owner_email  text not null,
  member_email text not null check (member_email = lower(member_email)),
  created_at   timestamptz not null default now(),
  primary key (owner_id, member_email)
);

grant select, insert, delete on public.calendar_shares to authenticated;
alter table public.calendar_shares enable row level security;

drop policy if exists "Owner sees own shares"     on public.calendar_shares;
drop policy if exists "Member sees shares to them" on public.calendar_shares;
drop policy if exists "Owner adds shares"         on public.calendar_shares;
drop policy if exists "Owner removes shares"      on public.calendar_shares;

create policy "Owner sees own shares" on public.calendar_shares
  for select to authenticated using ((select auth.uid()) = owner_id);
create policy "Member sees shares to them" on public.calendar_shares
  for select to authenticated using (member_email = lower((select auth.jwt()) ->> 'email'));
create policy "Owner adds shares" on public.calendar_shares
  for insert to authenticated
  with check ((select auth.uid()) = owner_id and owner_email = lower((select auth.jwt()) ->> 'email'));
create policy "Owner removes shares" on public.calendar_shares
  for delete to authenticated using ((select auth.uid()) = owner_id);

-- 2. One check used everywhere: "is this my calendar, or was it shared with me?"
create or replace function public.can_use_calendar(owner text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select owner = (select auth.uid())::text
      or exists (
        select 1 from public.calendar_shares s
        where s.owner_id::text = owner
          and s.member_email = lower((select auth.jwt()) ->> 'email')
      );
$$;
revoke all on function public.can_use_calendar(text) from public;
grant execute on function public.can_use_calendar(text) to authenticated;

-- 3. Calendar days: you and the people you invited
drop policy if exists "Read own days"   on public.calendar_days;
drop policy if exists "Add own days"    on public.calendar_days;
drop policy if exists "Change own days" on public.calendar_days;
drop policy if exists "Delete own days" on public.calendar_days;
drop policy if exists "Read shared days"   on public.calendar_days;
drop policy if exists "Add shared days"    on public.calendar_days;
drop policy if exists "Change shared days" on public.calendar_days;
drop policy if exists "Delete shared days" on public.calendar_days;

create policy "Read shared days" on public.calendar_days
  for select to authenticated using (public.can_use_calendar(user_id::text));
create policy "Add shared days" on public.calendar_days
  for insert to authenticated with check (public.can_use_calendar(user_id::text));
create policy "Change shared days" on public.calendar_days
  for update to authenticated using (public.can_use_calendar(user_id::text)) with check (public.can_use_calendar(user_id::text));
create policy "Delete shared days" on public.calendar_days
  for delete to authenticated using (public.can_use_calendar(user_id::text));

-- 4. Photos: you and the people you invited
drop policy if exists "Read own photos"   on storage.objects;
drop policy if exists "Upload own photos" on storage.objects;
drop policy if exists "Change own photos" on storage.objects;
drop policy if exists "Delete own photos" on storage.objects;
drop policy if exists "Read shared photos"   on storage.objects;
drop policy if exists "Upload shared photos" on storage.objects;
drop policy if exists "Change shared photos" on storage.objects;
drop policy if exists "Delete shared photos" on storage.objects;

create policy "Read shared photos" on storage.objects
  for select to authenticated
  using (bucket_id = 'photos' and public.can_use_calendar((storage.foldername(name))[1]));
create policy "Upload shared photos" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'photos' and public.can_use_calendar((storage.foldername(name))[1]));
create policy "Change shared photos" on storage.objects
  for update to authenticated
  using (bucket_id = 'photos' and public.can_use_calendar((storage.foldername(name))[1]));
create policy "Delete shared photos" on storage.objects
  for delete to authenticated
  using (bucket_id = 'photos' and public.can_use_calendar((storage.foldername(name))[1]));
