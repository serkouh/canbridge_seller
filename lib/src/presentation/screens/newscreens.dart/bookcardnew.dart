import 'package:canbridge_seller/src/core/color_constants.dart';
import 'package:canbridge_seller/src/core/constants.dart';
import 'package:canbridge_seller/src/data/models/order_history_model.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/tracking.dart';
import 'package:flutter/material.dart';

class BookingCardData {
  final OrderModel order;

  BookingCardData({
    required this.order,
  });
}

class BookingCardWidget extends StatefulWidget {
  final BookingCardData data;

  const BookingCardWidget({super.key, required this.data});

  @override
  State<BookingCardWidget> createState() => _BookingCardWidgetState();
}

class _BookingCardWidgetState extends State<BookingCardWidget> {
  late BookingCardData data;
  bool _isExpanded = false;
  @override
  void initState() {
    super.initState();
    data = widget.data; // Assign once
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: Row(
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
                          data.order.customerName,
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
                        )
                      ],
                    ),
                  )
                ],
              )),
          const SizedBox(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /*  Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                          color: ColorConstants().borderColor, width: 1),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data.order.title,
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
                                            "4.7",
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
                                              color: ColorConstants()
                                                  .primaryColor),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          data.order.status,
                                          style: TextStyle(
                                              color: ColorConstants()
                                                  .primaryColor),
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
                                  _infoRow(
                                      Icons.confirmation_number, "№ 036-AVK"),
                                  _infoRow(Icons.people, "2 Passengers"),
                                  _infoRow(Icons.attach_money,
                                      "Price starting from: 200 C\$"),
                                ], // Use the passed widgets here
                              ),
                            if (_isExpanded) const SizedBox(height: 12),
                            if (_isExpanded)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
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
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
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
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => OrderDetailsPage(
                                              id: data.order.id.toString(),
                                            )),
                                  )
                                },
                              )
                          ]))),
              Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                          color: ColorConstants().borderColor, width: 1),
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
                                  getIconForService("ride service"),
                                  width: 28,
                                  height: 28,
                                  color: ColorConstants().primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data.serviceTitle,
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
                                            data.rating.toStringAsFixed(1),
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
                                              color: ColorConstants()
                                                  .primaryColor),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          data.status,
                                          style: TextStyle(
                                              color: ColorConstants()
                                                  .primaryColor),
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
                                  _infoRow(
                                      Icons.confirmation_number, "№ 036-AVK"),
                                  _infoRow(Icons.people, "2 Passengers"),
                                  _infoRow(Icons.attach_money,
                                      "Price starting from: 200 C\$"),
                                ], // Use the passed widgets here
                              ),
                            if (_isExpanded) const SizedBox(height: 12),
                            if (_isExpanded)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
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
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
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
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            const OrderTrackingPage()),
                                  )
                                },
                              )
                          ]))),*/
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: data.order.services.map((service) {
                  return _buildServiceWidget(service);
                }).toList(),
              ),
              Padding(
                padding: EdgeInsets.only(left: 16, bottom: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Total package price is: ",
                          style: TextStyle(fontWeight: FontWeight.normal),
                        ),
                        TextSpan(
                          text: "${data.order.getTotalServicesPrice()} C\$",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                  padding: EdgeInsets.only(left: 16, bottom: 16, right: 16),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              OrderDetailsPage(id: data.order.id.toString()),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(36),
                      backgroundColor: ColorConstants().primaryColor,
                      elevation: 3, // Slight shadow for depth
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            12), // Less rounded than Contact button
                      ),
                    ),
                    child: const Text(
                      "Track your order now",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceWidget(
    ServiceModel service,
  ) {
    print("status+" + service.status);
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

            /*   // Shared widget
            AddOnsConfirmationWidget(
              addOns: service.description,
              onViewMore: () => print('View more for ${service.title}'),
              onConfirm: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OrderDetailsPage(id: data.order.id.toString()),
                  ),
                );
              },
            ),*/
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
            /* SizedBox(
              height: 10,
            ),*/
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
}

class ArrivalDetailsWidget extends StatelessWidget {
  final String dateTime;
  final String airportName;
  final String destination;

  const ArrivalDetailsWidget({
    super.key,
    required this.dateTime,
    required this.airportName,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontWeight: FontWeight.bold);
    var valueStyle = TextStyle(
      fontSize: 15,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date & Time of Arrival
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(dateTime, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Airport of Arrival (Updated to match the first widget structure)
        Row(
          children: [
            Icon(Icons.location_on,
                size: 18, color: ColorConstants().primaryColor),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Airport of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(airportName, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // City of Destination (Updated to match the first widget structure)
        Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: Colors.green),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('City of destination', style: labelStyle),
                const SizedBox(height: 4),
                Text(destination, style: valueStyle),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class AddOnsConfirmationWidget extends StatelessWidget {
  final String addOns;
  final VoidCallback onViewMore;
  final VoidCallback onConfirm;

  const AddOnsConfirmationWidget({
    super.key,
    required this.addOns,
    required this.onViewMore,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add-ons label with icon
          /* const Row(
            children: [
              /*Icon(Icons.add, color: Colors.grey),
              SizedBox(width: 6),*/
              Text(
                'Add-ons',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Add-ons content
          Text(addOns),

          const SizedBox(height: 16),
*/
          // View More + Confirm in a row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /*  GestureDetector(
                onTap: onViewMore,
                child: Text(
                  'View more',
                  style: TextStyle(
                    color: ColorConstants().primaryColor,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),*/
              ElevatedButton.icon(
                onPressed: onConfirm,
                icon: const Icon(Icons.check_circle_outline, size: 20),
                label: const Text('Progress details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants().primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
