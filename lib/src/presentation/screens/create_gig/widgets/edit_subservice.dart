import 'dart:convert';

import 'package:canbridge_seller/src/data/models/gig_model.dart';
import 'package:canbridge_seller/src/data/models/sub_service_model.dart';
import 'package:canbridge_seller/src/presentation/mediamanager/mediamanager.dart';
import 'package:canbridge_seller/src/presentation/screens/create_gig/textrpice.dart';
import 'package:canbridge_seller/src/presentation/screens/create_gig/widgets/create_sub_service.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller/src/presentation/widgets/cover.dart';
import 'package:canbridge_seller/src/presentation/widgets/overlay_loading.dart';
import 'package:canbridge_seller/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';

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

class EditSubServiceWidget extends StatefulWidget {
  static const routeName = "/Create-Gig-Screen";
  final List<ServiceModelbeta> services;

  ServiceModelbeta data;

  Function(ServiceModelbeta) rebuild;
  // Constructor to accept data as a parameter
  EditSubServiceWidget(
      {Key? key,
      required this.data,
      required this.rebuild,
      required this.services})
      : super(key: key);

  @override
  _EditSubServiceWidgetState createState() => _EditSubServiceWidgetState();
}

class _EditSubServiceWidgetState extends State<EditSubServiceWidget> {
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
  Set<int> selectedIndexes = {1, 3};
  final List<TextEditingController> paperServicePriceControllers =
      List.generate(6, (_) => TextEditingController());
  final double pricePerService = 625;
  String type = "";
  @override
  void initState() {
    super.initState();

    // Text fields
    othersDescriptionController.text = widget.data.description ?? '';
    othersPriceController.text = widget.data.price ?? '';

    carPassengerController.text = widget.data.passengersCount?.toString() ?? '';
    carPriceController.text = widget.data.pricePerKm?.toString() ?? '';

    colocationPassengerController.text =
        widget.data.guestsCount?.toString() ?? '';
    colocationPriceController.text =
        widget.data.servicePricePerNight?.toString() ?? '';

    rideHourlyRateController.text =
        widget.data.rideServiceHourlyRate?.toString() ?? '';

    // Images
    selectedImages = List<String>.from(widget.data.carRegistration ?? []);
    selectedImages2 = List<String>.from(widget.data.carPictures ?? []);
    print(widget.data.carRegistration);
    carRegistrationImages =
        List<String>.from(widget.data.carRegistration ?? []);
    carPictures = List<String>.from(widget.data.carPictures ?? []);
    roomPictures = List<String>.from(widget.data.roomPictures ?? []);

    // Paper services
    if (widget.data.paperServicesData is List) {
      List<dynamic> paperData = widget.data.paperServicesData;
      for (int i = 0; i < paperData.length; i++) {
        selectedPaperServiceIndexes.add(i);
        if (i < paperServicePriceControllers.length) {
          paperServicePriceControllers[i].text = paperData[i].toString();
        }
      }
    }

    // Ride service
    rideServiceEnabled = widget.data.rideServiceIncluded ?? false;

    // Type
    type = widget.data.category?.name ?? '';
    if (type == "car") {
      selectedServiceType = ServiceType.car;
    } else if (type == "colocation") {
      selectedServiceType = ServiceType.colocation;
    } else {
      selectedServiceType = ServiceType.others;
    }

    // Category ID
    catid = widget.data.category?.id ?? 0;

    // ================= PRINT ALL DATA ORGANIZED =================
    print('''
-------------------- DATA SUMMARY --------------------
Description: ${othersDescriptionController.text}
Others Price: ${othersPriceController.text}

Car:
  Passengers: ${carPassengerController.text}
  Price per km: ${carPriceController.text}
  Registration Images: $carRegistrationImages
  Car Pictures: $carPictures

Colocation:
  Guests: ${colocationPassengerController.text}
  Price per night: ${colocationPriceController.text}
  Room Pictures: $roomPictures

Ride Service:
  Hourly Rate: ${rideHourlyRateController.text}
  Included: $rideServiceEnabled

Paper Services:
  Selected Indexes: $selectedPaperServiceIndexes
  Prices: ${paperServicePriceControllers.map((c) => c.text).toList()}

Type: $type
Selected Service Type: $selectedServiceType
Category ID: $catid
-------------------------------------------------------
''');
  }

