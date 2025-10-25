import 'package:flutter/material.dart';

class GeneralController {
  void ErrorNotif(String title, String message, BuildContext context) {
    // Example: show a Snackbar, AlertDialog, or use a custom toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title: $message')),
    );
  }
}
