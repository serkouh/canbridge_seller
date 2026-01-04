import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:canbridge_seller/main.dart';
import 'package:canbridge_seller/src/core/color_constants.dart';
import 'package:canbridge_seller/src/core/constants.dart';
import 'package:canbridge_seller/src/data/models/gig_model.dart';
import 'package:canbridge_seller/src/data/models/order_details.dart';
import 'package:canbridge_seller/src/presentation/screens/chat/chat.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/bookcardnew.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/tracking.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OrderDetailsPage extends StatefulWidget {
  final String id;

  const OrderDetailsPage({super.key, required this.id});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  OrderDetails? order;
  bool _isExpanded = true;
  bool _isLoading = true; // 1. Add this

  @override
  void initState() {
    super.initState();
    fetchOrderDetails();
  }

  Future<void> fetchOrderDetails() async {
    final String token = constants.token;
    final String url =
        'https://apis.nuancestraiteur.com/api/provider/order/${widget.id}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      print(response.body);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final fetchedOrder = OrderDetails.fromJson(jsonData);

        setState(() {
          order = fetchedOrder;
          _isLoading = false; // 2. Stop loading once done
        });
      } else {
        print('❌ Error: ${response.statusCode} - ${response.body}');
        setState(() => _isLoading = false); // Avoid infinite loading
      }
    } catch (e) {
      print('⚠️ Exception: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Order details",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading // 3. Show loader or content
          ? BeautifulLoader()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: order!.services.map((service) {
                      return _buildServiceWidget(service);
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipOval(
                child: Image.network(
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order?.customer.fullName ?? "",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Row(
                      children: [
                        Text(
                          "5.0 ",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        Icon(Icons.star, color: Colors.amber, size: 16),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 12,
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(provider: order!.customer),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text("Contact"),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceWidget(
    ServiceModel service,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Image.asset(
                  getIconForService(service.categoryName),
                  width: 28,
                  height: 28,
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorConstants().primaryColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    formatStatus(service.status),
                    style: TextStyle(color: ColorConstants().primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Service-specific content
            _buildServiceDetails(service),

            // Shared widget
            AddOnsConfirmationWidget(
              addOns: service.description,
              onViewMore: () => print('View more for ${service.title}'),
              onConfirm: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => OrderTrackingPage(
                            id: int.tryParse(widget.id.toString()) ?? -1,
                            service: service,
                            onAction: () {
                              fetchOrderDetails();
                            },
                            rebuild: () {
                              fetchOrderDetails();
                            },
                          )),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDetails(ServiceModel service) {
    switch (service.categoryName.toLowerCase()) {
      case "airport pickup":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow(
                Icons.location_on, "From: ${service.pickupAddress ?? 'N/A'}"),
            SizedBox(
              height: 10,
            ),
            _infoRow(
                Icons.location_on, "To: ${service.dropoffAddress ?? 'N/A'}"),
            SizedBox(
              height: 10,
            ),
            _infoRow(Icons.calendar_today,
                "Date: ${_formatDate(service.startDate)}"),
            SizedBox(
              height: 10,
            ),
            //_infoRow(Icons.access_time, "Time: ${service.startTime ?? 'N/A'}"),
            _infoRow(Icons.attach_money, "Price: ${service.price} C\$"),
          ],
        );

      case "paper service":
      case "visa service":
      case "document handling":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow(Icons.description, service.description),
            _infoRow(Icons.attach_money, "Price: ${service.price} C\$"),
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow(Icons.info, "Service Info: ${service.description}"),
          ],
        );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      // 💰 SUBTLE PRICE ROW
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    // ℹ️ NORMAL INFO ROW (unchanged, slightly cleaner spacing)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (trailing != null)
                    TextSpan(
                      text: trailing,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirportPickupCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: ColorConstants().borderColor, width: 1),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/fD4ZHR.png',
                              width: 28,
                              height: 28,
                              color: ColorConstants().primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Title ",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: Colors.orange, size: 18),
                                      const SizedBox(width: 4),
                                      Text(
                                        "3.9",
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '(5)', // Replace with dynamic count if needed
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: ColorConstants().primaryColor),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "approuved",
                                      style: TextStyle(
                                          color: ColorConstants().primaryColor),
                                    ),
                                  ),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Expanded section
                        if (_isExpanded)
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _infoRow(
                                  Icons.directions_car, "Black Opel Corsa"),
                              _infoRow(Icons.confirmation_number, "№ 036-AVK"),
                              _infoRow(Icons.people, "2 Passengers"),
                              _infoRow(Icons.attach_money,
                                  "Price starting from: 200 C\$"),
                            ], // Use the passed widgets here
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          const ArrivalDetailsWidget(
                            dateTime: '14-04-2025 at 08:00 am',
                            airportName: 'Toronto International Airport',
                            destination: 'North York',
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded)
                          AddOnsConfirmationWidget(
                            addOns: 'Water bottles - Snacks',
                            onViewMore: () => print('View more tapped'),
                            onConfirm: () => {
                              /* Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const OrderTrackingPage()),
                              )*/
                            },
                          )
                      ]))),
          Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: ColorConstants().borderColor, width: 1),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              getIconForService("ride"),
                              width: 28,
                              height: 28,
                              color: ColorConstants().primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "service title",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: Colors.orange, size: 18),
                                      const SizedBox(width: 4),
                                      Text(
                                        "4.2",
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '(5)', // Replace with dynamic count if needed
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: ColorConstants().primaryColor),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "in progress",
                                      style: TextStyle(
                                          color: ColorConstants().primaryColor),
                                    ),
                                  ),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Expanded section
                        if (_isExpanded)
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _infoRow(
                                  Icons.directions_car, "Black Opel Corsa"),
                              _infoRow(Icons.confirmation_number, "№ 036-AVK"),
                              _infoRow(Icons.people, "2 Passengers"),
                              _infoRow(Icons.attach_money,
                                  "Price starting from: 200 C\$"),
                            ], // Use the passed widgets here
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          const ArrivalDetailsWidget(
                            dateTime: '14-04-2025 at 08:00 am',
                            airportName: 'Toronto International Airport',
                            destination: 'North York',
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded)
                          AddOnsConfirmationWidget(
                            addOns: 'Water bottles - Snacks',
                            onViewMore: () => print('View more tapped'),
                            onConfirm: () => {
                              /*  Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const OrderTrackingPage()),
                              )*/
                            },
                          )
                      ]))),
          const Padding(
            padding: EdgeInsets.only(left: 16, bottom: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Total package price starting from: ",
                      style: TextStyle(fontWeight: FontWeight.normal),
                    ),
                    TextSpan(
                      text: "900 C\$",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class OrderDetails {
  final String title;
  final String description;
  final String status;
  final String totalPrice;
  final Customer customer;
  final List<ServiceModel> services;

  OrderDetails({
    required this.title,
    required this.description,
    required this.status,
    required this.totalPrice,
    required this.customer,
    required this.services,
  });

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    return OrderDetails(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      totalPrice: json['total_price']?.toString() ?? '0',
      customer: Customer.fromJson(json['customer'] ?? {}),
      services: (json['services'] as List<dynamic>? ?? [])
          .map((x) => ServiceModel.fromJson(x))
          .toList(),
    );
  }
}

class Category {
  final String name;

  Category({required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(name: json['name']);
  }
}

class BeautifulLoader extends StatefulWidget {
  const BeautifulLoader({super.key});

  @override
  State<BeautifulLoader> createState() => _BeautifulLoaderState();
}

class _BeautifulLoaderState extends State<BeautifulLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconController;
  late Animation<double> _rotationAnimation;

  int _dotCount = 0;
  String _loadingText = "Chargement";
  Timer? _dotTimer;

  @override
  void initState() {
    super.initState();

    // Flip animation for the icon
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _rotationAnimation =
        Tween<double>(begin: 0, end: pi * 2).animate(_iconController);

    // Dot animation logic
    _dotTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      setState(() {
        _dotCount = (_dotCount + 1) % 4;
      });
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _dotTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String dots = "." * _dotCount;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value,
                child: Icon(
                  Icons.autorenew,
                  size: 48,
                  color: Colors.blueAccent,
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            "$_loadingText$dots",
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
