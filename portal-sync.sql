-- Public demo login mode for the GNIOT Library Portal.
-- Anyone can read and edit the shared library state. Demo credentials are only a UI gate.
create table if not exists public.portal_sync_state (
  key text primary key check (key in ('gniot_portal_html_v1', 'gniot_portal_members_v1')),
  value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid not null references auth.users(id),
  origin text not null
);

alter table public.portal_sync_state enable row level security;

grant select, insert, update, delete on public.portal_sync_state to authenticated;

drop policy if exists "signed in users can sync portal state" on public.portal_sync_state;
drop policy if exists "anonymous visitors can sync portal state" on public.portal_sync_state;
create policy "anonymous visitors can sync portal state"
  on public.portal_sync_state
  for all
  to authenticated
  using (true)
  with check (true);

do $$
begin
  alter publication supabase_realtime add table public.portal_sync_state;
exception
  when duplicate_object then null;
end $$;
