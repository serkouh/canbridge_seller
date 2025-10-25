import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class MessageWidget extends StatelessWidget {
  final String message;
  final bool condition; // true if mine
  final String client;
  final String seller;
  final bool showAvatar;

  const MessageWidget({
    super.key,
    required this.message,
    required this.condition,
    required this.client,
    required this.seller,
    required this.showAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final avatarWidget = ClipOval(
      child: SizedBox.fromSize(
        size: const Size.fromRadius(15),
        child: Image.network(
          condition
              ? (seller.isNotEmpty
                  ? seller
                  : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png")
              : (client.isNotEmpty
                  ? client
                  : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png"),
          fit: BoxFit.cover,
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (condition) const Spacer(),

          if (!condition)
            showAvatar
                ? avatarWidget
                : const SizedBox(width: 30), // left padding if no avatar
          if (!condition) const SizedBox(width: 10),

          Container(
            padding: EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 20,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: condition
                  ? ColorConstants().primaryColor
                  : ColorConstants().secondaryColor.withOpacity(0.05),
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.55,
            ),
            child: Text(
              message,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 16,
                color: condition
                    ? ColorConstants().screenColor
                    : ColorConstants().secondaryColor,
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),

          if (condition) const SizedBox(width: 10),
          if (condition)
            showAvatar
                ? avatarWidget
                : const SizedBox(width: 30), // right padding if no avatar
        ],
      ),
    );
  }
}
