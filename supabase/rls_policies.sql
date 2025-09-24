-- ================================================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES FOR AGAPAI DATABASE
-- ================================================================================================
-- This file contains all RLS policies for the AgapAI Flutter app database.
-- These policies ensure users can only access their own data and appropriate public data.
-- 
-- IMPORTANT: Run these policies in your Supabase SQL editor or database migration system.
-- ================================================================================================

-- ================================================================================================
-- 1. SESSIONS TABLE POLICIES
-- ================================================================================================
-- Enable RLS on sessions table
ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own sessions AND public sessions
CREATE POLICY "users_can_view_own_and_public_sessions" ON sessions
  FOR SELECT USING (
    auth.uid() = user_id::uuid OR public = true
  );

-- Policy: Users can insert their own sessions only
CREATE POLICY "users_can_insert_own_sessions" ON sessions
  FOR INSERT WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can update their own sessions only
CREATE POLICY "users_can_update_own_sessions" ON sessions
  FOR UPDATE USING (
    auth.uid() = user_id::uuid
  ) WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can delete their own sessions only
CREATE POLICY "users_can_delete_own_sessions" ON sessions
  FOR DELETE USING (
    auth.uid() = user_id::uuid
  );

-- ================================================================================================
-- 2. SESSION_HISTORY TABLE POLICIES
-- ================================================================================================
-- Enable RLS on session_history table
ALTER TABLE session_history ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view session history for their own sessions only
CREATE POLICY "users_can_view_own_session_history" ON session_history
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM sessions 
      WHERE sessions.session_id = session_history.session_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- Policy: Users can insert session history for their own sessions only
CREATE POLICY "users_can_insert_own_session_history" ON session_history
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM sessions 
      WHERE sessions.session_id = session_history.session_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- Policy: Users can update session history for their own sessions only
CREATE POLICY "users_can_update_own_session_history" ON session_history
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM sessions 
      WHERE sessions.session_id = session_history.session_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM sessions 
      WHERE sessions.session_id = session_history.session_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- Policy: Users can delete session history for their own sessions only
CREATE POLICY "users_can_delete_own_session_history" ON session_history
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM sessions 
      WHERE sessions.session_id = session_history.session_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- ================================================================================================
-- 3. SESSION_HISTORY_SCORES TABLE POLICIES
-- ================================================================================================
-- Enable RLS on session_history_scores table
ALTER TABLE session_history_scores ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view scores for their own session history only
CREATE POLICY "users_can_view_own_session_scores" ON session_history_scores
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM session_history 
      JOIN sessions ON sessions.session_id = session_history.session_id
      WHERE session_history.history_id = session_history_scores.history_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- Policy: Users can insert scores for their own session history only
CREATE POLICY "users_can_insert_own_session_scores" ON session_history_scores
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM session_history 
      JOIN sessions ON sessions.session_id = session_history.session_id
      WHERE session_history.history_id = session_history_scores.history_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- Policy: Users can update scores for their own session history only
CREATE POLICY "users_can_update_own_session_scores" ON session_history_scores
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM session_history 
      JOIN sessions ON sessions.session_id = session_history.session_id
      WHERE session_history.history_id = session_history_scores.history_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM session_history 
      JOIN sessions ON sessions.session_id = session_history.session_id
      WHERE session_history.history_id = session_history_scores.history_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- Policy: Users can delete scores for their own session history only
CREATE POLICY "users_can_delete_own_session_scores" ON session_history_scores
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM session_history 
      JOIN sessions ON sessions.session_id = session_history.session_id
      WHERE session_history.history_id = session_history_scores.history_id 
      AND sessions.user_id::uuid = auth.uid()
    )
  );

-- ================================================================================================
-- 4. CATEGORIES TABLE POLICIES
-- ================================================================================================
-- Enable RLS on categories table
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- Policy: All authenticated users can read categories (public reference data)
CREATE POLICY "authenticated_users_can_read_categories" ON categories
  FOR SELECT USING (auth.role() = 'authenticated');

-- Policy: Only service role can insert/update/delete categories (admin only)
CREATE POLICY "service_role_can_manage_categories" ON categories
  FOR ALL USING (auth.role() = 'service_role');

