import 'package:canbridge_seller/src/core/color_constants.dart';
import 'package:canbridge_seller/src/presentation/screens/calender/Clendernew.dart';
import 'package:canbridge_seller/src/presentation/screens/chat_contacts/chat_contacts.dart';
import 'package:canbridge_seller/src/presentation/screens/home/home.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller/src/presentation/screens/order_history/order_history.dart';
import 'package:canbridge_seller/src/presentation/screens/signup_flow/parameters.dart';
import 'package:canbridge_seller/src/presentation/screens/urgent_order/urgent_order.dart';
import 'package:flutter/material.dart';

class BottomNavWrapper extends StatefulWidget {
  static const routeName = "/Navbar";

  final int? initialIndex;

  const BottomNavWrapper({Key? key, this.initialIndex}) : super(key: key);

  @override
  _BottomNavWrapperState createState() => _BottomNavWrapperState();
}

class _BottomNavWrapperState extends State<BottomNavWrapper> {
  late int _currentIndex;

  final List<Widget> _pages = [
    HomeScreen(),
    OrdersPage(),
    CalendarPage(),
    ChatContactsScreen(),
    SettingsPage(),
  ];

  final List<String> _labels = [
    'Home',
    'Orders',
    'Calendar',
    'Inbox',
    'Settings',
  ];

  final List<String> _images = [
    'assets/images/home10.png',
    'assets/images/orders.png',
    'assets/images/akar-icons_calendar.png',
    'assets/images/chat.png',
    'assets/images/settings.png',
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex ?? 0; // ✅ nullable safe
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: ColorConstants().primaryColor,
        unselectedItemColor: Colors.black,
        items: List.generate(_labels.length, (index) {
          return BottomNavigationBarItem(
            icon: Image.asset(
              _images[index],
              color: _currentIndex == index
                  ? ColorConstants().primaryColor
                  : Colors.black,
              width: 20,
              height: 20,
            ),
            label: _labels[index],
          );
        }),
      ),
    );
  }
}
