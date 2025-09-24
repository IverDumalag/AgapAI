import 'package:flutter/material.dart';

class SessionFeedbackViewModel extends ChangeNotifier {
  final double rating;
  final bool isRatingPercentage;

  SessionFeedbackViewModel(this.rating, {this.isRatingPercentage = false});

  String get feedback => _generateFeedback(rating, isRatingPercentage);

  static String _generateFeedback(double rating, bool isRatingPercentage) {
    // Normalize to 0-1 scale for comparison
    final normalizedRating = isRatingPercentage ? rating / 100.0 : rating;

    if (normalizedRating >= 0.85)
      return 'Excellent progress! Keep reinforcing advanced concepts.';
    if (normalizedRating >= 0.7)
      return 'Strong performance. A quick review of tricky areas could push you higher.';
    if (normalizedRating >= 0.5)
      return 'Decent effort. Revisit key sections to build confidence.';
    if (normalizedRating >= 0.3)
      return 'Early stage. Focus on fundamentals and short, frequent reviews.';
    return 'Getting started. Set a small daily goal to build momentum.';
  }
}
