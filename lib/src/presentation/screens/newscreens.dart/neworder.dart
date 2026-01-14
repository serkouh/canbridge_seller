import 'dart:convert';
import 'package:canbridge_seller/main.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/bookcardnew.dart';
import 'package:canbridge_seller/src/presentation/widgets/appbatcustom.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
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
        Uri.parse('https://apis.nuancestraiteur.com/api/provider/order'),
        headers: {
          'Authorization': 'Bearer ${constants.token}',
          'Accept': 'application/json',
        },
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final body = jsonDecode(response.body);

          print("-------------------------------------");
          print("STATUS: ${response.statusCode}");
          print("RAW BODY: ${response.body}");

          final List data = body['data'];

          setState(() {
            orders = data.map((e) => OrderModel.fromJson(e)).toList();
            isLoading = false;
            error = null;
          });

          print("----------------------------");
          print("ORDERS: $orders");
        } catch (e, stack) {
          print("❌ ERROR while parsing orders -----------------------------");
          print("ERROR: $e");
          print("STACK TRACE: $stack");

          setState(() {
            isLoading = false;
            error = e.toString();
          });
        }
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
                            /*  toastWidget(
                                isError: false, message: "testing toast");*/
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

class OrderModel {
  final int id;
  final String title;
  final String status;
  final String price;
  final CustomerModel customer;
  final List<ServiceModel> services;

  OrderModel({
    required this.id,
    required this.title,
    required this.status,
    required this.price,
    required this.customer,
    required this.services,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? -1,
      title: json['title'] ?? '',
      status: json['status'] ?? '',
      price: json['price']?.toString() ?? '0',
      customer: CustomerModel.fromJson(json['customer']),
      services: (json['services'] as List? ?? [])
          .map((e) => ServiceModel.fromJson(e))
          .toList(),
    );
  }
  String getTotalServicesPrice() {
    double total = 0.0;

    for (final service in services) {
      /// 1️⃣ Base price
      final basePrice = double.tryParse(service.price);
      if (basePrice != null) {
        total += basePrice;
      }

      /// 2️⃣ Price per km (transport)
      if (service.pricePerKm != null) {
        final perKm = double.tryParse(service.pricePerKm!);
        if (perKm != null) {
          total += perKm;
        }
      }

      /// 3️⃣ Accommodation: price per night × nights
      if (service.servicePricePerNight != null &&
          service.startDate?.date != null &&
          service.endDate?.date != null) {
        final nightlyPrice = double.tryParse(service.servicePricePerNight!);
        if (nightlyPrice != null) {
          final nights = service.endDate!.date!
              .difference(service.startDate!.date!)
              .inDays;
          if (nights > 0) {
            total += nightlyPrice * nights;
          }
        }
      }

      /// 4️⃣ Paper / visa / document service options
      if (service.serviceOptions != null) {
        for (final option in service.serviceOptions!.values) {
          final optionPrice =
              double.tryParse(option['price']?.toString() ?? '');
          if (optionPrice != null) {
            total += optionPrice;
          }
        }
      }

      /// 5️⃣ Ride service hourly rate
      if (service.rideServiceIncluded == true &&
          service.rideServiceHourlyRate != null) {
        final hourlyRate = double.tryParse(service.rideServiceHourlyRate!);
        if (hourlyRate != null) {
          total += hourlyRate;
        }
      }
    }

    /// 🔢 Formatting
    if (total % 1 == 0) {
      return total.toInt().toString();
    }
    return total.toStringAsFixed(2);
  }
}

class ServiceModel {
  final int id;
  final String title;
  final String description;
  String status;
  final String type;
  final String price;
  final String? pricePerKm;

  final String categoryName;

  // Dates
  final ApiDateModel? startDate;
  final ApiDateModel? endDate;
  final String? startTime;

  // Transportation
  final LocationModel? pickup;
  final LocationModel? dropoff;
  final int? passengersCount;
  final List<String> carPictures;
  final List<String> carRegistrations;

  // Accommodation
  final int? guestsCount;
  final String? servicePricePerNight;
  final List<String> roomPictures;

  // Paper services
  final Map<String, dynamic>? serviceOptions;

  // Ride service extras
  final bool? rideServiceIncluded;
  final String? rideServiceHourlyRate;

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.type,
    required this.price,
    this.pricePerKm,
    required this.categoryName,
    this.startDate,
    this.endDate,
    this.startTime,
    this.pickup,
    this.dropoff,
    this.passengersCount,
    this.carPictures = const [],
    this.carRegistrations = const [],
    this.guestsCount,
    this.servicePricePerNight,
    this.roomPictures = const [],
    this.serviceOptions,
    this.rideServiceIncluded,
    this.rideServiceHourlyRate,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? -1,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      type: json['type'] ?? '',
      price: json['price']?.toString() ?? '0',
      pricePerKm: json['price_per_km']?.toString(),
      categoryName: json['category']?['name'] ?? '',
      startDate: ApiDateModel.fromJson(json['start_date']),
      endDate: ApiDateModel.fromJson(json['end_date']),
      startTime: json['start_time'],
      pickup: LocationModel.fromJson(json['pickup']),
      dropoff: LocationModel.fromJson(json['dropoff']),
      passengersCount: json['passengers_count'],
      carPictures: List<String>.from(json['car_pictures'] ?? []),
      carRegistrations: List<String>.from(json['car_registration'] ?? []),
      guestsCount: json['guests_count'],
      servicePricePerNight: json['service_price_per_night']?.toString(),
      roomPictures: List<String>.from(json['room_pictures'] ?? []),
      serviceOptions: json['services'],
      rideServiceIncluded: json['ride_service_included'],
      rideServiceHourlyRate: json['ride_service_hourly_rate']?.toString(),
    );
  }
}

class ApiDateModel {
  final DateTime? date;
  final String? time;

  ApiDateModel({this.date, this.time});

  factory ApiDateModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ApiDateModel();
    return ApiDateModel(
      date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
      time: json['time'],
    );
  }
}

class LocationModel {
  final String? address;
  final double? latitude;
  final double? longitude;

  LocationModel({this.address, this.latitude, this.longitude});

  factory LocationModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LocationModel();
    return LocationModel(
      address: json['address'],
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }
}

class CustomerModel {
  final String fullName;
  final String? profilePicture;
  final String? publicPhoneNumber;

  CustomerModel({
    required this.fullName,
    this.profilePicture,
    this.publicPhoneNumber,
  });

  factory CustomerModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return CustomerModel(fullName: '');
    }

    return CustomerModel(
      fullName: json['full_name'] ?? '',
      profilePicture: json['profile_picture'],
      publicPhoneNumber: json['public_phone_number'],
    );
  }
}
