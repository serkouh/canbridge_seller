import 'dart:convert';
import 'package:canbridge_seller/main.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/bookcardnew.dart';
import 'package:canbridge_seller/src/presentation/widgets/appbatcustom.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_seller/src/core/constants.dart';
import 'package:http/http.dart' as http;

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String selectedTab = 'In progress';
  List<OrderModel> orders = [];
  bool isLoading = true;
  String? error;

  void toggleTab(String tab) {
    setState(() {
      selectedTab = tab;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.canbridgeapp.com/api/provider/order'),
        headers: {
          'Authorization': 'Bearer ${constants.token}',
          'Accept': 'application/json',
        },
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);

        final List data = body['data'];

        setState(() {
          orders = data.map((e) => OrderModel.fromJson(e)).toList();
          isLoading = false;
          error = null;
        });
        print("----------------------------");
        print(orders);
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      print('Error fetching orders: $e');
      setState(() {
        error = 'Something went wrong. Please try again.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInProgress = selectedTab == 'In progress';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F8),
      appBar: const CustomAppBar(title: "Orders"),
      body: Column(
        children: [
          _buildTabs(),
          _buildDateBar(),
          Expanded(
            child: Builder(
              builder: (_) {
                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 48),
                        const SizedBox(height: 10),
                        Text(error!, style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              error = null;
                            });
                            fetchOrders();
                          },
                          child: const Text("Retry"),
                        )
                      ],
                    ),
                  );
                }

                final filteredOrders = orders.where((order) {
                  final isOrderInProgress =
                      order.status.toLowerCase() != 'completed';
                  return (selectedTab == 'In progress' && isOrderInProgress) ||
                      (selectedTab == 'History' && !isOrderInProgress);
                }).toList();

                if (filteredOrders.isEmpty || selectedTab == 'History') {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 48, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("No orders found.",
                            style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];
                    print("status:" + order.status);
                    return BookingCardWidget(
                      data: BookingCardData(order: order
                          /*  id: order.id.toString(),
                        providerName: order.provider,
                        providerImageUrl:
                            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRAd5avdba8EiOZH8lmV3XshrXx7dKRZvhx-A&s',
                        rating: 4.5,
                        serviceTitle: order.services.isNotEmpty
                            ? order.services.first.title
                            : 'No service',
                        status: order.status,
                        carInfo: '',
                        passengerCount: '',
                        price: '${order.price} C\$',
                        dateTime:
                            '${order.startDate.day}-${order.startDate.month}-${order.startDate.year} at ${order.startDate.hour}:${order.startDate.minute.toString().padLeft(2, '0')}',
                        airport: '',
                        destination: '',
                        addOns: order.services.map((s) => s.title).toList(),*/
                          ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final isInProgress = selectedTab == 'In progress';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _buildTab('In progress', isInProgress),
          _buildTab('History', !isInProgress),
        ],
      ),
    );
  }

  Widget _buildDateBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            'Today: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Expanded _buildTab(String label, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => toggleTab(label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Model Classes
class OrderModel {
  final int id;
  final String title;
  final String status;
  final String provider;
  final DateTime startDate;
  final DateTime endDate;
  final String price;
  final String customerName;
  final List<ServiceModel> services;

  OrderModel({
    required this.id,
    required this.title,
    required this.status,
    required this.provider,
    required this.startDate,
    required this.endDate,
    required this.price,
    required this.customerName,
    required this.services,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // Debug prints for null checks
    if (json['id'] == null) print("⚠️ id is NULL");
    if (json['title'] == null) print("⚠️ title is NULL");
    if (json['status'] == null) print("⚠️ status is NULL");
    if (json['provider'] == null) print("⚠️ provider is NULL");
    if (json['start_date'] == null) print("⚠️ start_date is NULL");
    if (json['end_date'] == null) print("⚠️ end_date is NULL");
    if (json['price'] == null) print("⚠️ price is NULL");
    if (json['customer'] == null || json['customer']['full_name'] == null) {
      print("⚠️ customer.full_name is NULL");
    }
    if (json['services'] == null) print("⚠️ services list is NULL");

    return OrderModel(
      id: json['id'] ?? -1,
      title: json['title'] ?? "",
      status: json['status'] ?? "",
      provider: json['provider'] ?? "",
      startDate: json['start_date'] != null
          ? DateTime.tryParse(json['start_date']) ?? DateTime.now()
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.tryParse(json['end_date']) ?? DateTime.now()
          : DateTime.now(),
      price: json['price']?.toString() ?? "0",
      customerName: json['customer']?['full_name'] ?? "",
      services: (json['services'] as List? ?? [])
          .map((s) => ServiceModel.fromJson(s))
          .toList(),
    );
  }
}

class ServiceModel {
  final int id;
  final int subService;
  final String title;
  final String description;
  final String status;
  final String price;
  final String categoryName;

  final String? pickupAddress;
  final String? dropoffAddress;
  final DateTime? startDate;
  final String? startTime;

  ServiceModel({
    required this.id,
    required this.subService,
    required this.title,
    required this.description,
    required this.status,
    required this.price,
    required this.categoryName,
    this.pickupAddress,
    this.dropoffAddress,
    this.startDate,
    this.startTime,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    // Debug prints for null checks
    if (json['id'] == null) print("⚠️ Service id is NULL");
    if (json['sub_service'] == null) print("⚠️ sub_service is NULL");
    if (json['name'] == null && json['title'] == null) {
      print("⚠️ name/title is NULL");
    }
    if (json['description'] == null) print("⚠️ description is NULL");
    if (json['status'] == null) print("⚠️ status is NULL");
    if (json['price'] == null) print("⚠️ price is NULL");
    if (json['category'] == null || json['category']['name'] == null) {
      print("⚠️ category.name is NULL");
    }

    return ServiceModel(
      id: json['id'] ?? -1,
      subService: json['sub_service'] ?? -1,
      title: json['name'] ?? json['title'] ?? "",
      description: json['description'] ?? '',
      status: json['status'] ?? "",
      price: json['price']?.toString() ?? "0",
      categoryName: json['category']?['name'] ?? "",
      pickupAddress: json['pickup_address'],
      dropoffAddress: json['dropoff_address'],
      startDate: json['start_date'] != null
          ? DateTime.tryParse(json['start_date'])
          : null,
      startTime: json['start_time'],
    );
  }
}
