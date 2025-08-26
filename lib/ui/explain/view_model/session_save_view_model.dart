import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SessionSaveViewModel extends ChangeNotifier {
  final TextEditingController titleController;
  final TextEditingController notesController = TextEditingController();

  String? titleError;
  DateTime date;
  String? topic;
  String? notes;
  bool isPublic;

  final List<String> topics = [
    'General',
    'Science',
    'Mathematics',
    'Literature',
    'History',
    'Technology',
    'Business',
    'Arts',
    'Other',
  ];

  SessionSaveViewModel({
    String? initialTitle,
    String? initialTopic,
    DateTime? initialDate,
  })  : titleController = TextEditingController(text: initialTitle ?? ''),
        date = initialDate ?? DateTime.now(),
        topic = initialTopic ?? 'General',
        isPublic = false;

  String get dateString => DateFormat('MMM dd, yyyy').format(date);

  void setTitle(String value) {
    titleError = (value.trim().isEmpty) ? 'Please enter a title' : null;
    notifyListeners();
  }

  void setDate(DateTime value) {
    date = value;
    notifyListeners();
  }

  void setTopic(String? value) {
    topic = value;
    notifyListeners();
  }

  void setNotes(String value) {
    notes = value;
    notifyListeners();
  }

  void setPublic(bool value) {
    isPublic = value;
    notifyListeners();
  }

  bool get isValid =>
      (titleController.text.trim().isNotEmpty) &&
      topic != null &&
      topic!.isNotEmpty;

  Future<void> saveSession() async {
    // Save logic here (local DB, API, etc.)
    final sessionData = {
      'title': titleController.text.trim(),
      'date': date.toIso8601String(),
      'topic': topic,
      'notes': notes,
      'isPublic': isPublic,
      'createdAt': DateTime.now().toIso8601String(),
    };
    
    // Simulate save operation
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Here you would actually save to database/API
    print('Saving session: $sessionData');
  }

  @override
  void dispose() {
    titleController.dispose();
    notesController.dispose();
    super.dispose();
  }
}