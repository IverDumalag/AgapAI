import 'package:flutter/material.dart';

class SessionFeedbackViewModel extends ChangeNotifier {
  final double rating;

  SessionFeedbackViewModel(this.rating);

  String get feedback => _generateFeedback(rating);

  static String _generateFeedback(double rating) {
    if (rating >= 0.85) return 'Excellent progress! Keep reinforcing advanced concepts.';
    if (rating >= 0.7) return 'Strong performance. A quick review of tricky areas could push you higher.';
    if (rating >= 0.5) return 'Decent effort. Revisit key sections to build confidence.';
    if (rating >= 0.3) return 'Early stage. Focus on fundamentals and short, frequent reviews.';
    return 'Getting started. Set a small daily goal to build momentum.';
  }
}