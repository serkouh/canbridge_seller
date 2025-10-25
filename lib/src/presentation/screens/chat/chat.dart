import 'package:canbridge_seller/src/data/models/order_details.dart';
import 'package:canbridge_seller/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller/src/presentation/widgets/toast.dart';

import '/src/presentation/screens/chat/widgets/message.dart';
import '/src/presentation/widgets/cover.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/heading.dart';

class ChatScreen extends StatefulWidget {
  static const routeName = "/Chat-Screen";
  final Customer? provider;

  const ChatScreen({super.key, this.provider});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  List<ChatMessage> messages = [
    /* ChatMessage(
      id: 1,
      content: "Hello, and welcome!",
      createdAt: "2025-08-02 13:22",
      senderId: 2,
      receiverId: 1,
      mine: false,
    ),
    ChatMessage(
      id: 2,
      content: "First, how can I assist you today?",
      createdAt: "2025-08-02 13:22",
      senderId: 2,
      receiverId: 1,
      mine: false,
    ),
    ChatMessage(
      id: 3,
      content: "Thank you for your kindness!",
      createdAt: "2025-08-02 13:27",
      senderId: 1,
      receiverId: 2,
      mine: true,
    ),
    ChatMessage(
      id: 4,
      content:
          "Thank you for your kindness! I see that you have already accepted my booking request.",
      createdAt: "2025-08-02 13:30",
      senderId: 1,
      receiverId: 2,
      mine: true,
    ),
    ChatMessage(
      id: 5,
      content: "I will proceed to payment now!",
      createdAt: "2025-08-02 13:31",
      senderId: 1,
      receiverId: 2,
      mine: true,
    ),*/
  ];

  bool isLoading = true;
  String clienturl = "";
  String clientid = "";
  String sellerurl = "";
  String baseUrl = "https://api.canbridgeapp.com/api";
  final ScrollController _scrollController = ScrollController();

  // Show loading dialog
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

