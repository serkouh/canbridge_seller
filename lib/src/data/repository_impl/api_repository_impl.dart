import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../../main.dart';
import '../../core/messages.dart';
import '../../presentation/widgets/toast.dart';
import '../repository/api_repository.dart';

class ApiRepositoryImpl extends ApiRepository {
  String baseUrl = "https://api.canbridgeapp.com/api";
  final Messages _messages = Messages();

  @override
  Future<Map<String, dynamic>?> get(
      {required String url, required bool haveToken}) async {
    var completeUrl = Uri.parse("$baseUrl$url");
    log("$completeUrl", name: "url");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      log(constants.token, name: "token");
      requestHeader['Authorization'] = 'Bearer ${constants.token}';
      //   'Bearer 19|hccCMzrlVM30LWskejpiR3lSdviat4nhmxwoXpaWdcbbae4b';
    }
    try {
      var response = await http.get(completeUrl, headers: requestHeader);
      final Map<String, dynamic> mapResponse = json.decode(response.body);
      log("response $mapResponse", name: "response");
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      } else {
        toastWidget(message: mapResponse['message'], isError: true);
        return null;
      }
    } catch (error) {
      log("$error", name: "error");
      toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> post(
      {required String url,
      required dynamic body,
      required bool haveToken}) async {
    var completeUrl = Uri.parse("$baseUrl$url");
    log("$completeUrl", name: "url");
    var jsonBody = jsonEncode(body);

    log(jsonBody, name: "request");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      log(constants.token, name: "token");
      requestHeader['Authorization'] = 'Bearer ${constants.token}';
    }
    try {
      var response =
          await http.post(completeUrl, headers: requestHeader, body: jsonBody);

      log("Error in post response ${response.headers}",
          name: "response header");

      final Map<String, dynamic> mapResponse = json.decode(response.body);
      log("$mapResponse", name: "response body");
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      } else {
        toastWidget(message: mapResponse['message'], isError: true);
        return null;
      }
    } catch (error) {
      log("$error", name: "error");
      toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> update(
      {required String url,
      required dynamic body,
      required String id,
      required bool haveToken,
      String method = "PUT"}) async {
    var completeUrl = Uri.parse("$baseUrl$url$id");
    log("$completeUrl", name: "url");
    body['_method'] = method;

    var jsonBody = jsonEncode(body);

    log(jsonBody, name: "request");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      log(constants.token, name: "token");
      requestHeader['Authorization'] = 'Bearer ${constants.token}';
    }
    try {
      var response =
          await http.post(completeUrl, headers: requestHeader, body: jsonBody);

      log("Error in post response ${response.headers}",
          name: "response header");

      final Map<String, dynamic> mapResponse = json.decode(response.body);
      log("$mapResponse", name: "response body");
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      } else {
        print(mapResponse['message']);
        toastWidget(message: mapResponse['message'], isError: true);
        return null;
      }
    } catch (error) {
      log("$error", name: "error");
      toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> saveProfileImage(
      {required String fileName}) async {
    var url = Uri.parse("$baseUrl/customer/profile/update-profile-picture");
    log("$url", name: "url");
    try {
      final request = http.MultipartRequest('POST', url)
        ..headers['Accept'] = 'application/json'
        ..headers['Authorization'] = 'Bearer ${constants.token}';
      request.fields['_method'] = "PUT";
      final multipartFile =
          await imageFileToMultipartFile('profile_picture', fileName);

      request.files.add(multipartFile);

      log("${request.fields}", name: "request fields");
      log("${request.files}", name: "request files");
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final Map<String, dynamic>? mapResponse = json.decode(response.body);
      log("$mapResponse", name: "response");
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      }

      return null;
    } catch (error) {
      log("$error", name: "error");
      toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }

  Future<http.MultipartFile> imageFileToMultipartFile(
      String elementName, String image) async {
    final mimeType = MediaType('image', '*');

    final multipartFile = http.MultipartFile.fromPath(
      elementName,
      image,
      contentType: mimeType,
    );

    return multipartFile;
  }

  @override
  Future registerUser(
      {required String firstname,
      required String lastname,
      required String email,
      required String password,
      required String passwordConfirmation,
      required String phoneNumber,
      required String cvFilePath,
      required String cvFileExpiryDate,
      required String certificateFilePath,
      required String certificateFileExpiryDate,
      required String idFilePath,
      required String idFileExpiryDate,
      required String latitude,
      required String longitude,
      required String address,
      required List<String> languages}) async {
    var url = Uri.parse("$baseUrl/provider/register");
    final request = http.MultipartRequest('POST', url)
      ..headers['Accept'] = 'application/json';

    request.fields['first_name'] = firstname;
    request.fields['last_name'] = lastname;
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['password_confirmation'] = passwordConfirmation;
    request.fields['phone_number'] = phoneNumber;
    final cv = await imageFileToMultipartFile('documents[cv]', cvFilePath);
    request.files.add(cv);
    request.fields['documents[cv][exp_date]'] = cvFileExpiryDate;
    final certificate = await imageFileToMultipartFile(
        'documents[certificate]', certificateFilePath);
    request.files.add(certificate);

    request.fields['documents[certificate][exp_date]'] =
        certificateFileExpiryDate;
    final id = await imageFileToMultipartFile('documents[id]', idFilePath);
    request.files.add(id);

    request.fields['documents[id][exp_date]'] = idFileExpiryDate;
    request.fields['location[latitude]'] = latitude;
    request.fields['location[longitude]'] = longitude;
    request.fields['location[address]'] = address;
    for (int index = 0; index < languages.length; index++) {
      request.fields['language[$index]'] = languages[index];
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final Map mapResponse = json.decode(response.body);
  }
}
