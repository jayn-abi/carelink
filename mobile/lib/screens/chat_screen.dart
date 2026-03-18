import '../screens/chat_detailscreen.dart';
import '../services/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/user_service.dart';
import '../widgets/custom_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchChatController = TextEditingController();
  final ChatService _chatService = ChatService();
  String? _currentUserEmail;
  String searchText = '';
  bool _userDocReady = false; 

  @override
  void initState() {
    super.initState();
    _initCurrentUser();
  }

  Future<void> _initCurrentUser() async {
    final userService = UserService();
    final userData = await userService.getUserData();

    setState(() {
      _currentUserEmail = userData['email'];
    });

    print('🔥 Current user email: $_currentUserEmail');

    
    await userService.syncCurrentUserToFirestore();

    setState(() {
      _userDocReady = true; 
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_userDocReady) {
      
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    return Column(
      children: [
        SizedBox(height: 20.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 23.w),
          child: TextField(
            controller: _searchChatController,
            textInputAction: TextInputAction.search,
            onChanged: (value) {
              setState(() {
                searchText = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search chat...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: (_searchChatController.text.isNotEmpty)
                  ? IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.cancel),
                      onPressed: () {
                        setState(() {
                          _searchChatController.clear();
                          searchText = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection("Users").snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: CustomText(
                    text: 'Error loading users',
                    fontSize: 16.sp,
                  ),
                );
              }

              final users = snapshot.data?.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return {
                  'firstName': data['firstName'] ?? '',
                  'email': data['email'] ?? '',
                  'uid': data['uid'] ?? '',
                };
              }).toList();

              if (users == null || users.isEmpty) {
                return Center(
                  child: CustomText(
                    text: 'No users found',
                    fontSize: 16.sp,
                  ),
                );
              }

              
              final filteredUsers = users.where((user) {
                if (_currentUserEmail != null &&
                    user['email'] == _currentUserEmail) return false;

                final firstName = user['firstName']!.toLowerCase();
                final email = user['email']!.toLowerCase();
                final query = searchText.toLowerCase();

                return firstName.contains(query) || email.contains(query);
              }).toList();

              if (filteredUsers.isEmpty) {
                return Center(
                  child: CustomText(
                    text: 'No users found matching "$searchText"',
                    fontSize: 16.sp,
                  ),
                );
              }

              return ListView.builder(
                itemCount: filteredUsers.length,
                itemBuilder: (context, index) {
                  final user = filteredUsers[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatDetailScreen(
                            currentUserEmail: _currentUserEmail!,
                            tappedUser: user,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: CustomText(
                            text: user['firstName']!.isNotEmpty
                                ? user['firstName']![0].toUpperCase()
                                : 'U',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        title: CustomText(
                          text: user['firstName'] ?? 'Unknown',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        subtitle: CustomText(
                          text: user['email'] ?? 'No email',
                          fontSize: 12,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
