import 'package:flutter/material.dart';

class SessionsTabViewModel extends ChangeNotifier {
  final List<String> _sessions = List.generate(20, (i) => 'Session #$i');
  List<String> get sessions => _sessions;
}
