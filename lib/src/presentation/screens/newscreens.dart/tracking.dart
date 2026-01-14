import 'dart:convert';
import 'dart:io';

import 'package:canbridge_seller/main.dart';
import 'package:canbridge_seller/src/core/color_constants.dart';
import 'package:canbridge_seller/src/core/constants.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/bookcardnew.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller/src/presentation/screens/routes/bottomnavbar.dart';
import 'package:canbridge_seller/src/presentation/screens/order_history/order_history.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:file_picker/file_picker.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';

class OrderTrackingPage extends StatefulWidget {
  final int id;
  final ServiceModel service;
  final VoidCallback onAction; // ✅ added
  final VoidCallback? rebuild;

  const OrderTrackingPage({
    super.key,
    required this.service,
    required this.id,
    required this.onAction, // ✅ required
    this.rebuild,
  });

  @override
  _OrderTrackingPageState createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  bool _isExpanded = true;
  OrderDetails2? order;
  bool _isLoading = true;
  OrderStatus? _orderStatus;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(
            color: Colors.black), // Makes the back button and icons black
        title: const Text(
          'Order tracking',
          style: TextStyle(color: Colors.black), // Makes the title text black
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              _showCancelPopup(context);
            },
          )
        ],
        elevation: 1, // Optional: slight shadow for separation
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _orderCard(),
                  /*  const SizedBox(height: 24),
                  const Text(
                    'Timeline :',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  interactiveOrderTimeline(),
                  const SizedBox(height: 24),*/
                ],
              ),
            ),
            Container(
                padding: const EdgeInsets.all(0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /*   Text('Tracking details',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),*/
                      TrackingTimeline(
                        service: widget.service,
                        id: widget.id,
                        onAction: widget.onAction,
                        rebuild: widget.rebuild,
                      )
                    ]))
          ],
        ),
      ),
    );
  }

  Widget _orderCard() {
    ServiceModel service = widget.service;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorConstants().borderColor,
          width: 1,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(bottom: 12, top: 24),
        child: Container(
          padding: const EdgeInsets.only(left: 16, right: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    getIconForService(service.categoryName ?? ''),
                    width: 28,
                    height: 28,
                    color: ColorConstants().primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 🔹 Service title from model
                        Text(
                          service.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        RatingStars(
                          rating: 5,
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
                            formatStatus(service.status),
                            style: TextStyle(
                              color: ColorConstants().primaryColor,
                            ),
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
              if (_isExpanded) _buildServiceDetails(service),
              /*   Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    if (service.pickup?.address != null)
                      _infoRow(Icons.directions_car, service.pickup!.address!),
                    if (service.dropoff!.address != null)
                      _infoRow(Icons.place, service.dropoff!.address!),
                    _infoRow(Icons.confirmation_number, "№ ${service.id}"),
                    _infoRow(Icons.attach_money, "Price: ${service.price}"),
                  ],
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
                ArrivalDetailsWidget(
                  dateTime: service.startDate != null
                      ? "${service.startDate!.date!.day}-${service.startDate!.date!.month}-${service.startDate!.date!.year}" // at ${service.startTime ?? ''}"
                      : "No date",
                  airportName: service.categoryName,
                  destination: service.dropoff!.address ?? "N/A",
                ),
               if (_isExpanded)
            AddOnsConfirmationWidget(
                  addOns: 'Water bottles - Snacks',
                  onViewMore: () => print('View more tapped'),
                  onConfirm: () => {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderTrackingPage(
                          service: widget.service,
                          id: widget.id,
                        ),
                      ),
                    )
                  },
                )*/
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceDetails(ServiceModel service) {
    final category = service.categoryName.toLowerCase();

    /// 🚗 TRANSPORT SERVICES (Airport / Ride)
    if (category.contains("airport") || category.contains("ride")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Date",
              _formatDate(service.startDate!.date),
            ),
          _rowIfValid(Icons.access_time, "Time", service.startTime),
          _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
          _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
          _rowIfValid(
              Icons.people, "Passengers", service.passengersCount?.toString()),
          _rowIfValid(Icons.speed, "Price / km",
              service.pricePerKm != null ? "${service.pricePerKm} C\$" : null),
          _rowIfValid(Icons.attach_money, "Base Price", "${service.price} C\$"),
        ],
      );
    }

    /// 📄 PAPER / VISA / DOCUMENT SERVICES
    if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Start Date",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "End Date",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(Icons.location_on, "Location", service.pickup?.address),
          _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
          if (service.serviceOptions != null)
            ...service.serviceOptions!.entries.map((entry) {
              return _rowIfValid(
                Icons.check_circle,
                entry.key.replaceAll('_', ' '),
                "${entry.value['price']} C\$",
              );
            }),
        ],
      );
    }

    /// 🏨 ACCOMMODATION SERVICES
    if (category.contains("accommodation")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowIfValid(Icons.people, "Guests", service.guestsCount?.toString()),
          _rowIfValid(
              Icons.nightlight,
              "Price / Night",
              service.servicePricePerNight != null
                  ? "${service.servicePricePerNight} C\$"
                  : null),
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "From",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "To",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(
              Icons.attach_money, "Total Price", "${service.price} C\$"),
        ],
      );
    }

    /// 🧩 FALLBACK — SHOW EVERYTHING AVAILABLE
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.startDate?.date != null)
          _rowIfValid(
            Icons.calendar_today,
            "Date",
            _formatDate(service.startDate!.date),
          ),
        if (service.endDate?.date != null)
          _rowIfValid(
            Icons.event,
            "End Date",
            _formatDate(service.endDate!.date),
          ),
        _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
        _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
        _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
      ],
    );
  }

  Widget _rowIfValid(IconData icon, String label, String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _infoRow(icon, "$label: $value"),
    );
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

  Widget _timelineWidget(String status) {
    // Decide flow depending on service category
    final bool isRideService = isRideCategory(widget.service.categoryName);

    // Define steps for each flow. Each step maps to an OrderStatus so we can
    // compute which steps are done/current/upcoming.
    final List<Map<String, dynamic>> steps = isRideService
        ? [
            {'label': 'Order\nplaced', 'status': OrderStatus.draft},
            {
              'label': 'Approval\npending',
              'status': OrderStatus.sellerApproved
            },
            {'label': 'Seller\napproved', 'status': OrderStatus.clientPaid},
          ]
        : [
            {'label': 'Draft', 'status': OrderStatus.draft},
            {
              'label': 'Provider\napproved',
              'status': OrderStatus.sellerApproved
            },
            {'label': 'Booked', 'status': OrderStatus.clientPaid},
            {'label': 'Finished', 'status': OrderStatus.serviceCompleted},
            {'label': 'Completed', 'status': OrderStatus.finished},
          ];

    final OrderStatus current = getOrderStatusFromString(status);
    int currentIndex = steps.indexWhere((s) => s['status'] == current);
    if (currentIndex == -1) {
      // If exact match not found, approximate by using getCurrentStepIndex
      // and mapping into steps where possible.
      final int globalIndex =
          getCurrentStepIndex(current, widget.service.categoryName ?? '');
      // Try to find closest step with same or lesser global index
      currentIndex = steps.lastIndexWhere((s) {
        return getCurrentStepIndex(s['status'] as OrderStatus,
                widget.service.categoryName ?? '') <=
            globalIndex;
      });
      if (currentIndex < 0) currentIndex = 0;
    }

    Color doneColor = ColorConstants().primaryColor;
    Color currentColor = Colors.orange;
    Color upcomingColor = Colors.grey;

    List<Widget> children = [];
    for (int i = 0; i < steps.length; i++) {
      final label = steps[i]['label'] as String;
      Widget icon;
      Color color;

      if (i < currentIndex) {
        icon = Icon(Icons.check_circle, color: doneColor);
        color = doneColor;
      } else if (i == currentIndex) {
        icon = Icon(Icons.hourglass_empty, color: currentColor);
        color = currentColor;
      } else {
        icon = Icon(Icons.radio_button_unchecked, color: upcomingColor);
        color = upcomingColor;
      }

      children.add(Column(
        children: [
          icon,
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: color),
          )
        ],
      ));

      // Add divider between steps except after last
      if (i != steps.length - 1) {
        children.add(Expanded(
            child: Divider(
                thickness: 2,
                color: (i < currentIndex)
                    ? doneColor
                    : (i == currentIndex ? currentColor : upcomingColor))));
      }
    }

    return Row(children: children);
  }

  void _showCancelPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context); // close first popup
                  _showCancelForm(context); // open second
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  "Request order cancelation",
                  style: TextStyle(color: Colors.red),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCancelForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  image: DecorationImage(
                    image: AssetImage('assets/images/Rectangle 226.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Background image with top gradient

                    Positioned(
                      right: 20,
                      top: 20,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () =>
                            Navigator.of(context, rootNavigator: true).pop(),
                      ),
                    ),
                    // Foreground white content container
                    Container(
                      decoration: const BoxDecoration(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: 30,
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                      ),
                      child: ListView(
                        controller: controller,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Cancel order form",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.grey), // Grey border
                            ),
                            child: const TextField(
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: "Cancelation reason",
                                hintStyle:
                                    TextStyle(color: Colors.grey), // Grey hint
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.grey), // Grey border
                            ),
                            child: const TextField(
                              maxLines: 6,
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: "Explanation",
                                hintStyle:
                                    TextStyle(color: Colors.grey), // Grey hint
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A90E2),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              // Handle submit
                            },
                            child: Text(
                              "Submit",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Center(
                            child: Text(
                              "Our team will review your request and\nbe back to you as soon as possible",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ));
          },
        );
      },
    );
  }
}

