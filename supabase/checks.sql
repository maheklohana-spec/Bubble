-- Verify minimum table privileges in a disposable Supabase test project.
do $$
declare t text;
begin
 foreach t in array array['pairs','journeys','notices','devices'] loop
 if not (select relrowsecurity from pg_class where oid=('public.'||t)::regclass)
 or has_table_privilege('anon','public.'||t,'SELECT') then raise exception 'RLS or anon privilege issue on %', t; end if;
 end loop;
 if has_function_privilege('authenticated','public.claim_notices()','execute')
 or has_column_privilege('authenticated','public.pairs','accepted','insert')
 or has_column_privilege('authenticated','public.journeys','expires_at','update')
 or has_table_privilege('authenticated','public.notices','insert')
 then raise exception 'unexpected client privileges'; end if;
end $$;