-- ================================================================================================
-- 5. PROFILES TABLE POLICIES
-- ================================================================================================
-- Enable RLS on profiles table
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own profile only
CREATE POLICY "users_can_view_own_profile" ON profiles
  FOR SELECT USING (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can insert their own profile only
CREATE POLICY "users_can_insert_own_profile" ON profiles
  FOR INSERT WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can update their own profile only
CREATE POLICY "users_can_update_own_profile" ON profiles
  FOR UPDATE USING (
    auth.uid() = user_id::uuid
  ) WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can delete their own profile only (optional - usually not needed)
CREATE POLICY "users_can_delete_own_profile" ON profiles
  FOR DELETE USING (
    auth.uid() = user_id::uuid
  );

-- ================================================================================================
-- 6. ACTIVITY_LOG TABLE POLICIES
-- ================================================================================================
-- Enable RLS on activity_log table
ALTER TABLE activity_log ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own activity log only
CREATE POLICY "users_can_view_own_activity_log" ON activity_log
  FOR SELECT USING (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can insert their own activity log only
CREATE POLICY "users_can_insert_own_activity_log" ON activity_log
  FOR INSERT WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can update their own activity log only
CREATE POLICY "users_can_update_own_activity_log" ON activity_log
  FOR UPDATE USING (
    auth.uid() = user_id::uuid
  ) WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can delete their own activity log only
CREATE POLICY "users_can_delete_own_activity_log" ON activity_log
  FOR DELETE USING (
    auth.uid() = user_id::uuid
  );

-- ================================================================================================
-- 7. POINTS TABLE POLICIES
-- ================================================================================================
-- Enable RLS on points table
ALTER TABLE points ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own points only
CREATE POLICY "users_can_view_own_points" ON points
  FOR SELECT USING (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can insert their own points only (through app logic)
CREATE POLICY "users_can_insert_own_points" ON points
  FOR INSERT WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can update their own points only (usually not needed)
CREATE POLICY "users_can_update_own_points" ON points
  FOR UPDATE USING (
    auth.uid() = user_id::uuid
  ) WITH CHECK (
    auth.uid() = user_id::uuid
  );

-- Policy: Users can delete their own points only (usually not needed)
CREATE POLICY "users_can_delete_own_points" ON points
  FOR DELETE USING (
    auth.uid() = user_id::uuid
  );

-- ================================================================================================
-- ADDITIONAL SECURITY FUNCTIONS AND OPTIMIZATIONS
-- ================================================================================================

-- Function to check if user owns a session (reusable)
CREATE OR REPLACE FUNCTION user_owns_session(session_id_param INTEGER)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM sessions 
    WHERE session_id = session_id_param 
    AND user_id::uuid = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user owns session history (reusable)
CREATE OR REPLACE FUNCTION user_owns_session_history(history_id_param INTEGER)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM session_history 
    JOIN sessions ON sessions.session_id = session_history.session_id
    WHERE session_history.history_id = history_id_param 
    AND sessions.user_id::uuid = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ================================================================================================
-- INDEXES FOR PERFORMANCE (Add these if they don't exist)
-- ================================================================================================

-- Performance indexes for RLS policy lookups
CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_public ON sessions(public) WHERE public = true;
CREATE INDEX IF NOT EXISTS idx_session_history_session_id ON session_history(session_id);
CREATE INDEX IF NOT EXISTS idx_session_history_scores_history_id ON session_history_scores(history_id);
CREATE INDEX IF NOT EXISTS idx_profiles_user_id ON profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_activity_log_user_id ON activity_log(user_id);
CREATE INDEX IF NOT EXISTS idx_points_user_id ON points(user_id);

-- ================================================================================================
-- GRANTS AND PERMISSIONS
-- ================================================================================================

-- Grant usage on sequences to authenticated users (if using serial columns)
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO authenticated;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO anon;

-- Grant select/insert/update/delete on tables to authenticated users
-- (The RLS policies will control what they can actually access)
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;

-- Grant select on categories to anonymous users (if needed for public data)
GRANT SELECT ON categories TO anon;

-- ================================================================================================
-- EXAMPLE USAGE AND TESTING QUERIES
-- ================================================================================================

-- Test queries to verify RLS policies are working:
-- (Run these while authenticated as a test user)

/*
-- Test 1: User should only see their own sessions + public sessions
SELECT * FROM sessions;

-- Test 2: User should only see their own session history
SELECT * FROM session_history;

-- Test 3: User should only see their own scores
SELECT * FROM session_history_scores;

-- Test 4: User should see all categories
SELECT * FROM categories;

-- Test 5: User should only see their own profile
SELECT * FROM profiles;

-- Test 6: User should only see their own activity log
SELECT * FROM activity_log;

-- Test 7: User should only see their own points
SELECT * FROM points;
*/

-- ================================================================================================
-- NOTES FOR DEVELOPERS
-- ================================================================================================

/*
IMPORTANT IMPLEMENTATION NOTES:

1. DATABASE SCHEMA ASSUMPTIONS:
   - user_id columns store UUID as TEXT (standard Supabase auth.uid() format)
   - All tables use the exact column names shown in the policies
   - sessions.public is a BOOLEAN column for public/private session visibility

2. DEPLOYMENT STEPS:
   a) Run this SQL script in your Supabase SQL editor
   b) Test each table's policies with different user accounts
   c) Monitor RLS performance and add indexes as needed
   d) Verify your Flutter app still works correctly with RLS enabled

3. SECURITY BEST PRACTICES:
   - These policies prevent data leakage between users
   - Public sessions are visible to all users (as intended)
   - Only authenticated users can perform operations
   - Categories are read-only reference data for all users

4. PERFORMANCE CONSIDERATIONS:
   - RLS policies add WHERE clauses to all queries
   - Indexes on user_id columns are crucial for performance
   - Consider caching category data in your Flutter app
   - Monitor slow query logs after implementing RLS

5. TESTING RLS POLICIES:
   - Create multiple test user accounts
   - Verify users can't access each other's data
   - Test with both authenticated and anonymous requests
   - Use EXPLAIN ANALYZE to check query performance

6. TROUBLESHOOTING:
   - If queries fail after enabling RLS, check auth.uid() is not null
   - Verify user_id column types match auth.uid() return type (UUID)
   - Check that your app properly handles authentication tokens
   - Use Supabase logs to debug RLS policy failures
*/

-- ================================================================================================
-- END OF RLS POLICIES
-- ================================================================================================