enum OrderStatus {
  draft,
  sellerApproved,
  clientPaid,
  sellerOnTheWay,
  sellerOnSpot,
  serviceCompleted,
  finished,
}

OrderStatus getOrderStatusFromString(String status) {
  switch (status.toLowerCase()) {
    case 'draft':
      return OrderStatus.draft;

    case 'provider_approved':
      return OrderStatus.sellerApproved;

    case 'booked':
      return OrderStatus.clientPaid;

    case 'driver_arrived':
      return OrderStatus.sellerOnTheWay;

    case 'in_progress':
      return OrderStatus.sellerOnSpot;

    case 'driver_arrived_dest':
      return OrderStatus.serviceCompleted;

    case 'customer_approved':
    case 'completed':
      return OrderStatus.finished;

    default:
      return OrderStatus.draft; // fallback to avoid crash
  }
}

bool isRideCategory(String? categoryName) {
  final s = (categoryName ?? '').toLowerCase();
  final rideKeywords = ['ride', 'airport', 'taxi', 'transfer', 'pickup'];
  return rideKeywords.any((k) => s.contains(k));
}

String orderStatusToApiString(OrderStatus status) {
  switch (status) {
    case OrderStatus.draft:
      return 'draft';
    case OrderStatus.sellerApproved:
      return 'provider_approved';
    case OrderStatus.clientPaid:
      return 'booked';
    case OrderStatus.sellerOnTheWay:
      return 'driver_arrived';
    case OrderStatus.sellerOnSpot:
      return 'in_progress';
    case OrderStatus.serviceCompleted:
      return 'driver_arrived_dest';
    case OrderStatus.finished:
      return 'completed';
  }
}

