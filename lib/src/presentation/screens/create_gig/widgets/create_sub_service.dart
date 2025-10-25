import 'dart:convert';

import 'package:canbridge_seller/src/data/models/gig_model.dart';
import 'package:canbridge_seller/src/data/models/sub_service_model.dart';
import 'package:canbridge_seller/src/presentation/mediamanager/mediamanager.dart';
import 'package:canbridge_seller/src/presentation/screens/create_gig/textrpice.dart';
import 'package:canbridge_seller/src/presentation/screens/create_gig/widgets/test.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller/src/presentation/widgets/cover.dart';
import 'package:canbridge_seller/src/presentation/widgets/overlay_loading.dart';
import 'package:canbridge_seller/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import '/src/presentation/widgets/location_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/heading.dart';
import '../../../widgets/icon_button.dart';
import '../../../widgets/service_type_dropdown.dart';
import '../../../widgets/text_field.dart';
import 'mile_stone.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as pp;

enum ServiceType {
  car,
  colocation,
  paper,
  others,
  rental,
  ride,
}

class CreateSubServiceWidget extends StatefulWidget {
  static const routeName = "/Create-Gig-Screen";
  final List<ServiceModelbeta> services;

//  final dynamic? data;
  final Function(dynamic) rebuild;
  final int packageId; // 👈 Add this line

  CreateSubServiceWidget({
    Key? key,
    // required this.data,
    required this.rebuild,
    required this.services,
    required this.packageId, // 👈 Add this to constructor
  }) : super(key: key);

  @override
  _CreateSubServiceWidgetState createState() => _CreateSubServiceWidgetState();
}

class _CreateSubServiceWidgetState extends State<CreateSubServiceWidget> {
  List<String> selectedImages = [];
  List<String> selectedImages2 = [];
  bool rideServiceEnabled = false;
  List<String> services = [
    "Adresse de residence",
    "SIN number",
    "Phone number",
    "Bank account",
    "Health card",
    "ID card"
  ];
  ServiceType? selectedServiceType; // Set this based on selected tab
  int catid = 0;
// Shared Controllers
  final carPassengerController = TextEditingController();
  final carPriceController = TextEditingController();

  final colocationPassengerController = TextEditingController();
  final colocationPriceController = TextEditingController();

  final othersDescriptionController = TextEditingController();
  final othersPriceController = TextEditingController();

  final rideHourlyRateController = TextEditingController();
/*
  final rentalDescriptionController = TextEditingController();
  final rentalPriceController = TextEditingController();*/

// Image Lists
  List<String> carRegistrationImages = [];
  List<String> carPictures = [];

  List<String> roomPictures = [];

  List<int> selectedPaperServiceIndexes = [];
  Set<int> selectedIndexes = {0, 1, 2, 3, 4, 5};
  final List<TextEditingController> paperServicePriceControllers =
      List.generate(6, (_) => TextEditingController());
  final double pricePerService = 625;

