-- Bucket publik untuk belajar
insert into storage.buckets (id, name, public)
values ('books', 'books', true)
on conflict (id) do nothing;

-- Policy baca & upload (hanya untuk lokal/learning; production harus diperketat)
drop policy if exists "books_read_public" on storage.objects;
create policy "books_read_public"
on storage.objects for select
using (bucket_id = 'books');

drop policy if exists "books_insert_public" on storage.objects;
create policy "books_insert_public"
on storage.objects for insert
with check (bucket_id = 'books');
