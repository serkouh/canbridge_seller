import 'dart:convert';
import 'dart:developer';

import 'package:canbridge_seller/src/core/questions.dart';
import 'package:canbridge_seller/src/data/models/gig_model.dart';
import 'package:canbridge_seller/src/data/models/sub_service_model.dart';
import 'package:canbridge_seller/src/presentation/screens/create_gig/widgets/edit_subservice.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:http/http.dart' as http;

import '/src/presentation/controllers/gig_controller.dart';
import '/src/presentation/screens/create_gig/widgets/create_sub_service.dart';
import '/src/presentation/widgets/cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../provider/screen_provider.dart';
import '../../widgets/card.dart';
import '../../widgets/heading.dart';
import '../../widgets/icon_button.dart';
import '../../widgets/overlay_loading.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';
import 'package:dio/dio.dart';

class CreateGigScreen extends StatefulWidget {
  CreateGigScreen({
    super.key,
    required this.maindata,
    required this.updategigs,
  });
  GigModel? maindata;
  final Function updategigs;

  static const routeName = "/Create-Gig-Screen";

  @override
  State<CreateGigScreen> createState() => _CreateGigScreenState();
}

class _CreateGigScreenState extends State<CreateGigScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _init = true;
  List subServices = [];
  List<ServiceModelbeta> subServicestosend = [];
  String? gigId;
  int activeStep = 0;
  int? packageId;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController thirdcontroller =
      TextEditingController(text: "wa shaybi");
  final GigController _gigController = GetIt.I<GigController>();
  Future<GigModel?> fetchGigPackage(int packageId) async {
    final Dio dio = Dio();
    final String url =
        'https://api.canbridgeapp.com/api/provider/packages/$packageId';

    try {
      // Set Authorization header
      final Map<String, String> headers = {
        'Authorization':
            'Bearer ${constants.token}', // Make sure `constants.token` is defined
        'Accept': 'application/json',
      };

      final response = await dio.get(
        url,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data['data']; // extract "data" object
        final GigModel gig = GigModel.fromJson(data);
        return gig;
      } else {
        print('❌ Failed to fetch data. Status Code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Error fetching gig package: $e');
      return null;
    }
  }

  GigModel? gigDetails;
  bool isLoading = false;

  Future<void> loadGig() async {
    setState(() => isLoading = true);
    gigDetails = await fetchGigPackage(packageId ?? 0);
    widget.maindata = gigDetails;
    subServicestosend = gigDetails!.services;
    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();

    if (widget.maindata != null) {
      GigModel data = widget.maindata!;

      // Set top-level fields
      titleController.text = data.title;
      descriptionController.text = data.description;
      gigId = data.id.toString();

      /*   subServices = data.services.map((service) {
        print(service.id);
        return {
          "id": service.id,
          "title": TextEditingController(text: service.title),
          "description": TextEditingController(text: service.description),
          "price": TextEditingController(text: service.price),
          "category_id":
              TextEditingController(text: service.category.id!.toString()),
        };
      }).toList();*/

      // store as original model if needed for sending later
    }
  }

  Future<int?> submitPackage({
    required String title,
    required String description,
    required String providerSection,
  }) async {
    const String url = "https://api.canbridgeapp.com/api/provider/packages";
    final String token = 'Bearer ${constants.token}';

    final uri = Uri.parse(url);

    var request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = token
      ..fields['title'] = title
      ..fields['description'] = description
      ..fields['provider_section'] = providerSection;

    try {
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(responseBody);
        final int packageId = decoded['package'];
        print("✅ Package created with ID: $packageId");
        return packageId;
      } else {
        print("❌ Error: ${response.statusCode}");
        print("Body: $responseBody");
      }
    } catch (e) {
      print("⚠️ Exception: $e");
    }

    return null; // return null if failed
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
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (activeStep != 3)
                  Container(
                    height: 60,
                    child: Consumer(builder: (context, ref, child) {
                      return TextButtonWidget(
                        borderCircular: 40,
                        buttonWidth: MediaQuery.of(context).size.width * 0.9,
                        function: () async {
                          try {
                            _showLoadingDialog(); // ✅ Show loader immediately

                            if (gigId == null && activeStep != 0) {
                              Navigator.pop(context); // Close loader
                              Navigator.pop(context); // Pop main context
                              widget.updategigs();
                            } else if (activeStep == 0) {
                              final title = titleController.text.trim();
                              final description =
                                  descriptionController.text.trim();
                              final section = thirdcontroller.text.trim();

                              if (title.isNotEmpty && description.isNotEmpty) {
                                packageId = await submitPackage(
                                  title: title,
                                  description: description,
                                  providerSection: section,
                                );

                                if (packageId != null) {
                                  print('Stored package ID: $packageId');
                                  await loadGig();

                                  // ✅ Dismiss loader before updating UI

                                  setState(() {
                                    activeStep++;
                                  });
                                } else {
                                  toastWidget(
                                      message:
                                          "Une erreur s’est produite lors de la sauvegarde.",
                                      isError: true);
                                }
                              } else {
                                // ❌ Validation error
                                if (Navigator.canPop(context))
                                  Navigator.pop(context);
                                toastWidget(
                                    message:
                                        "Veuillez remplir le titre et la description.",
                                    isError: true);
                                print("Please fill title and description");
                              }
                            }
                          } catch (e) {
                            // ❌ On exception
                            if (Navigator.canPop(context))
                              Navigator.pop(context);
                            toastWidget(message: "Erreur : $e", isError: true);
                            print("Error: $e");
                          } finally {
                            // ✅ Ensure loader dismissed even if something unexpected happens
                            if (Navigator.canPop(context))
                              Navigator.pop(context);
                          }
                        },
                        text: activeStep == 0
                            ? "Next"
                            : (gigId != null ? "Update" : 'Save'),
                        fontSize: constants.responsiveFontSize20,
                        padding: constants.responsivePadding15,
                        hasShadow: true,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      );
                    }),
                  )
              ],
            ),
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
                        if (activeStep != 0) {
                          setState(() {
                            activeStep--;
                            return;
                          });
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Icon(
                        Icons.arrow_back,
                        color: ColorConstants().secondaryColor,
                        // ),
                      ),
                    ),
                    HeadingWidget(
                      title:
                          gigId == null ? 'Package creation' : "Update package",
                      color: ColorConstants().secondaryColor,
                    ),
                    SizedBox(
                      width: 30,
                    ),
                    // QuestionMarkFAB(),
                  ],
                ),
              ),
              Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /*  if (activeStep == 0)
                      HeadingWidget(
                          title: "Service Package",
                          color: ColorConstants().primaryColor),*/
                    if (activeStep == 0)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 16, left: 16, bottom: 8),
                              child: Text(
                                "Services package title",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              )),
                          TextFieldWidget(
                            hintText: "Service Package Title",
                            controller: titleController,
                            isPassword: false,
                            validationFunction: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Service Package Title is required';
                              }
                              return null;
                            },
                            textInputType: TextInputType.emailAddress,
                            textFieldWidth: MediaQuery.of(context).size.width,
                            onValueChange: (value) {},
                            maxLines: 1,
                            borderCircular: 10,
                            icon: Icon(
                              Icons.title,
                              color: ColorConstants().primaryColor,
                            ),
                            showIcon: false,
                            isEnabled: true,
                            filledColor: ColorConstants().screenColor,
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 16, left: 16, bottom: 8),
                              child: Text(
                                "Services package description",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              )),
                          TextFieldWidget(
                            hintText:
                                "This package is perfectly for all people whoare coming to Canada for the first time andwant to get the best onboarding",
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
                            onValueChange: (value) {},
                            maxLines: 3,
                            borderCircular: 10,
                            icon: Icon(
                              Icons.description,
                              color: ColorConstants().primaryColor,
                            ),
                            showIcon: false,
                            isEnabled: true,
                            filledColor: ColorConstants().screenColor,
                          ),
                          /*const SizedBox(
                            height: 10,
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 16, left: 16, bottom: 8),
                              child: Text(
                                "Tell others about yourself",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              )),
                          TextFieldWidget(
                            hintText:
                                "Hi! I'm Badr, a student living in Canada. I'm here to help you settle in smoothly",
                            controller: thirdcontroller,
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
                            isEnabled: true,
                            filledColor: ColorConstants().screenColor,
                          ),*/
                        ],
                      ),
                    if (activeStep == 1)
                      Container(
                        margin: EdgeInsets.only(
                            top: constants.responsivePadding20,
                            right: constants.responsivePadding20,
                            bottom: constants.responsivePadding20),
                        child: Row(
                          children: [
                            HeadingWidget(
                                title: "",
                                color: ColorConstants().primaryColor),
                            const Spacer(),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 300),
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    subServices.add({
                                      "title": TextEditingController(),
                                      "description": TextEditingController(),
                                      "price": TextEditingController(),
                                      "category_id": TextEditingController(),
                                      // "location": TextEditingController(),
                                      "milestones": [
                                        {
                                          "title": TextEditingController(),
                                          "description":
                                              TextEditingController(),
                                        }
                                      ]
                                    });
                                  });
                                  navigatorKey.currentState?.push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CreateSubServiceWidget(
                                        services:
                                            widget.maindata?.services ?? [],
                                        packageId: packageId ?? 0,
                                        rebuild: (packageId) {
                                          loadGig();
                                        },
                                        // data: subServices.last,
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor:
                                      Colors.white, // White background
                                  side: BorderSide(
                                      color: Colors.blue, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 6, horizontal: 12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Add new service',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Icon(Icons.add,
                                        color:
                                            Colors.blue), // Icon on the right
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (activeStep == 1) ...[
                      if (subServicestosend.isNotEmpty)
                        for (int index = 0;
                            index < subServicestosend.length;
                            index++)
                          CartItem(
                            services: subServicestosend,
                            data: subServicestosend[index],
                          )
                      else
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 100, 20, 0),
                          child: Center(
                            child: Text(
                              "No services found.\nPlease create services for your package to continue.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                    ]
                  ],
                ),
              ),
              const SizedBox(
                height: 60,
              ),
            ],
          ),
        )),
      ),
    );
  }

  dynamic toText(dynamic value) {
    if (value is TextEditingController) {
      return value.text;
    }
    return value?.toString() ?? ""; // Convert null or other types to a string
  }
}

