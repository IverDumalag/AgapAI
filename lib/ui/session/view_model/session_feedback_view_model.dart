import 'package:flutter/material.dart';

class SessionFeedbackViewModel extends ChangeNotifier {
  final double rating;
  final bool isRatingPercentage;
  final String? feedbackText;

  SessionFeedbackViewModel(this.rating,
      {this.isRatingPercentage = false, this.feedbackText});

  String get feedback => feedbackText?.isNotEmpty == true
      ? feedbackText!
      : 'No feedback available yet. Complete more sessions to receive personalized feedback!';
}
