-- RPC Function to Increment Session Listens Count
-- This function increments the num_of_listens field in the sessions table
-- whenever a user plays the audio for a session

-- To create this function in Supabase:
-- 1. Go to your Supabase project dashboard
-- 2. Navigate to SQL Editor
-- 3. Run the following SQL code:

CREATE OR REPLACE FUNCTION increment_session_listens(session_id_param INTEGER)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Increment the num_of_listens by 1 for the specified session
  UPDATE sessions
  SET num_of_listens = num_of_listens + 1
  WHERE session_id = session_id_param;
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION increment_session_listens(INTEGER) TO authenticated;

-- Notes:
-- - This function is called from lib/data/services/sessions_services.dart
-- - The incrementPlayCount method in SessionsService calls this RPC function
-- - The function is triggered when the play button is clicked in selected_session_screen.dart
-- - The num_of_listens count is incremented regardless of who the session owner is
-- - This ensures accurate tracking of how many times each session has been played
