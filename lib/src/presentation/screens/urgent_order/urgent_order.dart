import 'dart:developer';

import 'package:canbridge_seller/src/data/models/order_details.dart';
import 'package:canbridge_seller/src/data/models/order_history_model.dart';
import 'package:canbridge_seller/src/data/repository/api_repository.dart';
import 'package:canbridge_seller/src/data/repository_impl/api_repository_impl.dart';
import 'package:canbridge_seller/src/presentation/widgets/drawer/drawer.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '/src/presentation/screens/urgent_order/widgets/urgent_order_item.dart';
import 'package:flutter/material.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';

class UrgentOrderScreen extends StatefulWidget {
  static const routeName = "/Urgent-Order-Screen";

  const UrgentOrderScreen({super.key});

  @override
  _UrgentOrderScreenState createState() => _UrgentOrderScreenState();
}

class _UrgentOrderScreenState extends State<UrgentOrderScreen> {
  final ApiRepository apiRepository = ApiRepositoryImpl();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String tab = "Urgent Order";

  List<OrderDetails> urgentOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getOrders();
  }

  Future<void> getOrders() async {
    try {
      final response = await apiRepository.get(
        url: "/provider/dark-order/pending",
        haveToken: true,
      );
      print(response);
      if (response != null && response["data"] != null) {
        log("Orders fetched successfully", name: "Order Fetch");

        setState(() {
          urgentOrders = List<OrderDetails>.from(
            response["data"].map((order) => OrderDetails.fromJson(order)),
          );
        });
      }
    } catch (e) {
      print("Error fetching orders: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: ColorConstants().screenColor,
      drawer:
          DrawerWidget(tab: tab, updateTab: (val) => setState(() => tab = val)),
      body: CoverWidget(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                    child: SvgPicture.asset("assets/svgs/menu_icon.svg"),
                  ),
                  HeadingWidget(
                    title: 'Urgent Order',
                    color: ColorConstants().secondaryColor,
                  ),
                  const SizedBox(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                          color: ColorConstants().primaryColor))
                  : urgentOrders.isEmpty
                      ? Center(
                          child: Container(
                            height: MediaQuery.of(context).size.height * 0.7,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "assets/images/no data.png",
                                  width:
                                      MediaQuery.of(context).size.width * 0.6,
                                  fit: BoxFit.cover,
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  "No urgent orders available.",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(
                              horizontal: constants.responsivePadding20),
                          itemCount: urgentOrders.length,
                          itemBuilder: (context, index) {
                            return UrgentOrderItemWidget(
                                order: urgentOrders[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderDetails {
  final int id;
  final String title;
  final String status;
  final DateTime startDate;
  final DateTime? endDate;
  final double price;
  final CustomerDetails customer;

  OrderDetails({
    required this.id,
    required this.title,
    required this.status,
    required this.startDate,
    this.endDate,
    required this.price,
    required this.customer,
  });

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    return OrderDetails(
      id: json['id'],
      title: json['title'],
      status: json['status'],
      startDate: DateTime.parse(json['start_date']),
      endDate:
          json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      price: double.parse(json['price'].toString()),
      customer: CustomerDetails.fromJson(json['customer']),
    );
  }
}

class CustomerDetails {
  final String fullName;
  final String? profilePicture;
  final String? publicPhoneNumber;

  CustomerDetails({
    required this.fullName,
    this.profilePicture,
    this.publicPhoneNumber,
  });

  factory CustomerDetails.fromJson(Map<String, dynamic> json) {
    return CustomerDetails(
      fullName: json['full_name'],
      profilePicture: json['profile_picture'],
      publicPhoneNumber: json['public_phone_number'],
    );
  }
}
