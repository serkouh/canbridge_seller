import 'dart:convert';
import 'package:canbridge_seller/main.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller/src/presentation/screens/routes/bottomnavbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MainNavigationHelper {
  MainNavigationHelper._(); // no instance

  /// Call this whenever you want to go to the main screen.
  /// - If API succeeds and orders exist → index 1
  /// - If API succeeds but no orders → index 0
  /// - If API fails → index 0
  static Future<void> navigateToMain(BuildContext context) async {
    int targetIndex = 0; // default fallback

    try {
      final response = await http.get(
        Uri.parse('https://apis.nuancestraiteur.com/api/provider/order'),
        headers: {
          'Authorization': 'Bearer ${constants.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List data = body['data'];

        final orders = data.map((e) => OrderModel.fromJson(e)).toList();

        if (orders.isNotEmpty) {
          targetIndex = 1;
        }
      }
    } catch (_) {
      // silently fail → index 0
      targetIndex = 0;
    }

    // ✅ Navigate no matter what
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BottomNavWrapper(
          initialIndex: targetIndex,
        ),
      ),
    );
  }
}
