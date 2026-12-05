-- Any authenticated user could overwrite or delete any file in the public
-- vendor-assets bucket (including other vendors' logos and payment QR codes).
-- Uploads are named "<folder>/<user id>-<timestamp>.<ext>", so scope writes to
-- files whose name starts with the caller's own user id.
DROP POLICY IF EXISTS "Authenticated users can upload vendor assets" ON storage.objects;
DROP POLICY IF EXISTS "Users can update their own vendor assets" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own vendor assets" ON storage.objects;

CREATE POLICY "Authenticated users can upload vendor assets"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'vendor-assets'
  AND storage.filename(name) LIKE auth.uid()::text || '-%'
);

CREATE POLICY "Users can update their own vendor assets"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'vendor-assets'
  AND storage.filename(name) LIKE auth.uid()::text || '-%'
);

CREATE POLICY "Users can delete their own vendor assets"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'vendor-assets'
  AND storage.filename(name) LIKE auth.uid()::text || '-%'
);
