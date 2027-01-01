-- MentorLync: run in Supabase > SQL Editor on a new project.

create table public.experts (
  id uuid primary key references auth.users on delete cascade,
  name text not null check (length(name) between 1 and 80),
  headline text not null default '',
  bio text not null default '',
  updated_at timestamptz not null default now()
);

create table public.session_requests (
  id uuid primary key default gen_random_uuid(),
  seeker_id uuid not null references auth.users on delete cascade,
  expert_id uuid not null references public.experts on delete cascade,
  seeker_name text not null default '',
  expert_name text not null default '',
  topic text not null check (length(topic) between 1 and 500),
  status text not null default 'pending' check (status in ('pending', 'accepted', 'declined')),
  created_at timestamptz not null default now(),
  check (seeker_id <> expert_id)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.session_requests on delete cascade,
  sender_id uuid not null references auth.users on delete cascade,
  body text not null check (length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);

alter table public.experts enable row level security;
alter table public.session_requests enable row level security;
alter table public.messages enable row level security;

create policy experts_read on public.experts for select to authenticated using (true);
create policy experts_insert on public.experts for insert to authenticated with check (id = auth.uid());
create policy experts_update on public.experts for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy requests_read on public.session_requests for select to authenticated
  using (auth.uid() in (seeker_id, expert_id));
create policy requests_insert on public.session_requests for insert to authenticated
  with check (seeker_id = auth.uid() and status = 'pending');
create policy requests_answer on public.session_requests for update to authenticated
  using (expert_id = auth.uid()) with check (expert_id = auth.uid());
-- The expert may change only the status.
revoke update on public.session_requests from authenticated;
grant update (status) on public.session_requests to authenticated;

create policy messages_read on public.messages for select to authenticated using (
  exists (select 1 from public.session_requests r
          where r.id = request_id and auth.uid() in (r.seeker_id, r.expert_id)));
create policy messages_send on public.messages for insert to authenticated with check (
  sender_id = auth.uid() and exists (
    select 1 from public.session_requests r
    where r.id = request_id and r.status = 'accepted' and auth.uid() in (r.seeker_id, r.expert_id)));

alter publication supabase_realtime add table public.messages;
