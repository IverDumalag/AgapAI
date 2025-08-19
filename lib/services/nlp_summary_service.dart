import 'dart:async';

/// Placeholder NLP summarization service.
/// Replace implementation with real backend (e.g., Supabase Edge Function).
class NlpSummaryService {
  const NlpSummaryService();

  /// Returns a remote summary or null to signal caller to fallback locally.
  Future<String?> summarize(String text) async {
    if (text.trim().isEmpty) return '';
    try {
      await Future.delayed(const Duration(milliseconds: 120));
      return null; // Force fallback for now.
    } catch (_) {
      return null;
    }
  }
}
