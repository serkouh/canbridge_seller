import 'dart:convert';

import 'package:canbridge_seller/main.dart';
import 'package:canbridge_seller/src/core/color_constants.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/bookcardnew.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OrderTrackingPage extends StatefulWidget {
  final int id;
  final ServiceModel service;
  const OrderTrackingPage({super.key, required this.service, required this.id});

  @override
  _OrderTrackingPageState createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  bool _isExpanded = true;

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
                  const SizedBox(height: 24),
                  const Text(
                    'Timeline :',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  _timelineWidget(widget.service.status),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tracking details',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      TrackingTimeline(
                        service: widget.service,
                        id: widget.id,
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
                        /// 🔹 Service title from model
                        Text(
                          service.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.orange, size: 18),
                            const SizedBox(width: 4),

                            /// Example: showing price instead of rating
                            Text(
                              service.price,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "(${service.status})",
                              style: const TextStyle(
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
                            service.status,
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
              if (_isExpanded)
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    if (service.pickupAddress != null)
                      _infoRow(Icons.directions_car, service.pickupAddress!),
                    if (service.dropoffAddress != null)
                      _infoRow(Icons.place, service.dropoffAddress!),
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
                      ? "${service.startDate!.day}-${service.startDate!.month}-${service.startDate!.year} at ${service.startTime ?? ''}"
                      : "No date",
                  airportName: service.categoryName,
                  destination: service.dropoffAddress ?? "N/A",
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
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _timelineWidget(String status) {
    // default steps
    String step1 = "Order\nplaced";
    String step2 = "Approval\npending";
    String step3 = "Seller\napproved";

    Icon step1Icon = const Icon(Icons.check_circle, color: Colors.blue);
    Icon step2Icon = const Icon(Icons.check_circle, color: Colors.orange);
    Icon step3Icon =
        const Icon(Icons.radio_button_unchecked, color: Colors.grey);

    Color step1Color = Colors.blue;
    Color step2Color = Colors.grey;
    Color step3Color = Colors.grey;

    // 🔹 Handle status = draft
    if (status == "draft") {
      step1 = "Payment\nbooked";
      step2 = "Seller\napproval";
      step3 = "Client\npayment";

      step1Icon = const Icon(Icons.check_circle, color: Colors.blue);
      step2Icon = const Icon(Icons.hourglass_empty, color: Colors.orange);
      step3Icon = const Icon(Icons.radio_button_unchecked, color: Colors.grey);

      step1Color = Colors.blue;
      step2Color = Colors.orange;
      step3Color = Colors.grey;
    }

    return Row(
      children: [
        // Step 1
        Column(
          children: [
            step1Icon,
            Text(
              step1,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: step1Color),
            )
          ],
        ),

        Expanded(
          child: Divider(thickness: 2, color: step2Color),
        ),

        // Step 2
        Column(
          children: [
            step2Icon,
            Text(
              step2,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: step2Color),
            )
          ],
        ),

        Expanded(
          child: Divider(thickness: 2, color: step3Color),
        ),

        // Step 3
        Column(
          children: [
            step3Icon,
            Text(
              step3,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: step3Color),
            )
          ],
        ),
      ],
    );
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

class TrackingTimeline extends StatefulWidget {
  final int id;
  final ServiceModel service;

  const TrackingTimeline({
    super.key,
    required this.id,
    required this.service,
  });

  @override
  State<TrackingTimeline> createState() => _TrackingTimelineState();
}

class _TrackingTimelineState extends State<TrackingTimeline> {
  late List<TimelineSection> sections;

  @override
  void initState() {
    super.initState();

    // Example static timeline (you can load dynamically from API later)
    sections = [
      TimelineSection("Jan 30, 2025", [
        TimelineStep("Payment booked", time: "08:00 AM"),
        TimelineStep("Pending seller approval", time: "08:10 AM"),
        TimelineStep("Seller approved", time: "08:15 AM"),
        TimelineStep("Pending client payment", time: "08:20 AM"),
        TimelineStep("Client payment", time: "08:30 AM"),
        TimelineStep("Order in progress", time: "09:00 AM"),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    print(widget.service.status);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: sections
            .map((section) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.date,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...section.steps.mapIndexed((index, step) {
                      final isLast = index == section.steps.length - 1;

                      // 🔹 Default colors
                      Color dotColor = Colors.grey;
                      Color lineColor = Colors.grey.shade300;

                      if (widget.service.status == "draft") {
                        if (index == 0) {
                          // Step 1 (blue)
                          dotColor = Colors.blue;
                          lineColor = Colors.blue;
                        } else if (index == 1) {
                          // Step 2 (orange in progress)
                          dotColor = Colors.orange;
                          lineColor = Colors.orange;
                        } else {
                          // Future steps grey
                          dotColor = Colors.grey;
                          lineColor = Colors.grey.shade300;
                        }
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              if (!isLast)
                                Container(
                                  width: 2,
                                  height: 40,
                                  color: lineColor.withOpacity(0.5),
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (step.time != null)
                                      Text(
                                        step.time!,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    if (step.subtitle != null) ...[
                                      const Text(" - ",
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 11)),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 4.0),
                                        child: Text(
                                          step.subtitle!,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ]
                                  ],
                                ),
                                Text(
                                  step.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: dotColor,
                                  ),
                                ),

                                // 🔹 Show Approve/Refuse buttons under Step 2
                                if (widget.service.status == "draft" &&
                                    index == 1) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () {
                                          ApprouveOrder();
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          minimumSize: const Size(100, 36),
                                        ),
                                        child: const Text("Approve"),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          print("Refuse tapped");
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          minimumSize: const Size(100, 36),
                                        ),
                                        child: const Text("Refuse"),
                                      ),
                                    ],
                                  )
                                ],

                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                ))
            .toList(),
      ),
    );
  }

  Future<void> ApprouveOrder() async {
    if (widget.service.status == "draft") {
      String baseUrl = "https://api.canbridgeapp.com/api";

      final url = Uri.parse(
          '$baseUrl/provider/order/${widget.id}/${widget.service.id}/approve');

      // 🔎 Print what you're calling
      print("=== APPROVE ORDER CALL ===");
      print("➡️ URL: $url");
      print("➡️ METHOD: POST");
      print("➡️ HEADERS: {");
      print("   Content-Type: application/json");
      print("   Accept: application/json");
      print("   Authorization: Bearer ${constants.token}");
      print("}");
      // If you had a body, print it
      // print("➡️ BODY: ${jsonEncode({"content": content})}");

      try {
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer ${constants.token}',
          },
        );

        // 🔎 Print what you got back
        print("⬅️ RESPONSE STATUS: ${response.statusCode}");
        print("⬅️ RESPONSE BODY: ${response.body}");

        if (response.statusCode == 200 || response.statusCode == 201) {
          print('✅ Message sent successfully!');
        } else {
          print("❌ Message send unsuccessful");

          try {
            final errorMessage =
                json.decode(response.body)['error'] ?? 'Unknown error';
            print("❌ ERROR MESSAGE: $errorMessage");
            toastWidget(message: errorMessage, isError: true);
            throw Exception('Error sending message: $errorMessage');
          } catch (e) {
            print("⚠️ Failed to parse error message: $e");
          }
        }
      } catch (error) {
        print("💥 EXCEPTION CAUGHT: $error");
      }
    } else {
      print("⚠️ Service status is not 'draft', skipping approve call.");
    }
  }
}

class TimelineSection {
  final String date;
  final List<TimelineStep> steps;

  TimelineSection(this.date, this.steps);
}

class TimelineStep {
  final String title;
  final String? subtitle;
  final String? time; // add this

  TimelineStep(this.title, {this.subtitle, this.time});
}

extension on List {
  Iterable<T> mapIndexed<T>(T Function(int index, dynamic e) f) {
    var i = 0;
    return map((e) => f(i++, e));
  }
}
