import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:canbridge_seller/src/presentation/widgets/drawer/drawer.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // <--- NEW IMPORT
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geocoding/geocoding.dart'; // For reverse geocoding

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
  // --- STATE VARIABLES ---
  List<String> languages = [""];

  // Edit Toggles
  bool _isEditingFullName = false;
  bool _isEditingEmail = false;
  bool _isEditingPhone = false;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  // Location Data
  String? _address;
  String? _latitude;
  String? _longitude;

  // --- GOOGLE MAPS STATE ---
  final Completer<GoogleMapController> _mapController = Completer();
  Set<Marker> _markers = {};
  // Default position (e.g., Tangier, Morocco) - change as needed
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(35.7595, -5.8340),
    zoom: 12,
  );

  List<TextEditingController> languageControllers = [TextEditingController()];

  final UserController _userController = GetIt.I<UserController>();
  UserModel? _user;
  bool isLoading = false;

  // Documents & Files
  File? profilePictureFile;
  File? idFile;
  String? idExp;
  File? cvFile;
  String? cvExp;
  File? certificateFile;
  String? certificateExp;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    fetchProfileData();
    fetchProfileData2();
  }

  // --- API LOGIC ---

  Future<void> fetchProfileData2() async {
    try {
      setState(() => isLoading = true);

      final dio = Dio();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await dio.get(
        "https://apis.nuancestraiteur.com/api/provider/user",
        options: Options(
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      final data = response.data["data"];

      // Fill Text Fields
      nameController.text = data["first_name"] ?? "";
      lastnameController.text = data["last_name"] ?? "";
      emailController.text = data["email"] ?? "";
      phoneNumberController.text = data["phone_number"] ?? "";

      // Initialize Location from API if available
      _latitude = data["latitude"];
      _longitude = data["longitude"];
      _locationController.text = data["address"] ?? "";
      await prefs.setString(
        'user_profile_picture',
        data["profile_picture"]?.toString() ?? '',
      );
      // Update Map if we have coordinates
      if (_latitude != null && _longitude != null) {
        _updateMapPosition(double.tryParse(_latitude!) ?? 0.0,
            double.tryParse(_longitude!) ?? 0.0);
      }

      // Handle Languages
      languageControllers.clear();
      final langs = data["languages"];

      if (langs != null && langs is List && langs.isNotEmpty) {
        final List<String> cleaned = langs
            .map((lang) {
              final trimmed = lang.toString().trim();
              return trimmed;
            })
            .where((l) => l.isNotEmpty)
            .map((l) {
              return l[0].toUpperCase() + l.substring(1);
            })
            .toList();

        final String combined = cleaned.join(", ");

        if (languages.isEmpty) {
          languages.add(combined);
        } else {
          languages[0] = combined;
        }
        setState(() {});
      } else {
        languageControllers.add(TextEditingController());
      }

      setState(() {
        _user = UserModel.fromJson(data);
      });

      setState(() => isLoading = false);
    } catch (e) {
      print("FETCH PROFILE ERROR: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchProfileData() async {
    try {
      setState(() => isLoading = true);
      await _userController.setUserProfile();
      setState(() {
        _user = _userController.user;
        if (_user != null) {
          nameController.text = _user!.firstName ?? "";
          lastnameController.text = _user!.lastName ?? "";
          emailController.text = _user!.email ?? "";
          phoneNumberController.text = _user!.phoneNumber ?? "";

          idExp = _user?.documents?.id?.expDate;
          cvExp = _user?.documents?.cv?.expDate;
          certificateExp = _user?.documents?.certificate?.expDate;
        }
        isLoading = false;
      });
    } catch (e) {
      print("fetchProfileData error: $e");
      setState(() => isLoading = false);
    }
  }

  // --- MAP HELPER LOGIC ---
  Future<void> _updateMapPosition(double lat, double lng) async {
    final GoogleMapController controller = await _mapController.future;

    // 1. Move Camera
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(lat, lng), zoom: 15),
    ));

    // 2. Add/Update Marker
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId("selected-location"),
          position: LatLng(lat, lng),
        )
      };
    });
  }

  // --- FILE PICKING LOGIC ---

  Future<File?> pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.single.path != null) {
      return File(result.files.single.path!);
    }
    return null;
  }

  Future<String?> pickExpirationDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) {
      return "${selected.year}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}";
    }
    return null;
  }

  void openDocumentPicker({
    required String title,
    required Function(File file) onDocumentSelected,
    required Function(String expDate) onExpirationSelected,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.upload_file, size: 28),
                title: const Text("Choose Document"),
                onTap: () async {
                  final picked = await pickDocument();
                  if (picked != null) onDocumentSelected(picked);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month, size: 28),
                title: const Text("Select Expiration Date"),
                onTap: () async {
                  final date = await pickExpirationDate();
                  if (date != null) onExpirationSelected(date);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  // --- SAVE & UPDATE LOGIC ---

  Future<bool> uploadProfilePictureIfNeeded() async {
    if (profilePictureFile == null) return true;
    try {
      setState(() => isLoading = true);
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? constants.token;
      final dio = Dio();
      final form = FormData.fromMap({
        '_method': 'PUT',
        'profile_picture': await MultipartFile.fromFile(
          profilePictureFile!.path,
          filename: profilePictureFile!.path.split('/').last,
        ),
      });

      final resp = await dio.post(
        "https://apis.nuancestraiteur.com/api/provider/profile/picture",
        data: form,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        }),
      );
      setState(() => isLoading = false);
      return resp.statusCode == 200 || resp.statusCode == 201;
    } catch (e) {
      setState(() => isLoading = false);
      return false;
    }
  }

  Future<bool> updateProfileInfo() async {
    try {
      print("🔹 Starting updateProfileInfo...");
      setState(() => isLoading = true);

      // Get token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? constants.token;
      print("Token: $token");

      final dio = Dio();

      // Process languages
      final List<String> languagesList = languages[0]
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      print("Languages list: $languagesList");

      // Build form data
      final Map<String, dynamic> formMap = {
        "_method": "PUT",
        "first_name": nameController.text,
        "last_name": lastnameController.text,
        "email": emailController.text,
        "phone_number": phoneNumberController.text,
        "location[latitude]": _latitude,
        "location[longitude]": _longitude,
        "location[address]": _locationController.text,
      };

      // Add languages dynamically
      for (int i = 0; i < languagesList.length; i++) {
        formMap["languages[$i]"] = languagesList[i].toLowerCase();
      }

      print("FormMap to send: $formMap");

      final form = FormData.fromMap(formMap);

      // Send request
      final response = await dio.post(
        "https://apis.nuancestraiteur.com/api/provider/profile/update",
        data: form,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
          },
          validateStatus: (status) {
            // Accept all status codes so we can handle them manually
            return true;
          },
        ),
        onSendProgress: (sent, total) {
          print("📤 Upload progress: $sent/$total");
        },
      );

      print("Response received!");
      print("Status code: ${response.statusCode}");
      print("Response body: ${response.data}");

      setState(() => isLoading = false);

      final success = response.statusCode == 200 || response.statusCode == 201;
      print("Update successful: $success");

      return success;
    } on DioError catch (dioError) {
      print("❌ DioError occurred: ${dioError.message}");
      if (dioError.response != null) {
        print("Server status code: ${dioError.response?.statusCode}");
        print("Server response body: ${dioError.response?.data}");
      } else {
        print("No response received from server.");
      }
      setState(() => isLoading = false);
      return false;
    } catch (e, stackTrace) {
      print("❌ Unexpected Exception: $e");
      print(stackTrace);
      setState(() => isLoading = false);
      return false;
    }
  }

  Future<bool> updateDocuments() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? constants.token;
    final dio = Dio();

    Future<bool> uploadSingleDocument({
      required String docName,
      File? file,
      String? expDate,
      required String apiKey,
    }) async {
      if (file == null && expDate == null) return true;

      final map = <String, dynamic>{};
      if (file != null) {
        map["documents[$apiKey]"] = await MultipartFile.fromFile(
          file.path,
          filename: file.path.split("/").last,
        );
      }
      if (expDate != null) map["documents[$apiKey][exp_date]"] = expDate;
      map["_method"] = "PUT";

      try {
        final resp = await dio.post(
          "https://apis.nuancestraiteur.com/api/provider/profile/documents",
          data: FormData.fromMap(map),
          options: Options(headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
            "Content-Type": "multipart/form-data",
          }),
        );
        return resp.statusCode == 200 || resp.statusCode == 201;
      } catch (e) {
        return false;
      }
    }

    bool idResult = await uploadSingleDocument(
        docName: "ID", file: idFile, expDate: idExp, apiKey: "id");
    bool cvResult = await uploadSingleDocument(
        docName: "CV", file: cvFile, expDate: cvExp, apiKey: "cv");
    bool certResult = await uploadSingleDocument(
        docName: "Certificate",
        file: certificateFile,
        expDate: certificateExp,
        apiKey: "certificate");

    setState(() => isLoading = false);
    return idResult && cvResult && certResult;
  }

  Future<void> saveAllChanges() async {
    try {
      setState(() => isLoading = true);
      // 1. Picture
      if (profilePictureFile != null) {
        final ok = await uploadProfilePictureIfNeeded();
        if (!ok) {
          await fetchProfileData();
          toastWidget(
              message: "Failed to upload profile picture", isError: true);
          setState(() => isLoading = false);
          return;
        }
      }
      // 2. Info (Name, Loc, Langs)
      if (validateProfileInfo()) {
        final profileOk = await updateProfileInfo();
        if (!profileOk) {
          await fetchProfileData();
          toastWidget(
            message: "Failed to update profile",
            isError: true,
          );
          return;
        }
      } else {
        return;
      }
      // 3. Documents
      final docsOk = await updateDocuments();
      if (!docsOk) {
        await fetchProfileData();
        setState(() => isLoading = false);
        //  toastWidget(message: "Failed to update documents", isError: true);
        return;
      }
      await fetchProfileData();
      toastWidget(message: "Profile updated successfully", isError: false);
    } catch (e) {
      toastWidget(message: "Unexpected error", isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  bool validateProfileInfo() {
    if (nameController.text.trim().isEmpty) {
      toastWidget(message: "First name is required", isError: true);
      return false;
    }

    if (lastnameController.text.trim().isEmpty) {
      toastWidget(message: "Last name is required", isError: true);
      return false;
    }

    if (emailController.text.trim().isEmpty) {
      toastWidget(message: "Email is required", isError: true);
      return false;
    }

    if (!emailController.text.contains("@")) {
      toastWidget(message: "Invalid email address", isError: true);
      return false;
    }

    if (phoneNumberController.text.trim().isEmpty) {
      toastWidget(message: "Phone number is required", isError: true);
      return false;
    }

    if (_latitude == null || _longitude == null) {
      toastWidget(message: "Location is required", isError: true);
      return false;
    }

    if (_locationController.text.trim().isEmpty) {
      toastWidget(message: "Address is required", isError: true);
      return false;
    }

    if (languages.isEmpty || languages[0].trim().isEmpty) {
      toastWidget(message: "At least one language is required", isError: true);
      return false;
    }

    return true;
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Settings", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 25),

                  // 1. PERSONAL INFORMATION
                  _buildSectionHeader("Personal Information"),
                  const SizedBox(height: 10),
                  _buildSettingCard(children: [
                    _EditableTile(
                      label: "Full Name",
                      icon: Icons.person_outline,
                      controller: nameController,
                      isEditing: _isEditingFullName,
                      onToggle: () => setState(
                          () => _isEditingFullName = !_isEditingFullName),
                    ),
                    _EditableTile(
                      label: "Email",
                      icon: Icons.email_outlined,
                      controller: emailController,
                      isEditing: _isEditingEmail,
                      onToggle: () =>
                          setState(() => _isEditingEmail = !_isEditingEmail),
                    ),
                    _EditableTile(
                      label: "Phone Number",
                      icon: Icons.phone_outlined,
                      controller: phoneNumberController,
                      isEditing: _isEditingPhone,
                      onToggle: () =>
                          setState(() => _isEditingPhone = !_isEditingPhone),
                    ),
                    _EditableTile(
                      label: "Password",
                      icon: Icons.lock_outline,
                      controller: TextEditingController(text: "••••••••••••"),
                      isEditing: false,
                      hideEditIcon: true,
                    ),
                  ]),

                  const SizedBox(height: 25),

                  // 2. LOCALIZATION (Linked Map)
                  _buildSectionHeader("Localization"),
                  const SizedBox(height: 10),
                  _buildLocalizationCard(),

                  const SizedBox(height: 25),

                  // 3. LANGUAGES
                  _buildSectionHeader("Languages"),
                  const SizedBox(height: 10),
                  /*  _buildSettingCard(
                    children: [*/
                  LanguagesWidget(
                    onLanguageSelected: (value) {
                      languages[0] = value;
                    },
                    value: languages[0],
                  ),
                  /*   ],
                  ),*/

                  const SizedBox(height: 25),

                  // 4. DOCUMENTS
                  _buildSectionHeader("Documents"),
                  const SizedBox(height: 10),
                  _buildDocumentGroupWithNetwork(),

                  const SizedBox(height: 25),

                  // 5. VERIFICATION
                  _buildSectionHeader("Verification"),
                  const SizedBox(height: 10),
                  _buildSettingCard(children: [
                    _verifyTile("Email", _user?.emailVerified ?? false),
                    _divider(),
                    _verifyTile(
                        "Phone Number", _user?.phoneNumberVerified ?? false),
                  ]),

                  const SizedBox(height: 40),

                  // SAVE BUTTON
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.55,
                    child: TextButtonWidget(
                      hasShadow: false,
                      buttonWidth: MediaQuery.of(context).size.width * 0.55,
                      function: () async {
                        await saveAllChanges();
                        FocusScope.of(context).unfocus();
                      },
                      text: 'Save',
                      isFilled: true,
                      buttonColor: ColorConstants().primaryColor,
                      fontSize: 16,
                      padding: constants.responsivePadding10,
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  // --- WIDGETS ---

  Widget _buildProfileHeader() {
    ImageProvider avatar;
    if (profilePictureFile != null) {
      avatar = FileImage(profilePictureFile!);
    } else if (_user?.profilePicture != null &&
        _user!.profilePicture!.isNotEmpty) {
      avatar = NetworkImage(_user!.profilePicture!);
    } else {
      avatar = const AssetImage("assets/images/profile.jpg");
    }

    return Column(
      children: [
        Center(
          child: GestureDetector(
            onTap: () async {
              final picked = await pickDocument();
              if (picked != null) {
                setState(() => profilePictureFile = picked);
                await uploadProfilePictureIfNeeded();
              }
            },
            child: Stack(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: ColorConstants().primaryColor, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: DecorationImage(image: avatar, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ColorConstants().primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          "${nameController.text} ${lastnameController.text}".trim(),
          style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        Text(
          emailController.text,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildLocalizationCard() {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address Input
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Address",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                LocationSearchTextFieldWidget(
                  controller: _locationController,
                  isEnabled: true,
                  filledColor: Colors.grey.shade50,
                  Adress: (value) async {
                    setState(() => _address = value);
                    _updateMapFromStrings();
                  },
                  GetLat: (value) async {
                    _latitude = value;
                    _updateMapFromStrings();
                  },
                  GetLong: (value) async {
                    _longitude = value;
                    _updateMapFromStrings();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),
          Container(
            height: 180,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GoogleMap(
                mapType: MapType.normal,
                initialCameraPosition: _defaultCamera,
                markers: _markers,
                // liteModeEnabled: true, // ❌ remove this
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                compassEnabled: false,
                buildingsEnabled: false,
                trafficEnabled: false,

                scrollGesturesEnabled: true,
                zoomGesturesEnabled: true,
                tiltGesturesEnabled: true,
                rotateGesturesEnabled: false,

                onMapCreated: (controller) {
                  if (!_mapController.isCompleted) {
                    _mapController.complete(controller);
                  }
                },

                onTap: (LatLng latLng) async {
                  setState(() {
                    _latitude = latLng.latitude.toString();
                    _longitude = latLng.longitude.toString();
                  });

                  _updateMapPosition(latLng.latitude, latLng.longitude);

                  // Reverse geocode
                  try {
                    List<Placemark> placemarks = await placemarkFromCoordinates(
                        latLng.latitude, latLng.longitude);
                    if (placemarks.isNotEmpty) {
                      final place = placemarks.first;
                      setState(() {
                        _address =
                            "${place.street}, ${place.locality}, ${place.country}";
                        _locationController.text = _address ?? "";
                      });
                    }
                  } catch (e) {
                    print("Reverse geocoding failed: $e");
                  }
                },
              ),
            ),
          ),

          // Google Map Preview
          /*   Container(
            height: 180,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GoogleMap(
                mapType: MapType.normal,
                initialCameraPosition: _defaultCamera,
                markers: _markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: true,
                onMapCreated: (GoogleMapController controller) {
                  if (!_mapController.isCompleted) {
                    _mapController.complete(controller);
                  }
                },
                onTap: (LatLng latLng) async {
                  setState(() {
                    _latitude = latLng.latitude.toString();
                    _longitude = latLng.longitude.toString();
                  });

                  _updateMapPosition(latLng.latitude, latLng.longitude);

                  // Reverse geocode
                  try {
                    List<Placemark> placemarks = await placemarkFromCoordinates(
                        latLng.latitude, latLng.longitude);
                    if (placemarks.isNotEmpty) {
                      final place = placemarks.first;
                      setState(() {
                        _address =
                            "${place.street}, ${place.locality}, ${place.country}";
                        _locationController.text = _address ?? "";
                      });
                    }
                  } catch (e) {
                    print("Reverse geocoding failed: $e");
                  }
                },
              ),
            ),
          ),*/
        ],
      ),
    );
  }

  /// Helper function to update map from nullable string coordinates
  Future<void> _updateMapFromStrings() async {
    if (_latitude != null &&
        _longitude != null &&
        double.tryParse(_latitude!) != null &&
        double.tryParse(_longitude!) != null) {
      final lat = double.parse(_latitude!);
      final lng = double.parse(_longitude!);
      _updateMapPosition(lat, lng);
    }
  }

  /// Update marker and animate camera
  Future<void> _updateMapPosition2(double lat, double lng) async {
    final GoogleMapController controller = await _mapController.future;
    setState(() {
      _markers = {
        Marker(markerId: const MarkerId("selected"), position: LatLng(lat, lng))
      };
    });
    controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(lat, lng), zoom: 15)));
  }

  Widget _buildDocumentGroupWithNetwork() {
    return Column(
      children: [
        _documentTile(
          "ID Card",
          idFile,
          idExp,
          networkUrl: _user?.documents?.id?.url,
          onTap: () {
            openDocumentPicker(
              title: "Upload ID Card",
              onDocumentSelected: (file) => setState(() => idFile = file),
              onExpirationSelected: (date) => setState(() => idExp = date),
            );
          },
        ),
        const SizedBox(height: 14),
        _documentTile(
          "CV",
          cvFile,
          cvExp,
          networkUrl: _user?.documents?.cv?.url,
          onTap: () {
            openDocumentPicker(
              title: "Upload CV",
              onDocumentSelected: (file) => setState(() => cvFile = file),
              onExpirationSelected: (date) => setState(() => cvExp = date),
            );
          },
        ),
        const SizedBox(height: 14),
        _documentTile(
          "Certificate",
          certificateFile,
          certificateExp,
          networkUrl: _user?.documents?.certificate?.url,
          onTap: () {
            openDocumentPicker(
              title: "Upload Certificate",
              onDocumentSelected: (file) =>
                  setState(() => certificateFile = file),
              onExpirationSelected: (date) =>
                  setState(() => certificateExp = date),
            );
          },
        ),
      ],
    );
  }

  Widget _documentTile(String title, File? localFile, String? localExpDate,
      {required VoidCallback onTap, String? networkUrl}) {
    ImageProvider imageProvider;
    if (localFile != null) {
      imageProvider = FileImage(localFile);
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      imageProvider = NetworkImage(networkUrl);
    } else {
      imageProvider = const AssetImage("assets/images/file-placeholder.png");
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  image:
                      DecorationImage(image: imageProvider, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    localExpDate == null
                        ? "No expiration date"
                        : "Expires: $localExpDate",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _verifyTile(String label, bool verified) {
    return ListTile(
      title: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: verified ? Colors.green : Colors.orange,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          verified ? "Verified" : "Verify now",
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: Divider(
          height: 1, thickness: 0.8, color: Colors.grey.withOpacity(0.25)),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(children: children),
    );
  }
}

// --- HELPER CLASSES ---

class _CustomDivider extends StatelessWidget {
  const _CustomDivider();
  @override
  Widget build(BuildContext context) {
    return Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey[100],
        indent: 60,
        endIndent: 20);
  }
}

class _EditableTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isEditing;
  final VoidCallback? onToggle; // optional toggle for pen icon
  final bool hideEditIcon;

  const _EditableTile({
    required this.label,
    required this.icon,
    required this.controller,
    this.isEditing = true,
    this.onToggle,
    this.hideEditIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon Box
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ColorConstants().primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: ColorConstants().primaryColor),
          ),
          const SizedBox(width: 16),

          // Label + TextField
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[500]),
                ),
                SizedBox(
                  height: 35,
                  child: TextField(
                    controller: controller,
                    enabled: isEditing,
                    autofocus: true,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 0, vertical: 8),
                      border: isEditing
                          ? UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: ColorConstants().primaryColor))
                          : InputBorder.none,
                      enabledBorder: isEditing
                          ? UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: ColorConstants().primaryColor))
                          : InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                    onChanged: (val) {
                      // controller is automatically updated
                      // optional: debug print
                      print("$label updated: $val");
                    },
                  ),
                ),
              ],
            ),
          ),

          // Optional edit/check icon
          if (!hideEditIcon)
            IconButton(
              onPressed: onToggle,
              icon: Icon(
                isEditing
                    ? Icons.check_circle
                    : Icons.mode_edit_outline_outlined,
                color: isEditing
                    ? ColorConstants().primaryColor
                    : Colors.grey[400],
                size: 22,
              ),
              splashRadius: 20,
            ),
        ],
      ),
    );
  }
}
