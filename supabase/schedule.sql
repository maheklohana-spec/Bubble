-- Run with pg_cron and pg_net enabled after storing bubble_dispatch_url
-- and bubble_dispatch_secret in Supabase Vault. Never put the values here.
select cron.schedule('bubble-dispatch','* * * * *',$job$
select net.http_post(
 url := (select decrypted_secret from vault.decrypted_secrets where name='bubble_dispatch_url'),
 headers := jsonb_build_object('Content-Type','application/json','x-bubble-dispatch',
 (select decrypted_secret from vault.decrypted_secrets where name='bubble_dispatch_secret')),
 body := '{}'::jsonb, timeout_milliseconds := 25000);
$job$);
select cron.schedule('bubble-retention','*/5 * * * *',$job$
 delete from public.journeys where expires_at<now()-interval '15 minutes';
 delete from public.notices where created_at<now()-interval '24 hours';
$job$);