int getCurrentStepIndex(OrderStatus status, String cat) {
  final bool isRideService = isRideCategory(cat);

  if (isRideService) {
    switch (status) {
      case OrderStatus.draft:
        return 0;
      case OrderStatus.sellerApproved:
        return 1;
      case OrderStatus.clientPaid:
        return 2;
      case OrderStatus.sellerOnTheWay:
        return 3;
      case OrderStatus.sellerOnSpot:
        return 4;
      case OrderStatus.serviceCompleted:
        return 5;
      case OrderStatus.finished:
        return 6;
    }
  } else {
    // ✅ NON-RIDE mapping
    switch (status) {
      case OrderStatus.draft:
        return 0;
      case OrderStatus.sellerApproved:
        return 1;
      case OrderStatus.clientPaid: // booked
        return 2;
      case OrderStatus.serviceCompleted:
        return 3;
      case OrderStatus.finished:
        return 4;
      default:
        return 0;
    }
  }
}

class TrackingTimeline extends StatefulWidget {
  final int id;
  final ServiceModel service;
  final VoidCallback onAction; // ✅ added
  final VoidCallback? rebuild;

  const TrackingTimeline({
    super.key,
    required this.service,
    required this.id,
    required this.onAction, // ✅ required
    this.rebuild,
  });

