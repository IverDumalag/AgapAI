# Supabase Images Bucket Setup Guide

## Problem
Images are not being uploaded to the "Images" bucket, while audio files upload successfully to the "Recordings" bucket. This indicates a permissions/policy issue with the Images bucket.

## Required Setup in Supabase Dashboard

### 1. Bucket Configuration
Navigate to **Storage** → **Buckets** in your Supabase dashboard:

#### Images Bucket Settings:
- **Bucket Name**: `Images`
- **Public**: `true` (for easier access to image URLs)
- **File size limit**: Set appropriate limit (e.g., 10MB for images)
- **Allowed MIME types**: `image/*` (or specific: `image/jpeg,image/png,image/gif,image/webp`)

### 2. RLS (Row Level Security) Policies

You need to create policies that allow authenticated users to upload images. Go to **Storage** → **Policies** → **Images bucket**.

#### Policy 1: Allow Upload for Authenticated Users
```sql
CREATE POLICY "Allow authenticated users to upload images" ON storage.objects
FOR INSERT WITH CHECK (
  bucket_id = 'Images' AND 
  auth.role() = 'authenticated'
);
```

#### Policy 2: Allow Read Access (for displaying images)
```sql
CREATE POLICY "Allow public read access to images" ON storage.objects
FOR SELECT USING (
  bucket_id = 'Images'
);
```

#### Policy 3: Allow Users to Delete Their Own Images (Optional)
```sql
CREATE POLICY "Allow users to delete their own images" ON storage.objects
FOR DELETE USING (
  bucket_id = 'Images' AND 
  auth.uid()::text = (storage.foldername(name))[1]
);
```

### 3. Compare with Working "Recordings" Bucket

Check your existing "Recordings" bucket policies (since audio upload works):

1. Go to **Storage** → **Policies** → **Recordings bucket**
2. Copy the exact policies from "Recordings" to "Images"
3. Just change `bucket_id = 'Recordings'` to `bucket_id = 'Images'`

### 4. Quick Fix: Copy Recordings Policies

If the above doesn't work, try this SQL to copy policies:

```sql
-- First, check existing policies for Recordings bucket
SELECT * FROM pg_policies WHERE tablename = 'objects' AND cmd = 'INSERT';

-- Then create identical policy for Images bucket
-- (Replace the bucket_id condition)
```

## Testing the Fix

After setting up the policies:

1. **Hot reload the app**
2. **Try uploading an image** (scan → explain → save session)
3. **Check the debug logs** for detailed error messages
4. **Verify in Supabase Dashboard** → Storage → Images bucket for uploaded files

## Expected File Structure

Images should be uploaded to:
```
Images/
  └── scanned_images/
      ├── {userId}_{timestamp}.jpg
      ├── {userId}_{timestamp}.png
      └── ...
```

## Debug Information

The enhanced logging will show:
- ✅ Bucket exists and is accessible
- 🔒 Permission errors (if policies are incorrect)
- 📁 Bucket not found errors
- 🌐 Network errors

## Common Issues

1. **Bucket doesn't exist**: Create the "Images" bucket
2. **No upload policy**: Add INSERT policy for authenticated users
3. **Wrong policy conditions**: Ensure policy allows uploads for your user type
4. **RLS not enabled**: Make sure RLS is enabled on storage.objects table

## Verification Commands

In Supabase SQL Editor, run:

```sql
-- Check if Images bucket exists
SELECT * FROM storage.buckets WHERE name = 'Images';

-- Check policies for Images bucket
SELECT * FROM pg_policies WHERE tablename = 'objects' AND policyname LIKE '%Images%';

-- Check current user permissions
SELECT auth.uid(), auth.role();
```