  bool isAirportSelectedFunction() {
    // Your logic here
    return true;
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
                  services: [],
                  builded: false,
                  chosencat: (text, ids) {
                    print("////////////////////////////////////////" + text);
                    setState(() {
                      catid = ids;
                      type = text;
                    });
                    if (text == "Airport Pickup") {
                      selectedServiceType = ServiceType.car;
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
                  },
                  controller: TextEditingController(text: type),
                  isAirportSelectedFunction: (bool) {
                    isAirportSelectedFunction();
                  },
                ),
                const SizedBox(height: 10),
                if (type.toString() == "Airport Pickup" ||
                    type.toString() == "Ride")
                  car(),
                if (type.toString() == "Accommodation Assistance" ||
                    type.toString() == "Rental Services")
                  Colocation(),
                if (type.toString() == "Paper Service") paper(),
                if (type.toString() == "Other Services") Others(),
                SizedBox(
                  height: 120,
                )
              ]),
            ])))));
  }

  Widget Colocation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Room Pictures
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Room pictures",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: roomPictures, // 🟢 GLOBAL LIST
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MediaManagerPage(initialMedia: roomPictures),
              ),
            );

            if (result != null && result is List<String>) {
              setState(() {
                roomPictures = result;
              });
            }
          },
        ),

        // Passengers Count
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Passengers count",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Max number of guests supported",
          controller: colocationPassengerController, // 🟢 GLOBAL CONTROLLER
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
              return 'Passenger count is required';
            }
            return null;
          },
        ),

        // Price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Service price per month",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Set your service price (C\$)",
          controller: colocationPriceController, // 🟢 GLOBAL CONTROLLER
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

  Widget car() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Car registration paper / Insurance
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Car registration paper / Insurance",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carRegistrationImages, // 🟢 GLOBAL LIST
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
            "Car pictures",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carPictures, // 🟢 GLOBAL LIST
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MediaManagerPage(initialMedia: carPictures),
              ),
            );

            if (result != null && result is List<String>) {
              setState(() {
                carPictures = result;
              });
            }
          },
        ),

        // Passenger count
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Passengers count",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Number of passengers",
          controller: carPassengerController, // 🟢 GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {
            final parsed = int.tryParse(value ?? "0");
            if (parsed != null && parsed > 8) {
              // Reset value if it exceeds 8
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
            "Service price",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Set your service price (C\$)",
          controller: carPriceController, // 🟢 GLOBAL CONTROLLER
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

  Future<void> callAddServiceAPI(ServiceType selectedServiceType) async {
    _showLoadingDialog();
    try {
      print("pst");
      final dio = Dio();
      final String url =
          "https://api.canbridgeapp.com/api/provider/packages/${1}/add-service";
      final String token = "Bearer ${constants.token}";

      print("🔗 Request URL: $url");

      final Map<ServiceType, int> categoryIds = {
        ServiceType.car: 1,
        ServiceType.rental: 3,
        ServiceType.paper: 4,
        ServiceType.ride: 5,
        ServiceType.others: 6,
        ServiceType.colocation: 7,
      };

      final int? categoryId = categoryIds[selectedServiceType];
      if (categoryId == null) {
        print("❌ Category ID not found");
        Navigator.pop(context);
        return;
      }

      final formMap = <String, dynamic>{};
      formMap["_method"] = "PUT"; // Laravel method spoofing

      switch (selectedServiceType) {
        case ServiceType.car:
          if (carRegistrationImages.isEmpty || carPictures.isEmpty) {
            print("❌ Add car registration and pictures.");
            return;
          }

          final passengers = int.tryParse(carPassengerController.text) ?? 0;
          if (passengers > 8) {
            print("❌ Max 8 passengers allowed.");
            return;
          }

          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][price]": carPriceController.text,
            "services[0][passengers_count]": carPassengerController.text,
            "services[0][price_per_km]": "100",
            "services[0][car_registration]": await MultipartFile.fromFile(
              carRegistrationImages.first,
              filename: pp.basename(carRegistrationImages.first),
            ),
          });

          for (int i = 0; i < carPictures.length; i++) {
            formMap["services[0][car_pictures][$i]"] =
                await MultipartFile.fromFile(
              carPictures[i],
              filename: pp.basename(carPictures[i]),
            );
          }
          break;
        case ServiceType.ride:
          if (carRegistrationImages.isEmpty || carPictures.isEmpty) {
            print("❌ Add car registration and pictures.");
            return;
          }

          final passengers = int.tryParse(carPassengerController.text) ?? 0;
          if (passengers > 8) {
            print("❌ Max 8 passengers allowed.");
            return;
          }

          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][price]": carPriceController.text,
            "services[0][passengers_count]": carPassengerController.text,
            "services[0][price_per_km]": "100",
            "services[0][car_registration]": await MultipartFile.fromFile(
              carRegistrationImages.first,
              filename: pp.basename(carRegistrationImages.first),
            ),
          });

          for (int i = 0; i < carPictures.length; i++) {
            formMap["services[0][car_pictures][$i]"] =
                await MultipartFile.fromFile(
              carPictures[i],
              filename: pp.basename(carPictures[i]),
            );
          }
          break;

        case ServiceType.paper:
          if (selectedIndexes.isEmpty) {
            print("❌ No paper services selected.");
            return;
          }
          print("mehdi");
          for (int index in selectedIndexes) {
            if (index >= services.length ||
                index >= paperServicePriceControllers.length) {
              print("❌ Selected index $index out of range.");
              return;
            }

            final serviceKey = services[index]; // e.g. "SIN number"
            final price = paperServicePriceControllers[index].text;

            // Correct structure: services[ServiceName][price] and category_id
            formMap["services[services][$serviceKey][price]"] = price;
            // replace with your real category ID (e.g. 1)
          }

          // Required field
          formMap["address_of_residence"] = "test";
          formMap["services[category_id]"] = categoryId.toString();
          // Optional ride service
          formMap["ride_service_included"] = rideServiceEnabled;
          if (rideServiceEnabled) {
            formMap["ride_service_hourly_rate"] = rideHourlyRateController.text;
          }

          // Optional (if updating via POST method override)
          formMap["_method"] = "PUT";

          break;

        case ServiceType.others:
          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][service_description]":
                othersDescriptionController.text,
            "services[0][service_price]": othersPriceController.text,
            "services[0][price]": othersPriceController.text,
          });
          break;

        case ServiceType.colocation:
          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][service_price_per_night]":
                colocationPriceController.text,
            "services[0][guests]": "2",
            "services[0][price]": "40",
            "services[0][guests_count]": colocationPassengerController.text,
          });

          for (int i = 0; i < roomPictures.length; i++) {
            formMap["services[0][room_pictures][$i]"] =
                await MultipartFile.fromFile(
              roomPictures[i],
              filename: pp.basename(roomPictures[i]),
            );
          }
          break;

        case ServiceType.rental:
          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][description]": colocationPassengerController.text,
            "services[0][price]": colocationPriceController.text,
          });

          for (int i = 0; i < roomPictures.length; i++) {
            formMap["services[0][room_pictures][$i]"] =
                await MultipartFile.fromFile(
              roomPictures[i],
              filename: pp.basename(roomPictures[i]),
            );
          }
          break;

        default:
          print("❌ Unsupported service type");
          Navigator.pop(context);
          return;
      }

      final formData = FormData.fromMap(formMap);
      for (var field in formData.fields) {
        print("📤 ${field.key}: ${field.value}");
      }
      final response = await dio.post(
        url,
        data: formData,
        options: Options(
          headers: {
            "Authorization": token,
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Service(s) added successfully: ${response.data}");
        // widget.rebuild();
        Navigator.pop(context);
        Navigator.pop(context);
      } else {
        Navigator.pop(context);
        print("❌ Error ${response.statusCode}: ${response.data}");
      }
    } catch (error) {
      Navigator.pop(context);
      print("❌ Exception: $error");
      if (error is DioException && error.response != null) {
        print("💥 Dio Error Response: ${error.response!.data}");
      }
    }
  }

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
}