  @override
  State<TrackingTimeline> createState() => _TrackingTimelineState();
}

class _TrackingTimelineState extends State<TrackingTimeline> {
  late OrderStatus status;

  @override
  void initState() {
    super.initState();
    status = getOrderStatusFromString(widget.service.status);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex =
        getCurrentStepIndex(status, widget.service.categoryName ?? '');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Order Progress",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          _buildInteractionCard(context, status),
          const SizedBox(height: 24),
          Column(
            children: List.generate(timelineSteps.length, (index) {
              final step = timelineSteps[index];

              return _TimelineRow(
                step: step,
                isDone: index < currentIndex,
                isCurrent: index == currentIndex,
                isLast: index == timelineSteps.length - 1,
                onTap:
                    /*  index == getCurrentStepIndex(status) ? _goToNextStep : */ null,
              );
            }),
          ),
        ],
      ),
    );
  }

  List<TimelineStep> get timelineSteps {
    final bool isRideService = isRideCategory(widget.service.categoryName);

    if (isRideService) {
      // Ride / Airport flow
      return [
        TimelineStep("Waiting seller approval", Icons.hourglass_empty),
        TimelineStep("Seller approved – Pay now", Icons.payment),
        TimelineStep("Client paid", Icons.check_circle_outline),
        TimelineStep("Seller on the way", Icons.directions_car),
        TimelineStep("Seller on the spot", Icons.location_on),
        TimelineStep("Service completed", Icons.build),
        TimelineStep("Finished", Icons.flag),
      ];
    }

    // ✅ NON-RIDE (Paper, Accommodation, Rental, Other)
    return [
      TimelineStep("Waiting seller approval", Icons.hourglass_empty),
      TimelineStep("Seller approved – Pay now", Icons.payment),
      TimelineStep("Booked", Icons.check_circle_outline),
      TimelineStep("Service completed", Icons.build),
      TimelineStep("Finished", Icons.flag),
    ];
  }

  Future<void> showApproveOrderDialog(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ColorConstants().primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 36,
                    color: ColorConstants().primaryColor,
                  ),
                ),

                const SizedBox(height: 16),

                // Title
                const Text(
                  'Approve Order',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Message
                const Text(
                  'Are you sure you want to approve this order?\nThis action cannot be undone.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 20),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstants().primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Approve'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      advanceOrderStatus(
        currentStatus: status,
        orderId: widget.id,
        providerId: widget.service.id,
        proof: null,
      );
    }
  }

  void _goToNextStep() {
    final currentIndex =
        getCurrentStepIndex(status, widget.service.categoryName ?? '');

    if (currentIndex < OrderStatus.values.length - 1) {
      setState(() {
        status = OrderStatus.values[currentIndex + 1];
      });
    }
  }

  final demoTerms = [
    TermAndCondition(
      id: 1,
      description:
          "Cancellation is allowed up to 24 hours before the service start time.",
      isAccepted: 1,
      createdAt: DateTime.now().toIso8601String(),
    ),
    TermAndCondition(
      id: 2,
      description: "Full payment is required before the service begins.",
      isAccepted: 1,
      createdAt: DateTime.now().toIso8601String(),
    ),
  ];
  StepInteraction getSellerStepInteraction(
    BuildContext context,
    OrderStatus status,
  ) {
    final bool isRideService = isRideCategory(widget.service.categoryName);

    if (isRideService) {
      // Keep existing ride/airport behavior
      switch (status) {
        case OrderStatus.draft:
          return StepInteraction(
            title: "New order received",
            message:
                "A client has sent a booking request. Review the details and approve "
                "or reject the order.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.check_circle),
              label: const Text("Approve order"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                showApproveOrderDialog(context);
                /* _askProofAndAdvance(
                  orderId: widget.id,
                  providerId: widget.service.id,
                  currentStatus:
                      getOrderStatusFromString(widget.service.status),
                );*/
              },
            ),
          );

        case OrderStatus.sellerApproved:
          return StepInteraction(
            title: "Waiting for client payment",
            message:
                "You have approved this order. The client must complete the payment "
                "before you can proceed.",
          );

        case OrderStatus.clientPaid:
          return StepInteraction(
            title: "Payment received",
            message:
                "The client has paid successfully. Prepare the service and mark "
                "yourself on the way when ready.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.directions_car),
              label: const Text("I'm on the way"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _askProofAndAdvance(
                  orderId: widget.id,
                  providerId: widget.service.id,
                  currentStatus: status,
                );
              },
            ),
          );

        case OrderStatus.sellerOnTheWay:
          return StepInteraction(
            title: "On the way",
            message:
                "You are marked as on the way. Update the status once you arrive "
                "at the location.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.location_on),
              label: const Text("Arrived on spot"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _askProofAndAdvance(
                  orderId: widget.id,
                  providerId: widget.service.id,
                  currentStatus: status,
                );
              },
            ),
          );

        case OrderStatus.sellerOnSpot:
          return StepInteraction(
            title: "At service location",
            message:
                "You are on site. Complete the service and mark it as finished "
                "when done.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.build),
              label: const Text("Complete service"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _askProofAndAdvance(
                  orderId: widget.id,
                  providerId: widget.service.id,
                  currentStatus: status,
                );
              },
            ),
          );

        case OrderStatus.serviceCompleted:
          return StepInteraction(
            title: "Service completed",
            message:
                "You have completed the service. Waiting for client confirmation "
                "and order finalization.",
          );

        case OrderStatus.finished:
          return StepInteraction(
            title: "Order finished",
            message:
                "The order is fully completed. Thank you for your professionalism.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.directions_car),
              label: const Text("Complete service"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _askProofAndAdvance(
                  orderId: widget.id,
                  providerId: widget.service.id,
                  currentStatus: status,
                );
              },
            ),
          );
      }
    } else {
      // Non-ride service: show simplified flow and actions mapped to the
      // Draft -> Provider_approved -> Booked -> Finished -> Completed sequence
      switch (status) {
        case OrderStatus.draft:
          return StepInteraction(
            title: "New order received",
            message:
                "A client has sent a booking request. Review the details and approve "
                "or reject the order.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.check_circle),
              label: const Text("Approve order"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                showApproveOrderDialog(context);
              },
            ),
          );

        case OrderStatus.sellerApproved:
          return StepInteraction(
            title: "Provider approved",
            message:
                "Provider has approved this order. Waiting for the client/payment.",
          );

        case OrderStatus.clientPaid:
          return StepInteraction(
            title: "Booked",
            message:
                "The order is booked. Mark it as finished when the work is done.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text("Mark finished"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _askProofAndAdvance(
                  orderId: widget.id,
                  providerId: widget.service.id,
                  currentStatus: status,
                );
              },
            ),
          );

        case OrderStatus.serviceCompleted:
          return StepInteraction(
            title: "Finished",
            message: "Finalize the order and mark it as completed.",
            action: ElevatedButton.icon(
              icon: const Icon(Icons.done_all),
              label: const Text("Complete service"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _askProofAndAdvance(
                  orderId: widget.id,
                  providerId: widget.service.id,
                  currentStatus: status,
                );
              },
            ),
          );

        case OrderStatus.finished:
          return StepInteraction(
            title: "Order completed",
            message: "The order is completed. Thank you.",
          );

        default:
          return StepInteraction(
            title: "Status",
            message: "Current status: ${status.toString()}",
          );
      }
    }
  }

  Future<void> advanceOrderStatus({
    required int orderId,
    required int providerId,
    required OrderStatus currentStatus,
    ProofData? proof,
  }) async {
    print('🚀 advanceOrderStatus() called');
    print('📦 orderId: $orderId');
    print('👤 providerId: $providerId');
    print('📍 Current status: $currentStatus');

    final String token = constants.token;

    /// 1️⃣ Map status → endpoint + next status
    // Decide flow depending on service type: ride/airport use the existing flow,
    // other services use: Draft -> Provider_approved -> Booked -> Finished -> Completed
    final bool isRideService = isRideCategory(widget.service.categoryName);

    final Map<OrderStatus, Map<String, dynamic>> statusFlow = isRideService
        ? {
            OrderStatus.draft: {
              'endpoint': 'approve',
              'next': OrderStatus.sellerApproved,
            },
            OrderStatus.clientPaid: {
              'endpoint': 'arrived',
              'next': OrderStatus.sellerOnTheWay,
            },
            OrderStatus.sellerOnTheWay: {
              'endpoint': 'in-route',
              'next': OrderStatus.sellerOnSpot,
            },
            OrderStatus.sellerOnSpot: {
              'endpoint': 'arrived-dest',
              'next': OrderStatus.serviceCompleted,
            },
            OrderStatus.finished: {
              'endpoint': 'complete',
              'next': OrderStatus.finished,
            },
          }
        : {
            // Non-ride service flow: Draft -> Provider_approved -> Booked -> Finished -> Completed
            OrderStatus.draft: {
              'endpoint': 'approve',
              'next': OrderStatus.sellerApproved,
            },
            OrderStatus.sellerApproved: {
              'endpoint': 'book', // provider_approved -> booked
              'next': OrderStatus.clientPaid,
            },
            OrderStatus.clientPaid: {
              'endpoint': 'in-route', // booked -> finished
              'next': OrderStatus.serviceCompleted,
            },
            OrderStatus.serviceCompleted: {
              'endpoint': 'complete', // finished -> completed
              'next': OrderStatus.finished,
            },
          };

    if (!statusFlow.containsKey(currentStatus)) {
      print('⚠️ No API action defined for status: $currentStatus');
      return;
    }

    final String endpoint = statusFlow[currentStatus]!['endpoint'];
    final OrderStatus nextStatus = statusFlow[currentStatus]!['next'];

    final String url =
        'https://apis.nuancestraiteur.com/api/provider/order/$orderId/$providerId/$endpoint';

    print('🌐 URL: $url');
    print('➡️ Next status will be: $nextStatus');

    _showLoadingDialog();

    try {
      print('📡 Sending POST request...');

      if (proof == null) {
        // Simple JSON POST when no proof provided
        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        print('📥 Response received');
        print('📊 Status Code: ${response.statusCode}');
        print('📄 Raw Body: ${response.body}');

        _hideLoadingDialog();

        if (response.statusCode == 200 || response.statusCode == 201) {
          print('✅ Status update successful');

          setState(() {
            status = nextStatus;
            // Keep the passed service object in sync so other widgets reflect new status immediately
            try {
              widget.service.status = orderStatusToApiString(nextStatus);
            } catch (_) {}
          });

          // Notify parent (order details) to refresh
          try {
            widget.onAction();
          } catch (_) {}

          // Also call optional rebuild callback so parent can rebuild widgets in background
          try {
            widget.rebuild?.call();
          } catch (_) {}

          if (status == OrderStatus.finished) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const BottomNavWrapper(initialIndex: 1),
              ),
            );
          }
          print('🟢 Order status updated to: $nextStatus');
        } else {
          print('❌ API Error: ${response.statusCode}');
          print('❌ Body: ${response.body}');
        }
      } else {
        // Send multipart/form-data including proof fields and optional file
        var request = http.MultipartRequest('POST', Uri.parse(url));
        request.headers['Authorization'] = 'Bearer $token';

        // Add proof text if available
        if (proof.text.isNotEmpty) {
          request.fields['proof[text]'] = proof.text;
        }

        // Add location fields if present
        if (proof.locationName != null) {
          request.fields['proof[location_name]'] =
              proof.locationName ?? 'Unknown';
        }
        if (proof.latitude != null) {
          request.fields['proof[coordinates][latitude]'] =
              proof.latitude.toString();
        }
        if (proof.longitude != null) {
          request.fields['proof[coordinates][longitude]'] =
              proof.longitude.toString();
        }

        // Attach file if provided
        if (proof.file != null && proof.file!.path.isNotEmpty) {
          final file = proof.file!;
          final stream = http.ByteStream(file.openRead());
          final length = await file.length();
          final multipartFile = http.MultipartFile(
              'proof[file]', stream, length,
              filename: file.path.split(Platform.pathSeparator).last);
          request.files.add(multipartFile);
        }

        final streamedResponse = await request.send();
        final responseBody = await streamedResponse.stream.bytesToString();

        print('📥 Multipart response received');
        print('📊 Status Code: ${streamedResponse.statusCode}');
        print('📄 Body: $responseBody');

        _hideLoadingDialog();
        if (streamedResponse.statusCode == 200 ||
            streamedResponse.statusCode == 201) {
          setState(() {
            status = nextStatus;
            try {
              widget.service.status = orderStatusToApiString(nextStatus);
            } catch (_) {}
          });
          widget.onAction();
          try {
            widget.rebuild?.call();
          } catch (_) {}
          if (status == OrderStatus.finished) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const BottomNavWrapper(initialIndex: 1),
              ),
            );
          }
          print('🟢 Order status updated to: $nextStatus (with proof)');
        } else {
          print('❌ Multipart API Error: ${streamedResponse.statusCode}');
          print('❌ Body: $responseBody');
        }
      }
    } catch (e, stack) {
      _hideLoadingDialog();
      print('🔥 Exception occurred');
      print('🧨 Error: $e');
      print('📚 StackTrace: $stack');
    }
  }

  Future<void> _askProofAndAdvance({
    required int orderId,
    required int providerId,
    required OrderStatus currentStatus,
  }) async {
    final choice = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm action'),
        content: const Text('Would you like to attach proof for this step?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop('cancel'),
              child: const Text('Cancel')),
          /*TextButton(
              onPressed: () => Navigator.of(ctx).pop('skip'),
              child: const Text('Skip')),*/
          ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop('attach'),
              child: const Text('Attach proof')),
        ],
      ),
    );

    if (choice == null || choice == 'cancel') return;

    if (choice == 'skip') {
      await advanceOrderStatus(
        currentStatus: currentStatus,
        orderId: orderId,
        providerId: providerId,
      );
      return;
    }

    if (choice == 'attach') {
      final proof = await _collectProof(context);
      if (proof != null) {
        await advanceOrderStatus(
          currentStatus: currentStatus,
          orderId: orderId,
          providerId: providerId,
          proof: proof,
        );
      } else {
        toastWidget(message: 'Proof canceled', isError: true);
      }
    }
  }

  void _hideLoadingDialog() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0, // Remove shadow
          child: Center(
            child: BeautifulLoader(),
          ),
        );
      },
    );
  }

  Future<ProofData?> _collectProof(BuildContext context) async {
    String note = '';
    File? selectedFile;
    String? locationName;
    double? lat;
    double? lon;

    bool _locationInitialized = false;

    Future<void> _initLocation(StateSetter setState) async {
      try {
        final Position p = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        lat = p.latitude;
        lon = p.longitude;

        try {
          final places = await geo.placemarkFromCoordinates(lat!, lon!);
          if (places.isNotEmpty) {
            final place = places.first;
            locationName = '${place.street ?? ''}, ${place.locality ?? ''}';
          } else {
            locationName = 'Current location';
          }
        } catch (_) {
          locationName = 'Current location';
        }
      } catch (_) {
        toastWidget(
          message: 'Failed to get location',
          isError: true,
        );
      }
    }

    return await showModalBottomSheet<ProofData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: StatefulBuilder(
                builder: (context, setState) {
                  // init location silently once
                  if (!_locationInitialized) {
                    _locationInitialized = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _initLocation(setState);
                    });
                  }

                  return ListView(
                    controller: controller,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Provide proof',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // NOTE FIELD
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Add a note or description',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                          onChanged: (v) => note = v,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // FILE PICKER
                      OutlinedButton.icon(
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Take photo '),
                        onPressed: () async {
                          final ImagePicker picker = ImagePicker();
                          final XFile? photo = await picker.pickImage(
                            source: ImageSource.camera,
                            imageQuality: 80, // optional compression
                          );

                          if (photo != null) {
                            selectedFile = File(photo.path);
                            setState(() {});
                          }
                        },
                      ),

                      // FILE PREVIEW
                      if (selectedFile != null) ...[
                        const SizedBox(height: 8),
                        /* Text(
                          selectedFile!.path.split(Platform.pathSeparator).last,
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 8),*/
                        if (selectedFile!.path.toLowerCase().endsWith('.png') ||
                            selectedFile!.path.toLowerCase().endsWith('.jpg') ||
                            selectedFile!.path.toLowerCase().endsWith('.jpeg'))
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              selectedFile!,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],

                      const SizedBox(height: 16),

                      // SUBMIT
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: ColorConstants().primaryColor,
                        ),
                        onPressed: () {
                          Navigator.pop(
                            context,
                            ProofData(
                              text: note.trim(),
                              file: selectedFile,
                              locationName: locationName,
                              latitude: lat,
                              longitude: lon,
                            ),
                          );
                        },
                        child: const Text('Submit proof'),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInteractionCard(
    BuildContext context,
    OrderStatus status,
  ) {
    final interaction = getSellerStepInteraction(context, status);

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: ColorConstants().primaryColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  interaction.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            interaction.message,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          if (interaction.action != null) ...[
            const SizedBox(height: 16),
            interaction.action!,
          ]
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final TimelineStep step;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;
  final VoidCallback? onTap;

  const _TimelineRow({
    required this.step,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color mainColor = isDone
        ? Colors.green
        : isCurrent
            ? ColorConstants().primaryColor
            : Colors.grey;

    return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                _StatusIcon(
                  icon: step.icon,
                  isDone: isDone,
                  isCurrent: isCurrent,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 42,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: mainColor.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: mainColor,
                      ),
                    ),
                    if (isCurrent)
                      Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          "In progress",
                          style: TextStyle(
                              fontSize: 12,
                              color: ColorConstants().primaryColor),
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ));
  }
}

