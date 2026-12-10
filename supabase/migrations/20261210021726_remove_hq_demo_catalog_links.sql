-- Reverse only the classroom catalog schema added by the data update.
lock table hq_demo.catalog_links in access exclusive mode;
do $rollback$
begin
  if exists (select from hq_demo.catalog_links) and
    (select md5(jsonb_agg(to_jsonb(t) order by title_key)::text) from hq_demo.catalog_links t) <> 'b4f7fb788850b490426a4abe70aa8689' then
    raise exception 'HQ classroom records changed after export';
  end if;
end;
$rollback$;
drop function public.hq_demo_catalog_links() restrict;
drop table hq_demo.catalog_links restrict;
drop schema hq_demo restrict;
