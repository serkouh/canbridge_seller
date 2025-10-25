import 'package:canbridge_seller/main.dart';
import 'package:toasty_box/toast_enums.dart';
import 'package:toasty_box/toasty_box.dart';
import 'package:flutter/material.dart';

import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

void toastWidget({required bool isError, required String message}) {
  BuildContext? context = navigatorKey.currentState?.overlay?.context;

  if (context != null) {
    Flushbar(
      messageText: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      margin: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: isError ? Colors.redAccent : Colors.teal.shade600,
      duration: const Duration(seconds: 3),
      icon: Icon(
        isError ? Icons.error_outline : Icons.check_circle_outline,
        color: Colors.white,
        size: 28,
      ),
      flushbarPosition: FlushbarPosition.TOP, // ✅ Always show on top
      animationDuration: const Duration(milliseconds: 500),
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeIn,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          offset: const Offset(0, 3),
          blurRadius: 6,
        ),
      ],
    ).show(context);
  } else {
    debugPrint("toastWidget: No available context!");
  }
}
