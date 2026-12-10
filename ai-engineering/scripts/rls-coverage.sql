-- RLS coverage for security-checks.sh rls. The psql variable schemas holds
-- the exposed schemas, comma separated. One row per uncovered object, tab
-- separated: kind (table or function), the schema-qualified name, and the
-- identity arguments (empty for a table). security-checks.sh compares whole
-- rows, so the arguments tell overloads apart; it reports the name only.
--   table:    an ordinary or partitioned table with row level security off.
--   function: a SECURITY DEFINER function whose proconfig sets no
--             search_path. union all keeps one row per overload.
select 'table' as kind, n.nspname || '.' || c.relname as name, '' as args
from pg_catalog.pg_class c
join pg_catalog.pg_namespace n on n.oid = c.relnamespace
where c.relkind in ('r', 'p')
  and not c.relrowsecurity
  and n.nspname = any (string_to_array(:'schemas', ','))
union all
select 'function', n.nspname || '.' || p.proname, pg_catalog.pg_get_function_identity_arguments(p.oid)
from pg_catalog.pg_proc p
join pg_catalog.pg_namespace n on n.oid = p.pronamespace
where p.prosecdef
  and p.prokind = 'f'
  and n.nspname = any (string_to_array(:'schemas', ','))
  and not exists (
    select 1 from unnest(coalesce(p.proconfig, '{}'::text[])) as setting
    where setting like 'search_path=%'
  )
order by 1, 2, 3;
