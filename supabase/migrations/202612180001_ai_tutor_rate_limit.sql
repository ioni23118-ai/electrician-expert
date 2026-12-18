create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to service_role;

create table if not exists private.ai_tutor_rate_limits (
  client_fingerprint text not null check (length(client_fingerprint) = 64),
  bucket_start timestamptz not null,
  request_count integer not null default 1 check (request_count > 0),
  primary key (client_fingerprint, bucket_start)
);

revoke all on table private.ai_tutor_rate_limits from public, anon, authenticated;
grant select, insert, update, delete on table private.ai_tutor_rate_limits to service_role;

create or replace function private.consume_ai_tutor_quota(p_client_fingerprint text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_bucket timestamptz;
begin
  if p_client_fingerprint is null or length(p_client_fingerprint) <> 64
     or p_client_fingerprint !~ '^[0-9a-f]{64}$' then
    return false;
  end if;

  v_bucket := date_trunc('hour', now())
    + floor(date_part('minute', now()) / 10) * interval '10 minutes';

  insert into private.ai_tutor_rate_limits(client_fingerprint, bucket_start, request_count)
  values (p_client_fingerprint, v_bucket, 1)
  on conflict (client_fingerprint, bucket_start)
  do update set request_count = private.ai_tutor_rate_limits.request_count + 1
  where private.ai_tutor_rate_limits.request_count < 8;

  if not found then
    return false;
  end if;

  delete from private.ai_tutor_rate_limits
  where bucket_start < now() - interval '2 days';

  return true;
end;
$$;

revoke all on function private.consume_ai_tutor_quota(text) from public, anon, authenticated;
grant execute on function private.consume_ai_tutor_quota(text) to service_role;

create or replace function public.consume_ai_tutor_quota(p_client_fingerprint text)
returns boolean
language sql
security definer
set search_path = ''
as $$
  select private.consume_ai_tutor_quota(p_client_fingerprint);
$$;

revoke all on function public.consume_ai_tutor_quota(text) from public, anon, authenticated;
grant execute on function public.consume_ai_tutor_quota(text) to service_role;
