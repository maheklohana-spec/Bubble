-- Apply once to a fresh Supabase project.
create table public.pairs(
 id uuid primary key default gen_random_uuid(),
 sender uuid not null default auth.uid() references auth.users on delete cascade,
 recipient uuid not null references auth.users on delete cascade,
 accepted boolean not null default false,
 created_at timestamptz not null default now(),check(sender<>recipient));
create unique index pair_unique on public.pairs(least(sender,recipient),greatest(sender,recipient));
alter table public.pairs enable row level security;
revoke all on public.pairs from public,anon,authenticated;
grant select,delete,insert(recipient),update(accepted) on public.pairs to authenticated;
create policy members on public.pairs for select to authenticated using(auth.uid() in(sender,recipient));
create policy invite on public.pairs for insert to authenticated with check(sender=auth.uid() and not accepted);
create policy consent on public.pairs for update to authenticated using(recipient=auth.uid() and not accepted) with check(recipient=auth.uid() and accepted);
create policy revoke_pair on public.pairs for delete to authenticated using(auth.uid() in(sender,recipient));

create table public.journeys(
 id uuid primary key default gen_random_uuid(),
 pair_id uuid not null references public.pairs on delete cascade,
 owner_id uuid not null default auth.uid() references auth.users on delete cascade,
 kind text not null check(kind in ('walk','session','sos')),
 destination text check(length(destination)<=150),
 started_at timestamptz not null default now(),
 expires_at timestamptz not null,
 lat double precision check(lat between -90 and 90),
 lng double precision check(lng between -180 and 180),
 located_at timestamptz,
 check((lat is null)=(lng is null)),
 check(expires_at>started_at and expires_at<=started_at+interval '12 hours'));
alter table public.journeys enable row level security;
revoke all on public.journeys from public,anon,authenticated;
grant select,delete,insert(pair_id,kind,destination,expires_at),update(lat,lng) on public.journeys to authenticated;
create policy start_session on public.journeys for insert to authenticated with check(owner_id=auth.uid() and exists(select 1 from public.pairs p where p.id=pair_id and p.accepted and auth.uid() in(p.sender,p.recipient)));
create policy active_only on public.journeys for select to authenticated using(expires_at>now() and exists(select 1 from public.pairs p where p.id=pair_id and p.accepted and auth.uid() in(p.sender,p.recipient)));
create policy share on public.journeys for update to authenticated using(owner_id=auth.uid() and expires_at>now()) with check(owner_id=auth.uid() and expires_at>now());
create policy stop_session on public.journeys for delete to authenticated using(exists(select 1 from public.pairs p where p.id=pair_id and auth.uid() in(p.sender,p.recipient)));
create function public.stamp_position() returns trigger language plpgsql set search_path='' as $$
begin new.located_at=case when new.lat is null then null else now() end;return new;end $$;
create trigger stamp before update on public.journeys for each row execute function public.stamp_position();

create table public.devices(user_id uuid primary key default auth.uid() references auth.users on delete cascade, token text unique not null check(length(token) between 20 and 4096));
alter table public.devices enable row level security;
revoke all on public.devices from public,anon,authenticated;
grant select,insert,update,delete on public.devices to authenticated;
create policy own_device on public.devices for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());

create table public.notices(
 id uuid primary key default gen_random_uuid(),pair_id uuid not null references public.pairs on delete cascade,
 journey_id uuid not null, sender uuid not null,recipient uuid not null,
 kind text not null,created_at timestamptz not null default now(),
 state text not null default 'queued', acknowledged_at timestamptz,
 unique(journey_id,kind));
alter table public.notices enable row level security;
revoke all on public.notices from public,anon,authenticated;
grant select on public.notices to authenticated;
create policy read_own on public.notices for select to authenticated using(auth.uid() in(sender,recipient));
create function public.ack_notice(n uuid) returns void language sql security definer set search_path='' as $$
 update public.notices set acknowledged_at=now() where id=n and recipient=auth.uid() and acknowledged_at is null;
$$;
revoke all on function public.ack_notice(uuid) from public,anon;
grant execute on function public.ack_notice(uuid) to authenticated;

create function public.enqueue_notice() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if (select count(*) from public.notices where sender=new.owner_id and created_at>now()-interval '5 minutes')>=12 then raise exception 'Too many requests';end if;
 insert into public.notices(pair_id,journey_id,sender,recipient,kind)
 select id,new.id,new.owner_id,case when sender=new.owner_id then recipient else sender end,new.kind from public.pairs where id=new.pair_id and accepted;
 return new;
end $$;
create trigger enqueue after insert on public.journeys for each row execute function public.enqueue_notice();
create function public.claim_notices() returns setof public.notices language plpgsql security definer set search_path='' as $$
begin
 with expired as (delete from public.journeys where expires_at<=now() returning *)
 insert into public.notices(pair_id,journey_id,sender,recipient,kind)
 select e.pair_id,e.id,e.owner_id,case when p.sender=e.owner_id then p.recipient else p.sender end,'overdue'
 from expired e join public.pairs p on p.id=e.pair_id where e.kind='walk' and e.expires_at>now()-interval '15 minutes' on conflict do nothing;
 delete from public.notices where created_at<now()-interval '24 hours';
 update public.notices set state='expired' where state='queued' and created_at<now()-interval '10 minutes';
 return query update public.notices set state='dispatching' where id in
 (select n.id from public.notices n where n.state='queued' order by created_at limit 25 for update skip locked) returning *;
end $$;
revoke all on function public.claim_notices() from public,anon,authenticated;
grant execute on function public.claim_notices() to service_role;
grant all on public.devices,public.notices,public.journeys,public.pairs to service_role;
alter publication supabase_realtime add table public.notices;
