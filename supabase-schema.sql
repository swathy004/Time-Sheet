-- ==========================================================================
-- TimeForge — Supabase schema
-- Run this once in your Supabase project's SQL Editor (Database > SQL Editor).
-- ==========================================================================

create table if not exists public.user_data (
  user_id        uuid primary key references auth.users(id) on delete cascade,
  timelog_logs   jsonb not null default '{}'::jsonb,
  timelog_theme  text  not null default 'dark',
  habit_habits   jsonb not null default '[]'::jsonb,
  updated_at     timestamptz not null default now()
);

-- Row Level Security: every user can only ever read/write their own row.
alter table public.user_data enable row level security;

drop policy if exists "Users can view their own data"   on public.user_data;
drop policy if exists "Users can insert their own data" on public.user_data;
drop policy if exists "Users can update their own data" on public.user_data;

create policy "Users can view their own data"
  on public.user_data for select
  using (auth.uid() = user_id);

create policy "Users can insert their own data"
  on public.user_data for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own data"
  on public.user_data for update
  using (auth.uid() = user_id);

-- Automatically create an empty row the moment someone signs up, so the
-- app never has to worry about "no row yet" on first save.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.user_data (user_id) values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
