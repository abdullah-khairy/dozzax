INSERT INTO storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
VALUES (
  'project-assets',
  'project-assets',
  TRUE,
  209715200,
  ARRAY[
    'image/png',
    'image/jpeg',
    'image/webp',
    'application/vnd.android.package-archive',
    'application/zip',
    'application/x-apple-diskimage',
    'application/vnd.microsoft.portable-executable',
    'application/octet-stream'
  ]
)
ON CONFLICT (id) DO UPDATE
SET public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "Public can read project assets" ON storage.objects;
CREATE POLICY "Public can read project assets"
ON storage.objects FOR SELECT
TO anon, authenticated
USING (bucket_id = 'project-assets');

DROP POLICY IF EXISTS "Admins can upload project assets" ON storage.objects;
CREATE POLICY "Admins can upload project assets"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'project-assets'
  AND EXISTS (
    SELECT 1
    FROM public.programmer
    WHERE uid::TEXT = auth.uid()::TEXT
      AND admin IS TRUE
  )
);

DROP POLICY IF EXISTS "Admins can update project assets" ON storage.objects;
CREATE POLICY "Admins can update project assets"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'project-assets'
  AND EXISTS (
    SELECT 1
    FROM public.programmer
    WHERE uid::TEXT = auth.uid()::TEXT
      AND admin IS TRUE
  )
)
WITH CHECK (
  bucket_id = 'project-assets'
  AND EXISTS (
    SELECT 1
    FROM public.programmer
    WHERE uid::TEXT = auth.uid()::TEXT
      AND admin IS TRUE
  )
);

DROP POLICY IF EXISTS "Admins can delete project assets" ON storage.objects;
CREATE POLICY "Admins can delete project assets"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'project-assets'
  AND EXISTS (
    SELECT 1
    FROM public.programmer
    WHERE uid::TEXT = auth.uid()::TEXT
      AND admin IS TRUE
  )
);
