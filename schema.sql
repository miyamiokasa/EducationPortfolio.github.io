-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run.
-- If you register the owner account with a different email, change it in the 2 policies below.

create table if not exists public.profile (
  id        int primary key default 1 check (id = 1),   -- one row only
  name      text not null default '',
  school    text not null default '',
  email     text not null default '',
  phone     text not null default '',
  github    text not null default '',
  linkedin  text not null default '',
  note      text not null default '',
  focus     text[] not null default '{}'
);

create table if not exists public.projects (
  id          bigint generated always as identity primary key,
  title       text not null,
  description text not null default '',
  tools       text not null default '',
  status      text not null default 'In progress'
              check (status in ('Completed','In progress','Planned')),
  year        text not null default '',
  link        text check (link is null or link ~ '^https://'),
  created_at  timestamptz not null default now()
);

alter table public.profile  enable row level security;
alter table public.projects enable row level security;

-- Everyone can read
create policy "public read profile"  on public.profile  for select to anon, authenticated using (true);
create policy "public read projects" on public.projects for select to anon, authenticated using (true);

-- Only the owner (by login email) can add, edit or delete
create policy "owner write profile" on public.profile for all to authenticated
  using      ((select auth.jwt() ->> 'email') = 'meriem.hamioud@univ-constantine2.dz')
  with check ((select auth.jwt() ->> 'email') = 'meriem.hamioud@univ-constantine2.dz');

create policy "owner write projects" on public.projects for all to authenticated
  using      ((select auth.jwt() ->> 'email') = 'meriem.hamioud@univ-constantine2.dz')
  with check ((select auth.jwt() ->> 'email') = 'meriem.hamioud@univ-constantine2.dz');

-- Starting content
insert into public.profile (id, name, school, email, phone, github, linkedin, focus)
values (1, 'Meriem Hamioud', 'Université Constantine 2 – Abdelhamid Mehri',
        'meriem.hamioud@univ-constantine2.dz', '0793673041',
        'https://github.com/miyamiokasa',
        'https://www.linkedin.com/in/miyami-okasa-a1564141b/',
        array['AI for network management','Anomaly detection','AI and cybersecurity','AI and IoT networks'])
on conflict (id) do nothing;

insert into public.projects (title, description, tools, status)
values ('Intelligent network monitoring with AI',
        'A machine-learning model that flags abnormal network behaviour from latency and packet-loss measurements, with the results shown on a dashboard.',
        'Python, Machine Learning', 'Planned');
