
-- Create the storage bucket 'chat-images' if it doesn't exist
insert into storage.buckets (id, name, public)
values ('chat-images', 'chat-images', true)
on conflict (id) do update set public = true;

-- Enable RLS on storage.objects if not already enabled (it usually is)
alter table storage.objects enable row level security;

-- Drop existing policies to avoid conflicts/errors on re-run
drop policy if exists "Public Access" on storage.objects;
drop policy if exists "Public Upload" on storage.objects;

-- Allow public access to the bucket (select)
create policy "Public Access"
  on storage.objects for select
  using ( bucket_id = 'chat-images' );

-- Allow public upload to the bucket (insert)
-- Note: In production, you might want to restrict this to authenticated users
create policy "Public Upload"
  on storage.objects for insert
  with check ( bucket_id = 'chat-images' );
