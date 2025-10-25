import 'dart:io';

abstract class UserServices {
  Future<bool> login({required String email, required String password});

  Future register(
      {required String firstname,
      required String lastname,
      required String email,
      required String password,
      required String passwordConfirmation,
      required String phoneNumber,
      required File cvFilePath,
      required String cvFileExpiryDate,
      required File certificateFilePath,
      required String certificateFileExpiryDate,
      required File idFilePath,
      required String idFileExpiryDate,
      required String latitude,
      required String longitude,
      required String address,
      required List<String> languages});

  Future logout();

  Future<Map<String, dynamic>?> profile();

  Future updateProfileImage({required String imagePath});

  Future updateProfile({required dynamic body});

  Future googleSignIp();
}
