import 'package:flutter/material.dart';
import 'package:motion_toast/motion_toast.dart';
import 'package:motion_toast/resources/arrays.dart';
import 'package:canbridge_seller/main.dart';

void toastWidget({required bool isError, required String message}) {
  final context = navigatorKey.currentState?.overlay?.context;

  if (context == null) {
    debugPrint("toastWidget: No available context!");
    return;
  }

  final textStyle = const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w600,
    fontSize: 15,
  );

  // Success Toast
  if (!isError) {
    MotionToast.success(
      title: Text("Success", style: textStyle),
      description: Text(message, style: textStyle),
      animationType: AnimationType.slideInFromBottom,
      toastDuration: const Duration(seconds: 3),
      toastAlignment: Alignment.bottomCenter,
      borderRadius: 14,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      dismissable: true,
      enableAnimation: true,
      displayBorder: true,
    ).show(context);
    return;
  }

  // Error Toast
  MotionToast.error(
    displayBorder: true,
    title: Text("Error", style: textStyle),
    description: Text(message, style: textStyle),
    // secondaryColor: Colors.white, // icon color
    animationType: AnimationType.slideInFromBottom,
    toastDuration: const Duration(seconds: 3),
    toastAlignment: Alignment.bottomCenter,
    borderRadius: 14,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    dismissable: true,
    enableAnimation: true,
  ).show(context);
}
