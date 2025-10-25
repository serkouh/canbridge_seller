import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:canbridge_seller/src/data/models/order_details.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/details.dart';
import 'package:http/http.dart' as http;

import 'package:canbridge_seller/src/presentation/screens/chat/chat.dart';
import 'package:canbridge_seller/src/presentation/widgets/drawer/drawer.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/src/presentation/screens/chat_contacts/widgets/chat_contact.dart';
import '/src/presentation/widgets/cover.dart';
import 'package:flutter/material.dart';
import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/heading.dart';

class ChatContactsScreen extends StatefulWidget {
  const ChatContactsScreen({super.key});

  static const routeName = "/Chat-Contact-Screen";

  @override
  _ChatContactsScreenState createState() => _ChatContactsScreenState();
}

class _ChatContactsScreenState extends State<ChatContactsScreen> {
  String tab = "Profile-Screen";

  updateTab(String tab) {
    this.tab = tab;
  }

  String baseUrl = "https://api.canbridgeapp.com/api";
  List<ChatContact> chatContacts = [
    /*  ChatContact(
      chatId: 1,
      customerName: "Erin",
      customerid: "2",
      customerProfileImage: "https://randomuser.me/api/portraits/women/65.jpg",
      providerName: "Provider A",
      providerProfileImage: "https://randomuser.me/api/portraits/men/32.jpg",
      message: "Thank you for the 5-star review!",
      time: "14/04/24",
      isRead: true,
      senderId: 1,
      receiverId: 2,
      conversationStatus: "Customer Sent",
    ),
    ChatContact(
      chatId: 2,
      customerName: "Support",
      customerid: "3",
      customerProfileImage:
          "https://cdn-icons-png.flaticon.com/512/5977/5977560.png",
      providerName: "Support Team",
      providerProfileImage:
          "https://cdn-icons-png.flaticon.com/512/5977/5977560.png",
      message: "Reminder : Leave a review",
      time: "13/04/24",
      isRead: true,
      senderId: 3,
      receiverId: 1,
      conversationStatus: "Provider Sent",
    ),
    ChatContact(
      chatId: 3,
      customerName: "Luca Michelle",
      customerid: "4",
      customerProfileImage: "https://randomuser.me/api/portraits/men/45.jpg",
      providerName: "Provider Luca",
      providerProfileImage: "https://randomuser.me/api/portraits/men/45.jpg",
      message: "Hello, I’m sending you this message to let ...",
      time: "01/10/25",
      isRead: false,
      senderId: 4,
      receiverId: 1,
      conversationStatus: "Provider Sent",
    ),*/
  ];

  // API call function
  Future<Map<String, dynamic>?> get({
    required String url,
    required bool haveToken,
  }) async {
    var completeUrl = Uri.parse("$baseUrl$url");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString('token').toString();

      requestHeader['Authorization'] = 'Bearer $token';
    }
    try {
      var response = await http.get(completeUrl, headers: requestHeader);
      final Map<String, dynamic> mapResponse = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      } else {
        toastWidget(message: mapResponse['message'], isError: true);
        return null;
      }
    } catch (error) {
      log("$error", name: "error");
      toastWidget(message: "Failed to load data", isError: true);
      return null;
    }
  }

  bool _isLoading = true;
  Future<void> GetChats() async {
    try {
      Map<String, dynamic>? response = await get(
        url: "/provider/conversation",
        haveToken: true,
      );
      response?.forEach((key, value) {
        print("$key: $value");
      });
      if (response != null) {
        setState(() {
          _isLoading = false;

          // Parse the response into ChatContact objects and store them in chatContacts
          chatContacts = (response['data'] as List)
              .map((data) => ChatContact.fromJson(data))
              .toList();
        });
      }
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      print(error);
      toastWidget(message: "Failed to load data", isError: true);
    }
  }

  Timer? _timer; // Declare a timer

  final List<String> labels = [
    "All",
    "Airport pick-up",
    "Ride service",
    "Co-locate"
  ];

  // Track selected state
  late List<bool> isSelected;

  @override
  void initState() {
    super.initState();
    isSelected = List.generate(labels.length, (index) => index == 0);
    startTimer();
  }

  void startTimer() {
    // Create a periodic timer that calls GetChats every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      GetChats();
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Inbox',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.search, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Filter Chips
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: List.generate(
                    labels.length,
                    (index) => _buildFilterChip(
                        labels[index], isSelected[index], index),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Chat List
              Expanded(
                child: _isLoading
                    ? BeautifulLoader()
                    : chatContacts.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.inbox,
                                  size: 80,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Inbox vide',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Vous n’avez aucun message pour le moment.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: chatContacts.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final contact = chatContacts[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                          provider:
                                              convertChatContactToServiceProvider(
                                                  contact)),
                                    ),
                                  );
                                },
                                child: _buildChatItem(contact),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Customer convertChatContactToServiceProvider(ChatContact chat) {
    return Customer(
      id: int.tryParse(chat.customerid ?? ''),
      profilePicture: chat.providerProfileImage,
      fullName: chat.providerName,
    );
  }

  Widget _buildFilterChip(String label, bool selected, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          isSelected[index] = !isSelected[index]; // toggle selection
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black : const Color(0xFFF1F1F1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

// Chat item layout
  Widget _buildChatItem(ChatContact contact) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
                provider: convertChatContactToServiceProvider(contact)),
          ),
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(
              contact.customerProfileImage != ""
                  ? contact.customerProfileImage
                  : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
            ),
            radius: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      contact.customerName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      contact.time,
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  contact.message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  "category",
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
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
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              contact.message,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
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
                  fontSize: 12,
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
