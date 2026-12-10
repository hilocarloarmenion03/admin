create schema hq_demo;
revoke all on schema hq_demo from public, anon, authenticated, service_role;

create table hq_demo.catalog_links (
  title_key text primary key check (title_key ~ '^qa-[a-z0-9-]{1,100}$'),
  title text not null check (length(btrim(title)) between 2 and 160),
  manga_sample_id uuid not null unique,
  manga_revision integer not null check (manga_revision > 0),
  manga_chapters integer not null check (manga_chapters > 0),
  anime_title_key text not null unique check (anime_title_key = title_key),
  anime_seasons integer not null check (anime_seasons > 0),
  anime_episodes integer not null check (anime_episodes >= anime_seasons),
  merch_sample_id uuid not null unique,
  merch_revision integer not null check (merch_revision > 0),
  merch_title text not null check (length(btrim(merch_title)) between 2 and 180),
  verified_at timestamptz not null default statement_timestamp()
);

comment on table hq_demo.catalog_links is
  'Source-verified classroom catalog links. This register is separate from operational approvals and warehouse facts.';

alter table hq_demo.catalog_links enable row level security;
revoke all on hq_demo.catalog_links from public, anon, authenticated, service_role;

create function public.hq_demo_catalog_links()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform hq_opportunities.require_executive();
  return (select coalesce(jsonb_agg(to_jsonb(r) order by r.title, r.title_key), '[]'::jsonb)
    from hq_demo.catalog_links r);
end
$$;

revoke all on function public.hq_demo_catalog_links() from public, anon, service_role;
grant execute on function public.hq_demo_catalog_links() to authenticated;
