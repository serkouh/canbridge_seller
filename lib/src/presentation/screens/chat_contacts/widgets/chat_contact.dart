import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class ChatContact {
  final int chatId;
  final String customerName;
  final String customerid;
  final String customerProfileImage;
  final String providerName;
  final String providerProfileImage;
  final String message;
  final String time;
  final bool isRead;
  final int senderId;
  final int receiverId;
  final String conversationStatus;

  ChatContact({
    required this.chatId,
    required this.customerName,
    required this.customerid,
    required this.customerProfileImage,
    required this.providerName,
    required this.providerProfileImage,
    required this.message,
    required this.time,
    required this.isRead,
    required this.senderId,
    required this.receiverId,
    required this.conversationStatus,
  });

  // Factory constructor to create a ChatContact from a JSON response
  factory ChatContact.fromJson(Map<String, dynamic> json) {
    return ChatContact(
      customerid: json['customer']['id'].toString(),
      chatId: json['id'],
      customerName: json['customer']['full_name'],
      customerProfileImage: json['customer']['profile_picture'] ?? '',
      providerName: json['provider']['full_name'],
      providerProfileImage: json['provider']['profile_picture'] ?? '',
      message: json['last_message']['content'] ?? '',
      time: json['last_message']['created_at'] ?? '',
      isRead: json['last_message']['sender']['id'] == json['provider']['id'],
      senderId: json['last_message']['sender']['id'],
      receiverId: json['last_message']['receiver']['id'],
      conversationStatus:
          json['last_message']['sender']['id'] == json['provider']['id']
              ? 'Provider Sent'
              : 'Customer Sent',
    );
  }
}

class ChatContactWidget extends StatelessWidget {
  final ChatContact contact;

  const ChatContactWidget({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipOval(
          child: SizedBox.fromSize(
            size: const Size.fromRadius(30), // Image radius
            child: Image.network(
                contact.customerProfileImage != ""
                    ? contact.customerProfileImage
                    : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                fit: BoxFit.cover),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contact.customerName,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: constants.responsiveFontSize17),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              contact.message,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: constants.responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.2)),
            ),
          ],
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contact.time,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: constants.responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.2)),
            ),
            const SizedBox(
              height: 5,
            ),
            Icon(
              contact.isRead ? Icons.check : Icons.check_circle,
              color: ColorConstants().primaryColor,
            ),
          ],
        ),
      ],
    );
  }
}
