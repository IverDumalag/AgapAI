import 'package:flutter/material.dart';

class SessionResultViewModel extends ChangeNotifier {
  final double rating; // 0..1
  final String feedback;
  SessionResultViewModel({required this.rating, required this.feedback});
}