class CartItem extends StatefulWidget {
  final ServiceModelbeta data;
  final List<ServiceModelbeta> services;

  const CartItem({
    Key? key,
    required this.data,
    required this.services,
  }) : super(key: key);

  @override
  _CartItemState createState() => _CartItemState();
}

class _CartItemState extends State<CartItem> {
  late ServiceModelbeta itemData;
  bool isExpanded = false;

  @override
  void initState() {
    super.initState();
    itemData = widget.data;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: ColorConstants().borderColor,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            child: Row(
              children: [
                Image.asset(
                  getIconForService(itemData.category?.name ?? ""),
                  width: 22,
                  height: 22,
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    itemData.title ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditSubServiceWidget(
                          services: widget.services,
                          data: itemData,
                          rebuild: (updatedData) {
                            // Refresh the parent widget if needed
                            setState(() {});
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          /* Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemData.description ?? "",
                  style: TextStyle(
                    color: ColorConstants().Greytext,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.person, size: 20, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                      "${itemData.passengersCount ?? 0} Passagers",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      "Price starting from : ",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      "${itemData.price} C\$",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  "Next step :",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    "Booking confirmation",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          )*/
        ],
      ),
    );
  }
}

class UpdateGigScreen extends StatefulWidget {
  UpdateGigScreen({
    super.key,
    required this.initialData,
    required this.onUpdate,
  });

  GigModel initialData;
  final Function(GigModel) onUpdate;

  @override
  State<UpdateGigScreen> createState() => _UpdateGigScreenState();
}

class _UpdateGigScreenState extends State<UpdateGigScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController sectionController =
      TextEditingController(text: "wesh");

  late List<ServiceModelbeta> subServices;
  List subServicesdynamic = [];

  Future fetchGigPackage() async {
    final Dio dio = Dio();
    final String url =
        'https://api.canbridgeapp.com/api/provider/packages/${widget.initialData.id}';

    try {
      // Set Authorization header
      final Map<String, String> headers = {
        'Authorization':
            'Bearer ${constants.token}', // Make sure `constants.token` is defined
        'Accept': 'application/json',
      };

      final response = await dio.get(
        url,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        setState(() {
          widget.initialData = GigModel.fromJson(data);
          titleController.text = widget.initialData.title;
          descriptionController.text = widget.initialData.description;
          sectionController.text = widget.initialData.providerSection ?? '';
          subServices = widget.initialData.services;
        });
      } else {
        print('❌ Failed to fetch data. Status Code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Error fetching gig package: $e');
      return null;
    }
  }

  int activeStep = 0;
  @override
  void initState() {
    super.initState();
    // Prefill controllers with passed data
    titleController.text = widget.initialData.title;
    descriptionController.text = widget.initialData.description;
    sectionController.text = widget.initialData.providerSection ?? '';
    subServices = widget.initialData.services;
  }

  /// Function to print all gig data from the form
  void printGigData() {
    final updatedGig = GigModel(
      status: widget.initialData.status,
      provider: widget.initialData.provider,
      createdAt: widget.initialData.createdAt,
      id: widget.initialData.id,
      title: titleController.text,
      description: descriptionController.text,
      providerSection: sectionController.text,
      services: subServices,
    );

    log("Updated Gig Data: ${jsonEncode(updatedGig.toJson())}");
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: ColorConstants().screenColor,
      resizeToAvoidBottomInset: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: isKeyboardVisible
          ? null // hide button when keyboard is open
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    height: 60,
                    child: Consumer(builder: (context, ref, child) {
                      return TextButtonWidget(
                        borderCircular: 40,
                        buttonWidth: MediaQuery.of(context).size.width * 0.9,
                        function: () async {
                          if (activeStep == 0) {
                            setState(() => activeStep = 1);
                          } else {
                            _updateGig();
                          }
                        },
                        text: activeStep == 0 ? "Next" : "Update Gig",
                        fontSize: constants.responsiveFontSize20,
                        padding: constants.responsivePadding15,
                        hasShadow: true,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      );
                    })),
              ],
            ),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar like first screen
            Container(
              margin: EdgeInsets.all(constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  HeadingWidget(
                    title: "Edit package",
                    color: ColorConstants().secondaryColor,
                  ),
                  SizedBox(
                    width: 30,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (activeStep == 0) ...[
                      Form(
                          key: _formKey,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFieldWidget(
                                  controller: titleController,
                                  hintText: "Service Package Title",
                                  isPassword: false,
                                  validationFunction: (value) =>
                                      value!.isEmpty ? "Title required" : null,
                                  textInputType: TextInputType.emailAddress,
                                  textFieldWidth:
                                      MediaQuery.of(context).size.width,
                                  onValueChange: (value) {},
                                  maxLines: 1,
                                  borderCircular: 10,
                                  icon: Icon(
                                    Icons.title,
                                    color: ColorConstants().primaryColor,
                                  ),
                                  showIcon: false,
                                  isEnabled: true,
                                  filledColor: ColorConstants().screenColor,
                                ),
                                const SizedBox(height: 12),
                                TextFieldWidget(
                                  controller: descriptionController,
                                  hintText: "Package Description",
                                  isPassword: false,
                                  validationFunction: (value) => value!.isEmpty
                                      ? "Description required"
                                      : null,
                                  textInputType: TextInputType.text,
                                  maxLines: 3,
                                  textFieldWidth:
                                      MediaQuery.of(context).size.width,
                                  onValueChange: (value) {},
                                  borderCircular: 10,
                                  icon: Icon(
                                    Icons.description,
                                    color: ColorConstants().primaryColor,
                                  ),
                                  showIcon: false,
                                  isEnabled: true,
                                  filledColor: ColorConstants().screenColor,
                                ),
                                const SizedBox(height: 12),
                                TextFieldWidget(
                                  controller: sectionController,
                                  hintText: "Tell others about yourself",
                                  isPassword: false,
                                  validationFunction: (value) => value!.isEmpty
                                      ? "Section required"
                                      : null,
                                  textInputType: TextInputType.text,
                                  textFieldWidth:
                                      MediaQuery.of(context).size.width,
                                  onValueChange: (value) {},
                                  maxLines: 2,
                                  borderCircular: 10,
                                  icon: Icon(
                                    Icons.description,
                                    color: ColorConstants().primaryColor,
                                  ),
                                  showIcon: false,
                                  isEnabled: true,
                                  filledColor: ColorConstants().screenColor,
                                ),
                                const SizedBox(height: 20)
                              ])),
                      const SizedBox(height: 16),
                    ],
                    if (activeStep == 1) ...[
                      // Example service list placeholder
                      Row(children: [
                        const Text(
                          "Services",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Expanded(
                            // <-- Fix: gives bounded width
                            child: Container(
                          margin: EdgeInsets.only(
                              top: constants.responsivePadding20,
                              right: constants.responsivePadding20,
                              bottom: constants.responsivePadding20),
                          child: Row(
                            children: [
                              HeadingWidget(
                                  title: "",
                                  color: ColorConstants().primaryColor),
                              const Spacer(),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 300),
                                child: OutlinedButton(
                                  onPressed: () {
                                    subServicesdynamic.add({
                                      "title": TextEditingController(),
                                      "description": TextEditingController(),
                                      "price": TextEditingController(),
                                      "category_id": TextEditingController(),
                                      // "location": TextEditingController(),
                                      "milestones": [
                                        {
                                          "title": TextEditingController(),
                                          "description":
                                              TextEditingController(),
                                        }
                                      ]
                                    });

                                    navigatorKey.currentState?.push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            CreateSubServiceWidget(
                                          services:
                                              widget.initialData.services ?? [],
                                          packageId: widget.initialData.id ?? 0,
                                          rebuild: (packageId) {
                                            fetchGigPackage();
                                          },
                                          //  data: subServicesdynamic,
                                        ),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        Colors.white, // White background
                                    side: BorderSide(
                                        color: Colors.blue, width: 1.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 6, horizontal: 12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Add new',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Icon(Icons.add,
                                          color:
                                              Colors.blue), // Icon on the right
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ))
                      ]),
                      const SizedBox(height: 8),
                      for (int index = 0;
                          index < widget.initialData.services.length;
                          index++)
                        CartItem(
                          services: widget.initialData.services,
                          data: widget.initialData.services[index],
                        ),
                      const SizedBox(height: 80), // Space for floating button
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateGig() {
    // Your update API call here
    print("Updating gig: ${titleController.text}");
    widget.onUpdate(widget.initialData);
    Navigator.pop(context);
    ; // Close after updating
  }
}
