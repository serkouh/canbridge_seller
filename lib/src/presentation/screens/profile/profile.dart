import 'dart:convert';

import 'package:canbridge_seller/src/presentation/widgets/drawer/drawer.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/user_model.dart';
import '../../controllers/user_controller.dart';
import '/src/presentation/screens/profile/widgets/document.dart';
import '/src/presentation/screens/profile/widgets/verification_item.dart';
import 'package:flutter/material.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';
import '../../widgets/languages.dart';
import '../../widgets/location_search_text_field.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';
import 'package:dio/dio.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = "/Profile-Screen";
  @override
  State<StatefulWidget> createState() {
    return _ProfileScreenState();
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController locationController =
      TextEditingController(text: "morroco tanger");

  bool editName = false;
  bool editlastName = false;
  bool editEmail = false;
  bool editPhoneNumber = false;
  bool editLocation = false;
  String latitude = "";
  String lontitude = "";
  final TextEditingController nameController =
      TextEditingController(text: "Sid");
  final TextEditingController lastnameController =
      TextEditingController(text: "Sid");
  final TextEditingController emailController =
      TextEditingController(text: "zaidahmed@gmail.com");
  final TextEditingController phoneNumberController =
      TextEditingController(text: "123123123123");
  List<TextEditingController> languageControllers = [TextEditingController()];

  final UserController _userController = GetIt.I<UserController>();
  UserModel? _user;
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }

  Future<void> fetchProfileData() async {
    try {
      setState(() {
        isLoading = true;
      });
      await _userController.setUserProfile();
      print("+++++++++++++++++++++++++++++++++");
      setState(() {
        _user = _userController.user;
        if (_user != null) {
          print("1");

          nameController.text = "${_userController.user!.firstName!}";
          print("2");
          lastnameController.text = "${_userController.user!.lastName!}";
          emailController.text = _userController.user!.email!;
          print("3");

          phoneNumberController.text = _userController.user!.phoneNumber!;
          print("4");

          locationController.text = _userController.user?.location ?? "";
          print("5");
          latitude = _userController.user?.Latitude ?? "";
          lontitude = _userController.user?.lontitude ?? "";

          languageControllers.clear();
          print("////////////////////////////");
          print(_userController.user!.languages);
          if (_userController.user!.languages != null) {
            for (String language in _userController.user!.languages!) {
              languageControllers.add(TextEditingController(
                text: language[0].toUpperCase() + language.substring(1),
              ));
            }
          }
        }
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String tab = "Profile";

  updateTab(String tab) {
    this.tab = tab;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F5FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {
              // Action pour les 3 points
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : CoverWidget(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Top Bar

                    _buildAvatarSection(context),
                    const SizedBox(height: 24),
                    Card(
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(children: [
                          _buildInfoTile(
                            "First name",
                            nameController.text,
                          ),
                          _buildDivider(),
                          _buildInfoTile(
                            "Last name",
                            lastnameController.text,
                          ),
                          _buildDivider(),
                          _buildInfoTile(
                            "Email",
                            emailController.text,
                          ),
                          _buildDivider(),
                          _buildInfoTile(
                            "Phone Number",
                            phoneNumberController.text,
                          ),
                        ])),
                    const SizedBox(
                      height: 20,
                    ),
                    _buildVerificationSection(),
                    const SizedBox(
                      height: 20,
                    ),
                    Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: constants.responsivePadding20,
                        vertical: constants.responsivePadding10,
                      ),
                      decoration: BoxDecoration(
                        color: ColorConstants().screenColor,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                EdgeInsets.all(constants.responsivePadding15),
                            child: Row(
                              children: [
                                Text(
                                  "Languages",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: constants.responsiveFontSize14,
                                  ),
                                ),
                                const Spacer(),
                                InkWell(
                                  onTap: () {
                                    languageControllers
                                        .add(TextEditingController());
                                    setState(() {});
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(
                                        constants.responsivePadding5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: ColorConstants().primaryColor,
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: ColorConstants().screenColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (int index = 0;
                              index < languageControllers.length;
                              index++)
                            Column(
                              children: [
                                if (index > 0)
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: constants.responsivePadding15,
                                      vertical: 5,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Languages",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize:
                                                constants.responsiveFontSize14,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            languageControllers.removeAt(index);
                                            setState(() {});
                                          },
                                          child: Container(
                                            padding: EdgeInsets.all(
                                                constants.responsivePadding5),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              color:
                                                  ColorConstants().primaryColor,
                                            ),
                                            child: Icon(
                                              Icons.remove,
                                              color:
                                                  ColorConstants().screenColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: constants.responsivePadding15,
                                  ),
                                  child: LanguagesWidget(
                                    onLanguageSelected: (lang) {
                                      setState(() {
                                        languageControllers[index].text = lang;
                                      });
                                    },
                                    value: languageControllers[index].text,
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    DocumentWidget(
                      title: "Id",
                      imgUrl: _user?.documents?.id?.url,
                      expDate: _user?.documents?.id?.expDate,
                    ),
                    DocumentWidget(
                      title: "CV",
                      imgUrl: _user?.documents?.cv?.url,
                      expDate: _user?.documents?.cv?.expDate,
                    ),
                    DocumentWidget(
                      title: "Certificate",
                      imgUrl: _user?.documents?.certificate?.url,
                      expDate: _user?.documents?.certificate?.expDate,
                    ),
                    Center(
                      child: TextButtonWidget(
                        buttonWidth: MediaQuery.of(context).size.width * 0.5,
                        function: () async {
                          await updateuser();
                          FocusScope.of(context).unfocus();
                        },
                        text: 'Save',
                        fontSize: constants.responsiveFontSize20,
                        padding: constants.responsivePadding15,
                        hasShadow: false,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      ),
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future updateuser() async {
    String baseUrl = "https://api.canbridgeapp.com/api";

    try {
      final dio = Dio();

      // Construct JSON data
      final jsonData = {
        "first_name": nameController.text,
        "last_name": lastnameController.text,
        "email": emailController.text,
        "phone_number": phoneNumberController.text,
        "location": {
          "latitude": latitude,
          "longitude": lontitude,
          "address": locationController.text,
        },
        "language": languageControllers
            .map((controller) => controller.text)
            .toList(), // Converts languageControllers to a list of strings
      };

// Print JSON data for debugging
      print("JSON Data: ${jsonEncode(jsonData)}");

// Send PUT request with JSON data
      final response = await dio.put(
        "$baseUrl/provider/profile/update-profile",
        data: jsonEncode(jsonData), // Convert map to JSON string
        options: Options(
          headers: {
            'Authorization':
                'Bearer ${constants.token}', // Replace with your token
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      print("Response Data: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("Registration Successful");
        final data = response.data;

        // Check if the response contains valid data
        if (data is Map && data.containsKey('token')) {
          // Extract the token
          final token = "${data['token']}";

          // Store the token in constants
          constants.token = token;

          // Save the token in SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();
          await prefs.setString("first_name", nameController.text);
          await prefs.setString("last_name", lastnameController.text);
          await prefs.setString("email", emailController.text);

          print("Token stored successfully: $token");
        } else {
          print("Token not found in response.");
        }
        //  navigatorKey.currentState?.pushReplacementNamed(HomeScreen.routeName);
        toastWidget(message: "profile updated suscefully", isError: false);
      } else {
        print("Failed with status code: ${response.data}");
      }
    } catch (error) {
      print("Error occurred: $error");

      if (error is DioException) {
        print("DioException occurred.");
        if (error.response != null) {
          // Detailed error response
          print("Error Response Status: ${error.response?.statusCode}");
          print("Error Response Data: ${error.response?.data}");
          print("Error Response Headers: ${error.response?.headers}");
          toastWidget(message: error.response?.data['message'], isError: false);
        } else {
          print("No response data available for this error.");
        }
      } else {
        print("Unexpected Error: $error");
      }
    }
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(constants.responsivePadding20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              child: SvgPicture.asset("assets/svgs/menu_icon.svg")),
          HeadingWidget(
            title: 'Profile',
            color: ColorConstants().secondaryColor,
          ),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

// Reusable Avatar Section
  Widget _buildAvatarSection(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: Colors.grey,
          backgroundImage: _user!.profilePicture == null
              ? const AssetImage('assets/images/profile.jpg')
              : NetworkImage(_user!.profilePicture!),
        ),
        const SizedBox(height: 12),
        Text(
          "${nameController.text} ${lastnameController.text}",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return GestureDetector(
      onTap: () {
        // Tu peux gérer la navigation ici
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

// Reusable editable field with label & toggle
  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    required bool isEditing,
    required VoidCallback onToggle,
  }) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(top: constants.responsivePadding10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: constants.responsiveFontSize14,
                  color: ColorConstants().secondaryColor.withOpacity(0.75),
                ),
              ),
              InkWell(
                onTap: onToggle,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  decoration: BoxDecoration(
                    color: ColorConstants().secondaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isEditing ? "Save" : "Edit",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: constants.responsiveFontSize14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFieldWidget(
          hintText: label,
          controller: controller,
          isPassword: false,
          validationFunction: (value) =>
              (value == null || value.isEmpty) ? '$label is required' : null,
          textInputType: TextInputType.text,
          textFieldWidth: double.infinity,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: const Icon(Icons.edit),
          showIcon: false,
          isEnabled: isEditing,
          filledColor: ColorConstants().screenColor,
        ),
      ],
    );
  }

// Verification Section
  Widget _buildVerificationSection() {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text('Verification Status',
                style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    color: ColorConstants().Greytext)),
          ),
          _buildDivider(),
          _buildVerificationTile(
              'Email', 'verified', Colors.green, Colors.white, false),
          _buildDivider(),
          _buildVerificationTile('Phone number', 'verify now',
              const Color(0xffFFA500), Colors.white, true),
        ],
      ),
    );
  }

  Widget _buildVerificationTile(String label, String status, Color bgColor,
      Color textColor, bool isButton) {
    return GestureDetector(
      onTap: isButton
          ? () {
              // Tu peux gérer la vérification ici
            }
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.only(left: 16),
      child: Divider(
        height: 0.5,
        color: ColorConstants().borderColor,
      ),
    );
  }
}
