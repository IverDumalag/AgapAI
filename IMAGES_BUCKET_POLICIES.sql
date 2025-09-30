# Supabase Images Bucket Policies (FIXED VERSION)

Based on your working "Recordings" bucket policies, here are the equivalent policies for the "Images" bucket:

## OPTION 1: Simple Policy (Try This First)

```sql
-- Simple policy: Allow authenticated users to upload to Images bucket
CREATE POLICY "Allow authenticated users to upload images" ON storage.objects
FOR INSERT WITH CHECK (
  bucket_id = 'Images' 
  AND auth.uid() IS NOT NULL
);

-- Allow users to read files in Images bucket
CREATE POLICY "Allow users to read images" ON storage.objects
FOR SELECT USING (
  bucket_id = 'Images'
);
```

## OPTION 2: Original Complex Policy (If Option 1 Works)

```sql
-- Allow authenticated users to upload files to their own folder
CREATE POLICY "Allow authenticated users to upload images" ON storage.objects
FOR INSERT WITH CHECK (
  bucket_id = 'Images' 
  AND auth.uid() IS NOT NULL 
  AND (storage.foldername(name))[1] = 'scanned_images'
);

-- Allow users to read their own files and public files
CREATE POLICY "Allow users to read images" ON storage.objects
FOR SELECT USING (
  bucket_id = 'Images' 
  AND (
    -- User can read their own files
    auth.uid()::text = (regexp_split_to_array((storage.foldername(name))[2], '_'))[1]
    -- OR file is in a public session (you can add this logic later)
    -- OR EXISTS (SELECT 1 FROM sessions WHERE session_image_url LIKE '%' || name || '%' AND public = true)
  )
);

-- Allow users to update their images
CREATE POLICY "Allow users to update their images" ON storage.objects
FOR UPDATE USING (
  bucket_id = 'Images' 
  AND auth.uid() IS NOT NULL 
  AND auth.uid()::text = (regexp_split_to_array((storage.foldername(name))[2], '_'))[1]
);

-- Allow users to delete their images
CREATE POLICY "Allow users to delete their images" ON storage.objects
FOR DELETE USING (
  bucket_id = 'Images' 
  AND auth.uid() IS NOT NULL 
  AND auth.uid()::text = (regexp_split_to_array((storage.foldername(name))[2], '_'))[1]
);
```

## How to Apply:

1. **FIRST**: Delete any existing policies for Images bucket
2. **Try OPTION 1 first** (simple policy)
3. **Test image upload**
4. **If it works**, then replace with OPTION 2 for better security

## Delete Existing Policies First:

```sql
-- Delete existing policies for Images bucket
DROP POLICY IF EXISTS "Allow authenticated users to upload images" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to read images" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to update their images" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to delete their images" ON storage.objects;
```

## Key Changes from Recordings to Images:

1. **Bucket ID**: Changed from `'Recordings'` to `'Images'`
2. **Folder Name**: Changed from `'audio_recordings'` to `'scanned_images'`
3. **Policy Names**: Updated to reference "images" instead of "recordings"
4. **Session Reference**: Updated comment to reference `session_image_url` instead of `audio_url`

## File Structure Expected:

```
Images/
  └── scanned_images/
      ├── {user_id}_{timestamp}.jpg
      ├── {user_id}_{timestamp}.png
      └── ...
```

## How to Apply:

1. Go to your **Supabase Dashboard**
2. Navigate to **SQL Editor**
3. **Copy and paste** the above SQL policies
4. **Execute** them one by one
5. **Test** the image upload in your app

This will give the Images bucket the exact same permissions structure as your working Recordings bucket!