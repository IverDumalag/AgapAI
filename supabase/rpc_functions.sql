-- ================================================================================================
-- RPC FUNCTIONS FOR SESSION HISTORY SCORES STATISTICS
-- ================================================================================================
-- These functions provide efficient database-level aggregations for user statistics
-- Run these in your Supabase SQL editor to create the RPC functions
-- ================================================================================================

-- Function to get latest archived sessions (deduplicated by original_session_id)
CREATE OR REPLACE FUNCTION get_latest_archived_sessions(p_user_id UUID)
RETURNS SETOF session_archive_flat AS $$
BEGIN
  RETURN QUERY
  SELECT DISTINCT ON (original_session_id) *
  FROM session_archive_flat
  WHERE session_user_id = p_user_id
  ORDER BY original_session_id, archived_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get accuracy trend data
CREATE OR REPLACE FUNCTION get_accuracy_trend(p_limit INTEGER DEFAULT 10)
RETURNS TABLE (
  evaluated_at TIMESTAMP WITH TIME ZONE,
  accuracy DOUBLE PRECISION,
  grammar DOUBLE PRECISION,
  vocab DOUBLE PRECISION,
  overall_score DOUBLE PRECISION
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    shs.evaluated_at,
    shs.accuracy,
    shs.grammar,
    shs.vocab,
    (shs.accuracy + shs.grammar + shs.vocab) / 3 as overall_score
  FROM session_history_scores shs
  JOIN session_history sh ON sh.history_id = shs.history_id
  JOIN sessions s ON s.session_id = sh.session_id
  WHERE s.user_id::uuid = auth.uid()
  ORDER BY shs.evaluated_at DESC
  LIMIT p_limit;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get most active category
CREATE OR REPLACE FUNCTION get_most_active_category()
RETURNS TABLE (
  category_name TEXT,
  attempt_count BIGINT
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    c.category_name,
    COUNT(*) as attempt_count
  FROM session_history_scores shs
  JOIN session_history sh ON sh.history_id = shs.history_id
  JOIN sessions s ON s.session_id = sh.session_id
  JOIN categories c ON c.category_id = s.category_id
  WHERE s.user_id::uuid = auth.uid()
  GROUP BY c.category_name
  ORDER BY attempt_count DESC
  LIMIT 1;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get best accuracy subject
CREATE OR REPLACE FUNCTION get_best_accuracy_subject()
RETURNS TABLE (
  subject_name TEXT,
  avg_accuracy DOUBLE PRECISION
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    c.category_name as subject_name,
    AVG((shs.accuracy + shs.grammar + shs.vocab) / 3) as avg_accuracy
  FROM session_history_scores shs
  JOIN session_history sh ON sh.history_id = shs.history_id
  JOIN sessions s ON s.session_id = sh.session_id
  JOIN categories c ON c.category_id = s.category_id
  WHERE s.user_id::uuid = auth.uid()
  GROUP BY c.category_name
  ORDER BY avg_accuracy DESC
  LIMIT 1;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get weekly attempt counts
CREATE OR REPLACE FUNCTION get_weekly_attempt_counts(p_days INTEGER DEFAULT 7)
RETURNS TABLE (
  date DATE,
  attempt_count BIGINT
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    DATE(shs.evaluated_at) as date,
    COUNT(*) as attempt_count
  FROM session_history_scores shs
  JOIN session_history sh ON sh.history_id = shs.history_id
  JOIN sessions s ON s.session_id = sh.session_id
  WHERE s.user_id::uuid = auth.uid()
    AND shs.evaluated_at >= CURRENT_DATE - INTERVAL '1 day' * p_days
  GROUP BY DATE(shs.evaluated_at)
  ORDER BY date DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ================================================================================================
-- GRANT EXECUTE PERMISSIONS
-- ================================================================================================

-- Grant execute permissions to authenticated users
GRANT EXECUTE ON FUNCTION get_latest_archived_sessions(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION get_accuracy_trend(INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION get_most_active_category() TO authenticated;
GRANT EXECUTE ON FUNCTION get_best_accuracy_subject() TO authenticated;
GRANT EXECUTE ON FUNCTION get_weekly_attempt_counts(INTEGER) TO authenticated;

-- ================================================================================================
-- END OF RPC FUNCTIONS
-- ================================================================================================