class ProofData {
  final String text;
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final File? file;

  ProofData({
    required this.text,
    this.locationName,
    this.latitude,
    this.longitude,
    this.file,
  });

  bool get hasLocation => latitude != null && longitude != null;
  bool get hasFile => file != null;
}

enum ProofMode { location, file }

class _StatusIcon extends StatelessWidget {
  final IconData icon;
  final bool isDone;
  final bool isCurrent;

  const _StatusIcon({
    required this.icon,
    required this.isDone,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isCurrent
            ? LinearGradient(
                colors: [ColorConstants().primaryColor, Colors.lightBlueAccent],
              )
            : null,
        color: isDone ? Colors.green : Colors.grey.shade300,
        border: Border.all(
          color: isCurrent ? ColorConstants().primaryColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: Icon(
        isDone ? Icons.check : icon,
        size: 18,
        color: isCurrent || isDone ? Colors.white : Colors.grey.shade600,
      ),
    );
  }
}

class TimelineStep {
  final String title;
  final IconData icon;

  TimelineStep(this.title, this.icon);
}

class InteractiveStep {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final StepStateType state;
  final Widget? action;
  final String? info;

  InteractiveStep({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.state,
    this.action,
    this.info,
  });
}

enum StepStateType { done, current, upcoming }

class StepInteraction {
  final String title;
  final String message;
  final Widget? action;

  StepInteraction({
    required this.title,
    required this.message,
    this.action,
  });
}

class TermAndCondition {
  final int id;
  final String description;
  final int isAccepted;
  final String createdAt;

  TermAndCondition({
    required this.id,
    required this.description,
    required this.isAccepted,
    required this.createdAt,
  });

  factory TermAndCondition.fromJson(Map<String, dynamic> json) {
    return TermAndCondition(
      id: json['id'] ?? 0,
      description: json['description'] ?? '',
      isAccepted: json['is_accepted'] ?? 0,
      createdAt: json['created_at'] ?? '',
    );
  }
}

String formatStatus(String status) {
  if (status.isEmpty) return status;

  return status
      .replaceAll('_', ' ')
      .toLowerCase()
      .split(' ')
      .map((word) =>
          word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
      .join(' ');
}
