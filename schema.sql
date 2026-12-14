-- Reception Performance: run this whole file once in Supabase > SQL Editor
create table teams(id uuid primary key default gen_random_uuid(), name text not null, color text default '#0f766e', sort int default 0);
create table members(id uuid primary key default gen_random_uuid(), team_id uuid references teams on delete cascade, name text not null, leader boolean default false, photo text default '');
create table tasks(id uuid primary key default gen_random_uuid(), title text not null, cat text not null, freq text not null, to_id text default 'all');
create table scores(member_id uuid references members on delete cascade, month text, checkin int default 0, engage int default 0, m_google int default 0, m_tripadvisor int default 0, m_other int default 0, m_booking int default 0, primary key(member_id,month));
create table done(key text primary key, member_id uuid references members on delete cascade, ts timestamptz default now());
create table profiles(id uuid primary key references auth.users on delete cascade, email text, role text default 'viewer', team_id uuid references teams on delete set null);

create function my_role() returns text language sql security definer stable as $$ select role from profiles where id=auth.uid() $$;
create function my_team() returns uuid language sql security definer stable as $$ select team_id from profiles where id=auth.uid() $$;
create function on_signup() returns trigger language plpgsql security definer as $$ begin insert into profiles(id,email) values(new.id,new.email); return new; end $$;
create trigger t_signup after insert on auth.users for each row execute function on_signup();

alter table teams enable row level security; alter table members enable row level security; alter table tasks enable row level security;
alter table scores enable row level security; alter table done enable row level security; alter table profiles enable row level security;

-- Everyone (even signed out) can view the dashboard. Delete the "anon" part of these 5 policies to require login to view.
create policy r_teams on teams for select to anon,authenticated using (true);
create policy r_members on members for select to anon,authenticated using (true);
create policy r_tasks on tasks for select to anon,authenticated using (true);
create policy r_scores on scores for select to anon,authenticated using (true);
create policy r_done on done for select to anon,authenticated using (true);
-- Operations edits everything
create policy o_teams on teams for all to authenticated using (my_role()='ops') with check (my_role()='ops');
create policy o_members on members for all to authenticated using (my_role()='ops') with check (my_role()='ops');
create policy o_tasks on tasks for all to authenticated using (my_role()='ops') with check (my_role()='ops');
create policy o_scores on scores for all to authenticated using (my_role()='ops') with check (my_role()='ops');
create policy o_done on done for all to authenticated using (my_role()='ops') with check (my_role()='ops');
-- Team leaders score and tick tasks for their own team only
create policy l_scores on scores for all to authenticated
 using (my_role()='leader' and exists(select 1 from members m where m.id=member_id and m.team_id=my_team()))
 with check (my_role()='leader' and exists(select 1 from members m where m.id=member_id and m.team_id=my_team()));
create policy l_done on done for all to authenticated
 using (my_role()='leader' and exists(select 1 from members m where m.id=member_id and m.team_id=my_team()))
 with check (my_role()='leader' and exists(select 1 from members m where m.id=member_id and m.team_id=my_team()));
-- Profiles: read your own, operations reads and edits all
create policy p_self on profiles for select to authenticated using (id=auth.uid() or my_role()='ops');
create policy p_ops on profiles for update to authenticated using (my_role()='ops') with check (my_role()='ops');

alter publication supabase_realtime add table teams,members,tasks,scores,done;

-- Your teams
with t as (insert into teams(name,color,sort) values ('One Team, One Goal','#0f766e',1),('The 5.5 Girls 🌸','#be4b7a',2),('Team Farida','#b45309',3),('Team Ahmed','#2563eb',4) returning id,name)
insert into members(team_id,name,leader) select t.id,v.n,v.l from t join (values
('One Team, One Goal','Tarek',true),('One Team, One Goal','Pavan',false),('One Team, One Goal','Mimsha',false),
('The 5.5 Girls 🌸','Hezel',true),('The 5.5 Girls 🌸','Navoda',false),('The 5.5 Girls 🌸','Teddy',false),
('Team Farida','Farida',true),('Team Farida','Shihani',false),('Team Farida','Rewis',false),
('Team Ahmed','Ahmed',true),('Team Ahmed','Rizwan',false)) v(tn,n,l) on v.tn=t.name;