  // Hide loading dialog
  void _hideLoadingDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  // API call function
  Future<Map<String, dynamic>?> get({
    required String url,
    required bool haveToken,
  }) async {
    var completeUrl = Uri.parse("$baseUrl$url");
    print("$baseUrl$url");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      requestHeader['Authorization'] = 'Bearer ${constants.token}';
      print('Bearer ${constants.token}');
    }
    try {
      var response = await http.get(completeUrl, headers: requestHeader);
      final Map<String, dynamic> mapResponse = json.decode(response.body);
      print("body");
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      } else {
        //  toastWidget(message: mapResponse['message'], isError: true);
        return null;
      }
    } catch (error) {
      log("$error", name: "error");
      // toastWidget(message: "Failed to load data", isError: true);
      return null;
    }
  }

  // Fetch chat messages from API
  Future<void> fetchChatMessages(bool loading) async {
    if (loading == true) {
      _showLoadingDialog();
    } // Show loading dialog before API request
    print(widget.provider);
    try {
      Map<String, dynamic>? response = await get(
        url: "/provider/conversation/user/${widget.provider?.id}",
        haveToken: true,
      );
      response?['data'].forEach((key, value) {
        print("$key: $value");
      });

      if (response != null) {
        final List<dynamic> messageData = response['data']['messages'];
        clienturl = response['data']['customer']['profile_picture'] ?? '';
        clientid = response['data']['customer']['id'].toString();
        sellerurl = response['data']['provider']['profile_picture'] ?? '';
        final prefs = await SharedPreferences.getInstance();
        String iduser = prefs.getString("user_id").toString();
        setState(() {
          messages = messageData
              .map((messageJson) => ChatMessage.fromJson(messageJson, iduser))
              .toList();
          isLoading = false;
        });
      } else {
        toastWidget(message: "Failed to load data", isError: true);
      }
    } catch (error) {
      print(error);
      toastWidget(message: "Failed to load data", isError: true);
    }
    if (loading == true) {
      _hideLoadingDialog();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    // Scroll to the bottom when new messages arrive
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  Timer? _timer; // Declare a timer

  @override
  void initState() {
    super.initState();
    fetchChatMessages(true);
    startFetchingMessages(); // Start the periodic fetch
  }

  void startFetchingMessages() {
    // Create a periodic timer to call fetchChatMessages every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      fetchChatMessages(false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 86,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),
            Padding(
                padding: EdgeInsets.only(left: 20),
                child: CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(
                    widget.provider?.profilePicture ??
                        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                  ),
                )),
            const SizedBox(height: 6),
            Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.provider?.fullName ?? "",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.black),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.shield_outlined,
                      color: ColorConstants().primaryColor,
                    )
                  ],
                )),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: SizedBox(
              width: 80,
              height: 38,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF2F2F2),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                ),
                child: const Text('Details'),
              ),
            ),
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 3,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Arrow

                  // Centered Avatar + Name + Badge

                  // Details Button
                ],
              ),
            ),

            // Messages
            Expanded(
              child: messages.isEmpty && !isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/empty_chat.png", // Use your own empty state image
                            width: 120,
                            height: 120,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "No messages yet",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Start a conversation with your client",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black45,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: messages.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 2) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              children: [
                                Text(
                                  "Your booking request approved on",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  "2025-08-02",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 0),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    "Show order details",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        if (messages.isEmpty || index >= messages.length) {
                          return const SizedBox.shrink(); // ou un widget vide
                        }

                        final messageIndex = index > 2 ? index - 1 : index;

                        if (messageIndex >= messages.length) {
                          return const SizedBox
                              .shrink(); // sécurité supplémentaire
                        }

                        final message = messages[messageIndex];

                        final isLastFromUser =
                            messageIndex == messages.length - 1 ||
                                (messageIndex + 1 < messages.length &&
                                    messages[messageIndex + 1].mine !=
                                        message.mine);

                        return MessageWidget(
                          condition: message.mine,
                          message: message.content,
                          client: clienturl,
                          seller: sellerurl,
                          showAvatar: isLastFromUser,
                        );
                      },
                    ),
            ),

            // Input + Typical Time
            const Divider(),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              child: Column(
                children: [
                  Text("🕓 Typical response time: 2 hours",
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Image Icon (left side)
                      IconButton(
                        onPressed: () {
                          // Handle image picker
                        },
                        icon: const Icon(Icons.image_outlined),
                      ),

                      // Text Input
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: messageController,
                                  decoration: const InputDecoration(
                                    hintText: "Write  a message",
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              // Send icon (inside light circle)
                              GestureDetector(
                                onTap: () async {
                                  if (messageController.text.isNotEmpty) {
                                    _showLoadingDialog();
                                    await sendMessage(messageController.text);
                                    fetchChatMessages(true);
                                    _hideLoadingDialog();
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(
                                        0xFFE0E0E0), // Light grey background
                                  ),
                                  child:
                                      const Icon(Icons.arrow_upward, size: 18),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> sendMessage(String content) async {
    final url = Uri.parse(
        '$baseUrl/provider/conversation/send-message/${widget.provider?.id}');
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString('token').toString();

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json', 'Accept': 'application/json',
          'Authorization': 'Bearer $token', // Send the token in the header
        },
        body: jsonEncode({
          "content": content,
        }),
      );

      if (response.statusCode == 200) {
        print('Message sent successfully: ${response.body}');
      } else {
        print("Message send unsuccessful: ${response.body}");
        final errorMessage =
            json.decode(response.body)['error'] ?? 'Unknown error 1';
        throw Exception('Error sending message: $errorMessage');
      }
    } catch (error) {
      print(error);
    }
    messageController.clear();
  }
}

class ChatMessage {
  final int id;
  final String content;
  final String createdAt;
  final int senderId;
  final int receiverId;
  final bool mine;

  ChatMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.senderId,
    required this.receiverId,
    required this.mine,
  });

  factory ChatMessage.fromJson(
      Map<String, dynamic> json, String currentUserId) {
    // Safely parse IDs
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    final senderId = parseInt(json['sender']['id']);
    final receiverId = parseInt(json['receiver']['id']);

    return ChatMessage(
      mine: currentUserId == senderId.toString(),
      id: parseInt(json['id']),
      content: json['content'] ?? '',
      createdAt: json['created_at'] ?? '',
      senderId: senderId,
      receiverId: receiverId,
    );
  }
}