  void editMileStone(dynamic milestone) {
    // Retrieve the existing milestone controllers
    final titleController = milestone['title'] as TextEditingController;
    final descriptionController =
        milestone['description'] as TextEditingController;

    // Show modal bottom sheet to edit the milestone
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                height: 350,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.edit,
                          size: 24,
                          color: ColorConstants().primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Edit Milestone",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Title TextField
                    TextFieldWidget(
                      onValueChange: (value) {},
                      hintText: "Title",
                      controller: titleController,
                      isPassword: false,
                      validationFunction: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Title is required';
                        }
                        return null;
                      },
                      textInputType: TextInputType.text,
                      textFieldWidth: MediaQuery.of(context).size.width,
                      maxLines: 1,
                      borderCircular: 10,
                      icon: Icon(Icons.title,
                          color: ColorConstants().primaryColor),
                      showIcon: false,
                      isEnabled: true,
                      filledColor: ColorConstants().thirdColor,
                    ),
                    const SizedBox(height: 20),
                    // Description TextField
                    TextFieldWidget(
                      onValueChange: (value) {},
                      hintText: "Description",
                      controller: descriptionController,
                      isPassword: false,
                      validationFunction: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Description is required';
                        }
                        return null;
                      },
                      textInputType: TextInputType.text,
                      textFieldWidth: MediaQuery.of(context).size.width,
                      maxLines: 2,
                      borderCircular: 10,
                      icon: Icon(Icons.description,
                          color: ColorConstants().primaryColor),
                      showIcon: false,
                      isEnabled: true,
                      filledColor: ColorConstants().thirdColor,
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "Note: Modify the milestone details and save your changes.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Align(
                      alignment: Alignment.center,
                      child: TextButtonWidget(
                        buttonWidth: MediaQuery.of(context).size.width * 0.4,
                        function: () {
                          print('Updated Title: ${titleController.text}');
                          print(
                              'Updated Description: ${descriptionController.text}');

                          Navigator.pop(context); // Close the modal
                          widget.rebuild(52); // Rebuild parent widget if needed
                          setState(() {});
                        },
                        text: 'Save Changes',
                        fontSize: constants.responsiveFontSize14,
                        padding: 10,
                        hasShadow: false,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ));
      },
    );
  }

  String type = "";
  @override
  void initState() {
    super.initState();
  }

  bool isAirportSelectedFunction() {
    // Your logic here
    return true;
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

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
        resizeToAvoidBottomInset: true,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: isKeyboardVisible
            ? null // hide button when keyboard is open
            : Container(
                height: 60,
                child: TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () async {
                    if (selectedServiceType != null) {
                      _showLoadingDialog();
                      printSelectedServiceData(selectedServiceType!);
                      await callAddServiceAPI(selectedServiceType!);
                      Navigator.pop(context);
                    } else {
                      print("no service selected");
                    }
                    /*  Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TestUploadPage(),
                  ),
                );*/
                  },
                  text: 'Save',
                  fontSize: constants.responsiveFontSize20,
                  padding: constants.responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                )),
        backgroundColor: ColorConstants().screenColor,
        body: OverlayLoadingWidget(
            child: CoverWidget(
                child: SingleChildScrollView(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
              Container(
                margin: EdgeInsets.all(constants.responsivePadding20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(
                        Icons.arrow_back,
                        color: ColorConstants().secondaryColor,
                      ),
                    ),
                    HeadingWidget(
                      title: 'Add a Service',
                      color: ColorConstants().secondaryColor,
                    ),
                    const SizedBox(
                      width: 30,
                    )
                  ],
                ),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 20),
                Padding(
                    padding:
                        const EdgeInsets.only(top: 16, left: 16, bottom: 8),
                    child: Text(
                      "Service category",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    )),
                ServiceTypeDropdownWidget(
                  services: widget.services,
                  builded: false,
                  chosencat: (text, ids) {
                    setState(() {
                      catid = ids;
                      type = text;
                    });

                    if (text == "Airport Pickup") {
                      selectedServiceType = ServiceType.car;
                      setState(() {});
                    } else if (text == "Flag Poling" ||
                        text == "Flag Pulling") {
                      selectedServiceType = ServiceType.car;

                      setState(() {});
                    } else if (text == "Accommodation Assistance" ||
                        text == "Rental Services") {
                      selectedServiceType = ServiceType.colocation;

                      setState(() {});
                    } else if (text == "Paper Services" ||
                        text == "Paper Service") {
                      selectedServiceType = ServiceType.paper;

                      setState(() {});
                    } else if (text == "Ride") {
                      selectedServiceType = ServiceType.ride;

                      setState(() {});
                    } else if (text == "Other Services") {
                      selectedServiceType = ServiceType.others;

                      setState(() {});
                    } else {}
                    print("////////////////////////////////////////" +
                        selectedServiceType.toString());
                  },
                  controller: TextEditingController(),
                  isAirportSelectedFunction: (bool) {
                    isAirportSelectedFunction();
                  },
                ),
                const SizedBox(height: 10),
                if (type.toString() == "Airport Pickup" ||
                    type.toString() == "Ride")
                  car(type.toString()),
                if (type.toString() == "Accommodation Assistance" ||
                    type.toString() == "Rental Services")
                  Colocation(type.toString()),
                if (type.toString() == "Paper Service") paper(),
                if (type.toString() == "Other Services") Others(),
                SizedBox(
                  height: 120,
                )
              ]),
            ])))));
  }

  Widget Colocation(String type) {
    final isAssistance = type == "Accommodation Assistance";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pictures
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAssistance ? "Property pictures" : "Room pictures",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: isAssistance ? "Add property photos" : "Add room photos",
          selectedImages: roomPictures,
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MediaManagerPage(initialMedia: roomPictures),
              ),
            );

            if (result != null && result is List<File>) {
              setState(() {
                roomPictures = result.map((f) => f.path).toList();
              });
            }
          },
        ),

        // Occupants Count
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAssistance ? "Maximum occupants" : "Guests count",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: isAssistance
              ? "Enter the maximum number of occupants"
              : "Enter maximum number of guests",
          controller: colocationPassengerController,
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.group, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return isAssistance
                  ? 'Occupant count is required'
                  : 'Guest count is required';
            }
            return null;
          },
        ),

        // Price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAssistance
                ? "Estimated service fee for rental assistance"
                : "Room price per night",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: isAssistance
              ? "Enter the estimated rental price (C\$)"
              : "Set your room price (C\$)",
          controller: colocationPriceController,
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return isAssistance
                  ? 'Estimated rental price is required'
                  : 'Room price is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget car(String type) {
    // Dynamic labels depending on service type
    final isAirportPickup = type == "Airport Pickup";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Car registration paper / Insurance
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAirportPickup
                ? "Car registration paper / Insurance "
                : "Car registration paper / Insurance",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carRegistrationImages,
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    MediaManagerPage(initialMedia: carRegistrationImages),
              ),
            );
            if (result != null && result is List<File>) {
              setState(() {
                carRegistrationImages = result.map((f) => f.path).toList();
              });
            }
          },
        ),

        // Car pictures
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAirportPickup ? "Car pictures " : "Car pictures",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carPictures,
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => MediaManagerPage(initialMedia: carPictures)),
            );
            if (result != null && result is List<File>) {
              setState(() {
                carPictures = result.map((f) => f.path).toList();
              });
            }
          },
        ),

        // Passenger count
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Passengers count ",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Number of passengers ",
          controller: carPassengerController,
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {
            final parsed = int.tryParse(value ?? "0");
            if (parsed != null && parsed > 8) {
              carPassengerController.text = "8";
              carPassengerController.selection = TextSelection.fromPosition(
                TextPosition(offset: carPassengerController.text.length),
              );
            }
          },
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.group, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Passenger count is required';
            }
            return null;
          },
        ),

        // Service price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAirportPickup ? "Price per km " : "Price per km",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: isAirportPickup
              ? "We recommend around C\$3 per km"
              : "We recommend around C\$3 per km",
          controller: carPriceController,
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {
            setState(() {});
          },
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Service price is required';
            }
            return null;
          },
        ),
        PriceCalculatorWidget(
          pricePerKm: carPriceController.text,
        )
      ],
    );
  }

  Widget paper() {
    double calculateTotalPrice() {
      double total = 0.0;

      // Loop through selected indexes and sum entered prices
      for (int i in selectedIndexes) {
        double? price = double.tryParse(paperServicePriceControllers[i].text);
        if (price != null) total += price;
      }

      // Add ride service if enabled
      if (rideServiceEnabled) {
        double? ridePrice = double.tryParse(rideHourlyRateController.text);
        if (ridePrice != null) total += ridePrice;
      }

      return total;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Paper service assistance details",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "${selectedIndexes.length}/6",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                SizedBox(height: 12),

                /// List of services
                Column(
                  children: List.generate(services.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        children: [
                          /// Custom radio
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectedIndexes.contains(index)) {
                                  selectedIndexes.remove(index);
                                } else {
                                  selectedIndexes.add(index);
                                }
                              });
                            },
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedIndexes.contains(index)
                                      ? ColorConstants().primaryColor
                                      : Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              child: selectedIndexes.contains(index)
                                  ? Center(
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: ColorConstants().primaryColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          SizedBox(width: 12),

                          /// Service name
                          Expanded(
                            child: Text(
                              services[index],
                              style: TextStyle(fontSize: 14),
                            ),
                          ),

                          /// Price box
                          SizedBox(
                            width: 100,
                            height: 40,
                            child: TextField(
                              controller:
                                  paperServicePriceControllers[index], // global
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: "Price (C\$)",
                                hintStyle:
                                    TextStyle(color: Colors.grey.shade500),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                enabledBorder: OutlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade500),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              style: TextStyle(fontSize: 14),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),

                SizedBox(height: 16),

                /// Total
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 14, color: Colors.black),
                    children: [
                      TextSpan(text: "Total Price: "),
                      TextSpan(
                        text: "C\$ ${calculateTotalPrice().toStringAsFixed(2)}",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          /// Ride Service Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Ride Service",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Switch(
                  value: rideServiceEnabled,
                  onChanged: (value) {
                    setState(() {
                      rideServiceEnabled = value;
                    });
                  },
                  activeColor: ColorConstants().primaryColor,
                ),
              ],
            ),
          ),

          if (rideServiceEnabled) ...[
            SizedBox(height: 4),
            Text(
              "The ride service acts as an additional feature...",
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
            SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Ride service hourly rate",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: TextField(
                controller: rideHourlyRateController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Hourly Rate (C\$)",
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Icon(Icons.attach_money_outlined,
                        color: Colors.grey.shade400),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],

          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget Others() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Services description",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText:
              "This service is perfectly for all people whoare coming to Canada for the first time andwant to get the best.",
          controller: othersDescriptionController, // ✅ GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.text,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 3,
          borderCircular: 10,
          icon: Icon(Icons.group, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Description is required';
            }
            return null;
          },
        ),

        // Service price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Service price",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Set your service price (C\$)",
          controller: othersPriceController, // ✅ GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Service price is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Future<Map<ServiceType, int>> fetchCategoryIds() async {
    final Map<ServiceType, int> categoryIds = {};

    try {
      final dio = Dio();
      final String url = "https://api.canbridgeapp.com/api/common/categories";
      final String token = "Bearer ${constants.token}"; // if needed

      final response = await dio.get(
        url,
        options: Options(
          headers: {
            "Authorization": token,
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];

        for (var cat in data) {
          switch (cat['name'].toLowerCase()) {
            case 'airport pickup':
              categoryIds[ServiceType.car] = cat['id'];
              break;
            case 'rental services':
              categoryIds[ServiceType.rental] = cat['id'];
              break;
            case 'paper service':
              categoryIds[ServiceType.paper] = cat['id'];
              break;
            case 'ride':
              categoryIds[ServiceType.ride] = cat['id'];
              break;
            case 'other services':
              categoryIds[ServiceType.others] = cat['id'];
              break;
            case 'accommodation assistance':
              categoryIds[ServiceType.colocation] = cat['id'];
              break;
            default:
              print("Unknown category: ${cat['name']}");
          }
        }
      } else {
        print("❌ Failed to fetch categories: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Exception fetching categories: $e");
    }

    return categoryIds;
  }

  Future<File> _urlToFile(String url, String filename) async {
    final response = await http.get(Uri.parse(url));

    // Use app temp dir instead of system temp
    final tempDir = await path_provider.getTemporaryDirectory();

    // Preserve extension
    final ext =
        pp.extension(filename).isNotEmpty ? pp.extension(filename) : ".jpg";

    // Ensure unique name
    final file =
        File('${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}$ext');

    print("📂 Saving file locally at: ${file.path}");

    await file.writeAsBytes(response.bodyBytes);
    return file;
  }

  Future<MultipartFile> _stringToMultipart(String pathOrUrl) async {
    File file;

    if (pathOrUrl.startsWith("http")) {
      file = await _urlToFile(pathOrUrl, pp.basename(pathOrUrl));
    } else {
      file = File(pathOrUrl);
    }

    // Ensure filename has extension
    String filename = pp.basename(file.path);
    if (!filename.contains('.')) {
      filename += ".jpg"; // fallback
    }

    // Detect MIME type using full path
    String? mimeType = lookupMimeType(file.path);
    mimeType ??= "image/jpeg";

    final parts = mimeType.split('/');
    print("another file: ");
    print(file.path);
    print(filename);
    return await MultipartFile.fromFile(
      file.path,
      filename: filename,
      //contentType: MediaType(parts[0], parts[1]),
    );
  }

  Future<void> callAddServiceAPI(ServiceType selectedServiceType) async {
    try {
      print("🚀 callAddServiceAPI started with type: $selectedServiceType");

      final dio = Dio();
      final String url =
          "https://api.canbridgeapp.com/api/provider/packages/${widget.packageId}/add-service";
      final String token = "Bearer ${constants.token}";

      print("🔗 Request URL: $url");
      print("🔑 Token: $token");

      // Step 0: Fetch categories dynamically
      print("📥 Fetching category IDs...");
      final Map<ServiceType, int> categoryIds = await fetchCategoryIds();
      final int? categoryId = catid ?? 0;
      print("📦 Category IDs: $categoryIds");
      print("📦 Selected Category ID: $categoryId");

      if (categoryId == null) {
        print("❌ Category ID not found for $selectedServiceType");
        return;
      }

      final formMap = <String, dynamic>{};
      formMap["_method"] = "PUT";
      print("📝 Initialized formMap with PUT override");

      // Step 1: Transform old services in the same structure
      print("🔄 Iterating over old services (${widget.services.length})...");
      for (int i = 0; i < widget.services.length; i++) {
        final s = widget.services[i];
        final prefix = "services[$i]";
        print("➡️ Processing service at index $i with prefix $prefix");
        print("   - carPictures: ${s.carPictures}");
        print("   - roomPictures: ${s.roomPictures}");
        print("   - carRegistration: ${s.carRegistration}");

        formMap["$prefix[category_id]"] = s.category?.id.toString() ?? "";
        formMap["$prefix[price]"] = s.price ?? "";

        if (s.carRegistration != null && s.carRegistration!.isNotEmpty) {
          final url = s.carRegistration!.first;
          try {
            print("📸 Attaching car_registration: $url");
            final file = await _urlToFile(url, pp.basename(url));
            formMap["$prefix[car_registration]"] =
                await _stringToMultipart(file.path);
            print("✅ car_registration attached for $prefix");
          } catch (e) {
            print("❌ Error attaching car_registration: $e");
          }
        }

        if (s.carPictures != null && s.carPictures!.isNotEmpty) {
          print("📸 Attaching carPictures...");
          for (int j = 0; j < s.carPictures!.length; j++) {
            final file = await _urlToFile(
                s.carPictures![j], pp.basename(s.carPictures![j]));
            formMap["$prefix[car_pictures][$j]"] =
                await _stringToMultipart(file.path);
            print("   ✅ car_pictures[$j] attached");
          }
        }

        if (s.pricePerKm != null) {
          formMap["$prefix[price_per_km]"] = s.pricePerKm.toString();
          print("   ✅ price_per_km set: ${s.pricePerKm}");
        }

        if (s.roomPictures != null && s.roomPictures!.isNotEmpty) {
          print("📸 Attaching roomPictures...");
          for (int j = 0; j < s.roomPictures!.length; j++) {
            final file = await _urlToFile(
                s.roomPictures![j], pp.basename(s.roomPictures![j]));
            formMap["$prefix[room_pictures][$j]"] =
                await _stringToMultipart(file.path);
            print("   ✅ room_pictures[$j] attached");
          }
        }

        if (s.passengersCount != null) {
          formMap["$prefix[passengers_count]"] = s.passengersCount.toString();
          print("   ✅ passengers_count set: ${s.passengersCount}");
        }

        if (s.guestsCount != null) {
          formMap["$prefix[guests_count]"] = s.guestsCount.toString();
          print("   ✅ guests_count set: ${s.guestsCount}");
        }

        if (s.servicePricePerNight != null) {
          formMap["$prefix[service_price_per_night]"] =
              s.servicePricePerNight.toString();
          print("   ✅ service_price_per_night set: ${s.servicePricePerNight}");
        }

        print("➡️ Adding paper service prices...");

// New format (services[$key])
        List<String> serviceKeys = [
          "health_card",
          "id_card",
          "address_of_residence",
          "sim_number",
          "phone_number",
          "bank_account",
        ];

        for (int k = 0; k < serviceKeys.length; k++) {
          String key = serviceKeys[k];
          String price = paperServicePriceControllers[k].text.trim();

          if (selectedIndexes.contains(k)) {
            formMap["$prefix[services][$key][price]"] =
                price.isEmpty ? "0" : price;
            formMap["$prefix[services][$key][selected]"] = "1";
            print(
                "   ✅ $key selected, price: ${formMap["$prefix[services][$key][price]"]}");

            // 🔥 Add old format (paper_services_data) as well
            formMap["$prefix[paper_services_data][$key][price]"] =
                price.isEmpty ? "0" : price;
            formMap["$prefix[paper_services_data][$key][selected]"] = "1";
            print("   ✅ $key added to old paper_services_data too");
          } else {
            formMap["$prefix[services][$key][price]"] = "0";
            formMap["$prefix[services][$key][selected]"] = "0";

            // 🔥 Old format as well
            formMap["$prefix[paper_services_data][$key][price]"] = "0";
            formMap["$prefix[paper_services_data][$key][selected]"] = "0";
            print("   ❌ $key not selected (old + new)");
          }
        }
        if (s.rideServiceIncluded == true) {
          formMap["$prefix[ride_service_included]"] = true;
          formMap["$prefix[ride_service_hourly_rate]"] =
              s.rideServiceHourlyRate?.toString() ?? "0";
          print(
              "   ✅ Ride service included, hourly rate: ${s.rideServiceHourlyRate}");
        }

        if (s.description != null &&
            selectedServiceType == ServiceType.others) {
          formMap["$prefix[service_description]"] = s.description ?? "";
          formMap["$prefix[service_price]"] = s.price ?? "";
          print("   ✅ Added other service description and price");
        }
      }

      print("🗑️ Removing old services with category_id $categoryId...");
      for (int i = 0; i < widget.services.length; i++) {
        final s = widget.services[i];
        if (s.category?.id == categoryId) {
          final oldPrefix = "services[$i]";
          formMap.removeWhere((key, value) => key.startsWith(oldPrefix));
          print("   🗑️ Removed $oldPrefix");
        }
      }

      final editedIndex = widget.services.length;
      final prefix = "services[$editedIndex]";
      print("🆕 Adding new service at index $editedIndex with prefix $prefix");

      // Step 2: Handle selected service type
      switch (selectedServiceType) {
        case ServiceType.car:
        case ServiceType.ride:
          print("🚗 Adding car/ride service...");
          final passengers = int.tryParse(carPassengerController.text) ?? 0;
          if (passengers > 8) {
            print("❌ Max 8 passengers allowed.");
            return;
          }
          if (carRegistrationImages.isEmpty || carPictures.isEmpty) {
            print("❌ Missing car registration or pictures.");
            return;
          }

          formMap.addAll({
            "$prefix[category_id]": "$categoryId",
            "$prefix[price]": carPriceController.text,
            "$prefix[passengers_count]": carPassengerController.text,
            "$prefix[price_per_km]": "100",
            "$prefix[car_registration]":
                await _stringToMultipart(carRegistrationImages.first),
          });
          print("   ✅ Car service base fields added");

          for (int i = 0; i < carPictures.length; i++) {
            formMap["$prefix[car_pictures][$i]"] =
                await _stringToMultipart(carPictures[i]);
            print("   ✅ Attached car_pictures[$i]");
          }
          break;

        case ServiceType.paper:
          print("📄 Adding paper service...");
          if (selectedIndexes.isEmpty) {
            print("❌ No paper services selected.");
            return;
          }

          List<String> serviceKeys = [
            "health_card",
            "id_card",
            "address_of_residence",
            "sim_number",
            "phone_number",
            "bank_account",
          ];

          double totalPrice = 0;

          for (int i = 0; i < serviceKeys.length; i++) {
            String key = serviceKeys[i];
            String priceText = paperServicePriceControllers[i].text.trim();
            double priceValue = double.tryParse(priceText) ?? 0;

            if (selectedIndexes.contains(i)) {
              formMap["$prefix[services][$key][price]"] =
                  priceText.isEmpty ? "0" : priceText;
              formMap["$prefix[services][$key][selected]"] = 1;
              totalPrice += priceValue;
              print("   ✅ $key selected with price $priceText");
            } else {
              formMap["$prefix[services][$key][price]"] = "0";
              formMap["$prefix[services][$key][selected]"] = 0;
              print("   ❌ $key not selected");
            }
          }

          formMap["$prefix[category_id]"] = "$categoryId";
          formMap["address_of_residence"] = "test";
          formMap["ride_service_included"] = rideServiceEnabled;
          if (rideServiceEnabled) {
            formMap["ride_service_hourly_rate"] = rideHourlyRateController.text;
            print("   ✅ Ride hourly rate: ${rideHourlyRateController.text}");
          }
          formMap["$prefix[price]"] = totalPrice.toString();
          print("   ✅ Total paper service price: $totalPrice");
          break;

        case ServiceType.others:
          print("➕ Adding 'others' service...");
          formMap.addAll({
            "$prefix[category_id]": "$categoryId",
            "$prefix[service_description]": othersDescriptionController.text,
            "$prefix[service_price]": othersPriceController.text,
            "$prefix[price]": othersPriceController.text,
          });
          break;

        case ServiceType.colocation:
          print("🏠 Adding colocation service...");
          formMap.addAll({
            "$prefix[category_id]": "$categoryId",
            "$prefix[service_price_per_night]": colocationPriceController.text,
            "$prefix[guests]": "2",
            "$prefix[price]": "40",
            "$prefix[guests_count]": colocationPassengerController.text,
          });
          for (int i = 0; i < roomPictures.length; i++) {
            formMap["$prefix[room_pictures][$i]"] =
                await _stringToMultipart(roomPictures[i]);
            print("   ✅ Attached room_pictures[$i]");
          }
          break;

        case ServiceType.rental:
          print("🏢 Adding rental service...");
          formMap.addAll({
            "$prefix[category_id]": "$categoryId",
            "$prefix[description]": colocationPassengerController.text,
            "$prefix[price]": colocationPriceController.text,
          });
          for (int i = 0; i < roomPictures.length; i++) {
            formMap["$prefix[room_pictures][$i]"] =
                await _stringToMultipart(roomPictures[i]);
            print("   ✅ Attached rental room_pictures[$i]");
          }
          break;

        default:
          print("❌ Unsupported service type: $selectedServiceType");
          return;
      }

      // Step 3: Send request
      final formData = FormData.fromMap(formMap);
      print("📦 Final request fields:");
      for (var field in formData.fields) {
        print("   🔑 ${field.key}: ${field.value}");
      }
      print("📦 Final request files:");
      for (var file in formData.files) {
        print("   🖼️ ${file.key}: ${file.value.filename}");
      }

      print("📡 Sending request...");
      final response = await dio.post(
        url,
        data: formData,
        options: Options(
          headers: {
            "Authorization": token,
            "Accept": "application/json",
            "Content-Type": "multipart/form-data"
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Service(s) added successfully: ${response.data}");
        widget.rebuild(52);
        Navigator.pop(context);
      } else {
        print("❌ Error ${response.statusCode}: ${response.data}");
      }
    } catch (error) {
      print("❌ Exception caught in callAddServiceAPI: $error");
      if (error is DioException && error.response != null) {
        print("💥 Dio Error Response: ${error.response!.data}");
      }
    }
  }

/*
  Future<void> callAddServiceAPI(ServiceType selectedServiceType) async {
    try {
      final String url =
          "https://api.canbridgeapp.com/api/provider/packages/${widget.packageId}/add-service";
      final String token = "Bearer ${constants.token}";

      print("🔗 Request URL: $url");

      // Step 0: Fetch categories dynamically
      final Map<ServiceType, int> categoryIds = await fetchCategoryIds();
      final int? categoryId = categoryIds[selectedServiceType];
      if (categoryId == null) {
        print("❌ Category ID not found for $selectedServiceType");
        return;
      }

      // Create multipart request
      final request = http.MultipartRequest("POST", Uri.parse(url));
      request.headers.addAll({
        "Authorization": token,
        "Accept": "application/json",
      });

      // Laravel requires _method=PUT in form fields
      request.fields["_method"] = "PUT";

      // Step 1: Add old services
      for (int i = 0; i < widget.services.length; i++) {
        final s = widget.services[i];
        final prefix = "services[$i]";

        request.fields["$prefix[category_id]"] =
            s.category?.id.toString() ?? "";
        request.fields["$prefix[price]"] = s.price?.toString() ?? "";

        if (s.carRegistration != null && s.carRegistration!.isNotEmpty) {
          final url = s.carRegistration!.first;
          final file = await _urlToFile(url, pp.basename(url));
          request.files.add(
            await http.MultipartFile.fromPath(
              "$prefix[car_registration]",
              file.path,
            ),
          );
        }
        if (s.pricePerKm != null)
          request.fields["$prefix[price_per_km]"] = s.pricePerKm.toString();

        if (s.carPictures != null && s.carPictures!.isNotEmpty) {
          for (int j = 0; j < s.carPictures!.length; j++) {
            final file = await _urlToFile(
                s.carPictures![j], pp.basename(s.carPictures![j]));
            request.files.add(
              await http.MultipartFile.fromPath(
                "$prefix[car_pictures][$j]",
                file.path,
              ),
            );
          }
        }

        if (s.roomPictures != null && s.roomPictures!.isNotEmpty) {
          for (int j = 0; j < s.roomPictures!.length; j++) {
            final file = await _urlToFile(
                s.roomPictures![j], pp.basename(s.roomPictures![j]));
            request.files.add(
              await http.MultipartFile.fromPath(
                "$prefix[room_pictures][$j]",
                file.path,
              ),
            );
          }
        }

        if (s.passengersCount != null) {
          request.fields["$prefix[passengers_count]"] =
              s.passengersCount.toString();
        }
        if (s.guestsCount != null) {
          request.fields["$prefix[guests_count]"] = s.guestsCount.toString();
        }
        if (s.servicePricePerNight != null) {
          request.fields["$prefix[service_price_per_night]"] =
              s.servicePricePerNight.toString();
        }
      }

      // Step 2: Add the new edited service
      final editedIndex = widget.services.length;
      final prefix = "services[$editedIndex]";

      switch (selectedServiceType) {
        case ServiceType.car:
        case ServiceType.ride:
          if (carRegistrationImages.isEmpty || carPictures.isEmpty) {
            print("❌ Add car registration and pictures.");
            return;
          }

          request.fields["$prefix[category_id]"] = "$categoryId";
          request.fields["$prefix[price]"] = carPriceController.text;
          request.fields["$prefix[passengers_count]"] =
              carPassengerController.text;
          request.fields["$prefix[price_per_km]"] = "100";

          // Car registration
          request.files.add(
            await http.MultipartFile.fromPath(
              "$prefix[car_registration]",
              carRegistrationImages.first,
            ),
          );

          // Car pictures
          for (int i = 0; i < carPictures.length; i++) {
            request.files.add(
              await http.MultipartFile.fromPath(
                "$prefix[car_pictures][$i]",
                carPictures[i],
              ),
            );
          }
          break;

        case ServiceType.others:
          request.fields["$prefix[category_id]"] = "$categoryId";
          request.fields["$prefix[service_description]"] =
              othersDescriptionController.text;
          request.fields["$prefix[service_price]"] = othersPriceController.text;
          request.fields["$prefix[price]"] = othersPriceController.text;
          break;

        case ServiceType.colocation:
          request.fields["$prefix[category_id]"] = "$categoryId";
          request.fields["$prefix[service_price_per_night]"] =
              colocationPriceController.text;
          request.fields["$prefix[guests_count]"] =
              colocationPassengerController.text;

          for (int i = 0; i < roomPictures.length; i++) {
            request.files.add(
              await http.MultipartFile.fromPath(
                "$prefix[room_pictures][$i]",
                roomPictures[i],
              ),
            );
          }
          break;

        // Add other cases (paper, rental...) if needed
        default:
          print("❌ Unsupported service type");
          return;
      }

      // Debug print
      print("📦 Fields:");
      request.fields.forEach((k, v) => print("🔑 $k = $v"));

      print("🖼️ Files:");
      request.files.forEach((f) => print("📎 ${f.field} → ${f.filename}"));

      // Step 3: Send request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Success: $responseBody");
        widget.rebuild(52);
        Navigator.pop(context);
      } else {
        print("❌ Error ${response.statusCode}: $responseBody");
      }
    } catch (error) {
      print("❌ Exception: $error");
    }
  }
*/
  void printSelectedServiceData(ServiceType selectedServiceType) {
    switch (selectedServiceType) {
      case ServiceType.colocation:
        print('--- 🏠 Colocation Service ---');
        print('Room Pictures: $roomPictures');
        print('Passengers: ${colocationPassengerController.text}');
        print('Price per night: ${colocationPriceController.text} C\$');
        break;

      case ServiceType.car:
        print('--- 🚗 Car Service ---');
        print('Registration Images: $carRegistrationImages');
        print('Car Pictures: $carPictures');
        print('Passengers: ${carPassengerController.text}');
        print('Service Price: ${carPriceController.text} C\$');
        break;

      case ServiceType.paper:
        print('--- 📄 Paper Service ---');
        List<int> selectedList = selectedIndexes.toList();
        for (int i = 0; i < selectedList.length; i++) {
          int index = selectedList[i];
          final title = (index < services.length) ? services[index] : 'Unknown';
          final controller = (index < paperServicePriceControllers.length)
              ? paperServicePriceControllers[index]
              : null;

          print('Service: $title');
          print('Price: ${controller?.text ?? "N/A"} C\$');
        }
        print(
            'Total: C\$ ${(selectedList.length * pricePerService).toStringAsFixed(0)}');
        print('Ride Service Enabled: $rideServiceEnabled');
        if (rideServiceEnabled) {
          print('Hourly Rate: ${rideHourlyRateController.text} C\$');
        }
        break;

      case ServiceType.others:
        print('--- 🔧 Other Service ---');
        print('Description: ${othersDescriptionController.text}');
        print('Service Price: ${othersPriceController.text} C\$');
        break;

      case ServiceType.rental:
        print('--- 🏠 Rental Service ---');
        print('Description: ${colocationPassengerController.text}');
        print('Price: ${colocationPriceController.text} C\$');
        break;

      case ServiceType.ride:
        print('--- 🚕 Ride Service ---');
        print('Hourly Rate: ${rideHourlyRateController.text} C\$');
        break;
    }
  }
}

/*
  GestureDetector(
                    onTap: () {},
                    child: TextFieldWidget(
                      hintText:
                          "Hi! I'm Badr, a student living in Canada. I'm here to help you settle in smoothly",
                      controller: TextEditingController(),
                      isPassword: false,
                      validationFunction: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Description is required';
                        }
                        return null;
                      },
                      textInputType: TextInputType.text,
                      textFieldWidth: MediaQuery.of(context).size.width,
                      onValueChange: (value) {},
                      maxLines: 2,
                      borderCircular: 10,
                      icon: Icon(
                        Icons.description,
                        color: ColorConstants().primaryColor,
                      ),
                      showIcon: false,
                      isEnabled: false,
                      filledColor: ColorConstants().screenColor,
                    )),
                const SizedBox(height: 20),
                TextFieldWidget(
                  onValueChange: (value) {},
                  hintText: "Describe what you offer in this service.",
                  controller: widget.data['description'],
                  isPassword: false,
                  validationFunction: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Description is required';
                    }
                    return null;
                  },
                  textInputType: TextInputType.text,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  maxLines: 2,
                  borderCircular: 10,
                  icon: Icon(Icons.description,
                      color: ColorConstants().primaryColor),
                  showIcon: false,
                  isEnabled: true,
                  filledColor: ColorConstants().thirdColor,
                ),
                const SizedBox(height: 20),
                TextFieldWidget(
                  onValueChange: (value) {},
                  hintText: "Set your price (CAD)",
                  controller: widget.data['price'],
                  isPassword: false,
                  validationFunction: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Price is required';
                    }
                    return null;
                  },
                  textInputType: TextInputType.number,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  maxLines: 1,
                  borderCircular: 10,
                  icon: Icon(Icons.attach_money,
                      color: ColorConstants().primaryColor),
                  showIcon: false,
                  isEnabled: true,
                  filledColor: ColorConstants().thirdColor,
                ),
                if (type.toString() == "Airport Pickup")
                  PriceCalculatorWidget(pricePerKm: widget.data['price'].text),
                const SizedBox(height: 10),
                if (widget.data['location'] != null)
                  LocationSearchTextFieldWidget(
                    controller: widget.data['location']!,
                    isEnabled: true,
                    filledColor: ColorConstants().thirdColor,
                  ),
                const SizedBox(height: 20),
                Container(
                    margin: const EdgeInsets.only(
                        left: 20), // Set left margin to 20
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 20),
                          child: Row(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment
                                    .start, // Align items to the start of the row
                                crossAxisAlignment: CrossAxisAlignment
                                    .center, // Vertically align items to the center
                                children: [
                                  const SizedBox(
                                      width:
                                          20), // Spacing between the icon and the text
                                  Icon(
                                    Icons
                                        .timeline, // Replace with a relevant Material icon
                                    color: ColorConstants()
                                        .primaryColor, // Icon color
                                    size: 24, // Icon size
                                  ),

                                  HeadingWidget(
                                    title: "MileStones:",
                                    color: ColorConstants().primaryColor,
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Align(
                                alignment: Alignment.center,
                                child: GestureDetector(
                                  onTap: () {
                                    addMileStone(); // Call the function when the icon is tapped
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: ColorConstants().primaryColor,
                                      borderRadius: BorderRadius.circular(
                                          10), // Rounded corners
                                    ),
                                    padding: const EdgeInsets.all(
                                        8), // Padding around the icon
                                    child: Icon(
                                      Icons.add, // Add icon
                                      color: Colors
                                          .white, // White color for the icon
                                      size: 30, // Set the size of the icon
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (int i = 0;
                            i < widget.data['milestones'].length;
                            i++)
                          MileStoneWidget(
                            titleController: widget.data['milestones'][i]
                                ['title']!,
                            descriptionController: widget.data['milestones'][i]
                                ['description']!,
                            onEditTap: () {
                              editMileStone(widget.data['milestones'][i]);
                            },
                            onDeleteTap: () {
                              setState(() {
                                widget.data['milestones'].removeAt(i);
                              });
                            },
                          )
                      ],
                    )),
                SizedBox(
                  height: 20,
                ),
                Container(
                    height: 60,
                    child: TextButtonWidget(
                      buttonWidth: MediaQuery.of(context).size.width,
                      function: () async {
                        if (widget.data['description']?.text?.isEmpty ?? true) {
                          toastWidget(
                              message: "Description is required",
                              isError: true);
                          return;
                        } else if (widget.data['price']?.text?.isEmpty ??
                            true) {
                          toastWidget(
                              message: "Price is required", isError: true);
                          return;
                        } else if (widget.data['milestones'] == null ||
                            widget.data['milestones'].isEmpty) {
                          toastWidget(
                              message: "At least one milestone is required",
                              isError: true);
                          return;
                        } else {
                          for (int i = 0;
                              i < widget.data['milestones'].length;
                              i++) {
                            var milestone = widget.data['milestones'][i];
                            if (milestone['title']?.text?.isEmpty ?? true) {
                              toastWidget(
                                  message:
                                      "Milestone ${i + 1} title is required",
                                  isError: true);
                              return;
                            }
                            if (milestone['description']?.text?.isEmpty ??
                                true) {
                              toastWidget(
                                  message:
                                      "Milestone ${i + 1} description is required",
                                  isError: true);
                              return;
                            }
                          }
                        }

                        widget.rebuild(widget.data);
                        Navigator.pop(context); // Close the modal
                        setState(() {});
                      },
                      text: 'Save Service',
                      fontSize: constants.responsiveFontSize20,
                      padding: constants.responsivePadding15,
                      hasShadow: false,
                      isFilled: false,
                      buttonColor: ColorConstants().primaryColor,
                    )),
                SizedBox(
                  height: 20,
                ),*/
