-- Tablero customer reviews: run this ONCE in Supabase > SQL Editor > New query > Run

create table if not exists public.reviews (
  id          uuid primary key default gen_random_uuid(),
  product_id  int  not null check (product_id between 1 and 100000),
  name        text not null check (char_length(name)    between 2 and 50),
  rating      int  not null check (rating between 1 and 5),
  title       text not null check (char_length(title)   between 3 and 80),
  comment     text not null check (char_length(comment) between 10 and 1000),
  approved    boolean not null default true,   -- set to false in the dashboard to hide a review
  created_at  timestamptz not null default now()
);

alter table public.reviews enable row level security;

-- Anyone can read approved reviews
drop policy if exists "read approved reviews" on public.reviews;
create policy "read approved reviews" on public.reviews
  for select to anon using (approved = true);

-- Anyone can post a review (published automatically, must be approved = true)
drop policy if exists "post reviews" on public.reviews;
create policy "post reviews" on public.reviews
  for insert to anon with check (approved = true);

-- No public update or delete policies exist, so visitors cannot edit or remove reviews.

grant usage on schema public to anon;
grant select, insert on public.reviews to anon;

-- Average rating per product (used for the stars on product cards)
create or replace view public.product_ratings as
  select product_id,
         round(avg(rating)::numeric, 1) as avg_rating,
         count(*)::int                  as review_count
  from public.reviews
  where approved = true
  group by product_id;

grant select on public.product_ratings to anon;
