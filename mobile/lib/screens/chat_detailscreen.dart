import 'dart:ui';

import '../services/chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/custom_text.dart';
import '../services/user_service.dart';

final ChatService chatService = ChatService();

class ChatDetailScreen extends StatefulWidget {
  final String currentUserEmail;
  final Map<String, dynamic> tappedUser;
  

  const ChatDetailScreen({
    
    Key? key,
    required this.currentUserEmail,
    required this.tappedUser,
  }) : super(key: key);

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
  
}

class _ChatDetailScreenState extends State<ChatDetailScreen> 
    with TickerProviderStateMixin {
      List<Map<String, dynamic>> _localMessages = [];

  final TextEditingController _msgCtrl = TextEditingController();
  final FocusNode _msgFocus = FocusNode();
  final ScrollController _scrollCtrl = ScrollController();
  late Future<String> _currentUserIdFuture;
  bool _isSending = false;
  bool _isTyping = false;
  static const _postSendDelay = Duration(milliseconds: 600);
  
 
  late AnimationController _messageAnimationController;
  late AnimationController _typingAnimationController;
  late AnimationController _sendButtonAnimationController;
  
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _typingAnimation;
  late Animation<double> _sendButtonScaleAnimation;

  @override
@override
void initState() {
  super.initState();

  _currentUserIdFuture = _getCurrentUserId(UserService());

  // After build, mark messages as read
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final currentUserId = await _getCurrentUserId(UserService());

    final tappedUserId = widget.tappedUser['id'];
    // Make sure you have tappedUserId passed into this screen
    final ids = [currentUserId, tappedUserId]..sort();
    final chatRoomID = ids.join("_");

    // Call service to update all unread messages to "read"
    await chatService.markMessagesAsRead(chatRoomID, currentUserId);
  });

  _messageAnimationController = AnimationController(
    duration: const Duration(milliseconds: 400),
    vsync: this,
  );

  _fadeAnimation = Tween<double>(
    begin: 0.0,
    end: 1.0,
  ).animate(CurvedAnimation(
    parent: _messageAnimationController,
    curve: Curves.easeOutCubic,
  ));

  _slideAnimation = Tween<Offset>(
    begin: const Offset(0, 0.3),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _messageAnimationController,
    curve: Curves.easeOutCubic,
  ));

  // Initialize typing animation
  _typingAnimationController = AnimationController(
    duration: const Duration(milliseconds: 1500),
    vsync: this,
  );

  _typingAnimation = Tween<double>(
    begin: 0.0,
    end: 1.0,
  ).animate(CurvedAnimation(
    parent: _typingAnimationController,
    curve: Curves.easeInOut,
  ));

  // Initialize send button animation
  _sendButtonAnimationController = AnimationController(
    duration: const Duration(milliseconds: 200),
    vsync: this,
  );

  _sendButtonScaleAnimation = Tween<double>(
    begin: 1.0,
    end: 0.95,
  ).animate(CurvedAnimation(
    parent: _sendButtonAnimationController,
    curve: Curves.easeInOut,
  ));

  _messageAnimationController.forward();
}


  Future<String> _getCurrentUserId(dynamic userService) async {
    try {
      final userData = await userService.getUserData();
      final uid = (userData['uid'] ?? '').toString();
      
      if (uid.isEmpty) {
        print('Warning: User UID is empty. UserData: $userData');
        final firebaseUser = userService.currentUser;
        if (firebaseUser != null) {
          print('Using Firebase Auth UID as fallback: ${firebaseUser.uid}');
          return firebaseUser.uid;
        }
        throw Exception('No user ID found in local storage or Firebase Auth');
      }
      
      return uid;
    } catch (e) {
      print('Error getting current user ID: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _msgFocus.dispose();
    _scrollCtrl.dispose();
    _messageAnimationController.dispose();
    _typingAnimationController.dispose();
    _sendButtonAnimationController.dispose();
    super.dispose();
  }

Future<void> _send(String currentUserId, String receiverId) async {
  final text = _msgCtrl.text.trim();
  if (text.isEmpty || _isSending) return;

  // Animate send button
  _sendButtonAnimationController.forward().then((_) {
    _sendButtonAnimationController.reverse();
  });

  setState(() {
    _isSending = true;
  });

  try {
    await chatService.sendMessage(receiverId, text);
    _msgCtrl.clear();
    _msgFocus.requestFocus();

    // Wait for UI update
    await Future.delayed(_postSendDelay);

    if (_scrollCtrl.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      });
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to send: $e'),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isSending = false;
      });
    }
  }
}




  @override
  Widget build(BuildContext context) {
    final tappedUserId = (widget.tappedUser['uid'] ?? '').toString();
    final tappedUserName = (widget.tappedUser['firstName'] ?? '').toString();
    
    print('💬 Chat Detail Screen:');
    print('  Tapped User ID: $tappedUserId');
    print('  Tapped User Name: $tappedUserName');

    return FutureBuilder<String>(
      future: _currentUserIdFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60.w,
                    height: 60.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                      Color(0xFF5170ff),
                      Color(0xFFff66c4),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  CustomText(
                    text: 'Loading chat...',
                    fontSize: 16.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
          );
        }

        if (snap.hasError || !snap.hasData || snap.data!.isEmpty) {
          return _buildErrorScreen(snap);
        }

        final currentUserId = snap.data!;
        print('👤 Current User ID: $currentUserId');
        
        chatService.debugListChatRooms();

          return Scaffold(
          backgroundColor: const Color(0xFFfef7ff),
          appBar: _buildModernAppBar(context, tappedUserName),
          body: Column(
            children: [
              // Messages
Expanded(
  child: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF8FAFC),
          Color(0xFFFFFFFF),
        ],
      ),
    ),
    child: StreamBuilder<QuerySnapshot>(
      stream: chatService.getMessages(currentUserId, tappedUserId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingState(context);
        }

        if (snapshot.hasError) {
          return _buildErrorState(context, snapshot.error.toString());
        }

        List<QueryDocumentSnapshot> docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return _buildEmptyState(context);
        }

        // Ensure the messages are in chronological order
        docs.sort((a, b) {
          final tsA = (a['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          final tsB = (b['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          return tsA.compareTo(tsB);
        });

        // After build, scroll to bottom
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollCtrl.hasClients) {
            _scrollCtrl.animateTo(
              _scrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
            );
          }
        });

return ListView.builder(
  controller: _scrollCtrl,
  reverse: false,
  padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
  itemCount: docs.length + (_isSending && _msgCtrl.text.trim().isNotEmpty ? 1 : 0),
  itemBuilder: (context, index) {
    if (_isSending && _msgCtrl.text.trim().isNotEmpty && index == docs.length) {
      return _buildSendingMessage(context, currentUserId);
    }

    final doc = docs[index];
    final data = doc.data() as Map<String, dynamic>;
    final msgText = (data['message'] ?? '').toString();
    final senderId = (data['senderId'] ?? '').toString();
    final timestamp = data['timestamp'] as Timestamp?;
    final isMe = senderId == currentUserId;

    List<String> ids = [currentUserId, widget.tappedUser['uid'].toString()]..sort();
    String chatRoomId = ids.join("_");

    
    if (!isMe && data['status'] != 'read') {
      doc.reference.update({'status': 'read'});
    }

    return _buildAnimatedMessage(
      context,
      msgText,
      isMe,
      timestamp,
      index,
      data,
      chatRoomId,
    );
  },
);


      },
    ),
  ),
),


              // Typing indicator
              if (_isTyping) _buildTypingIndicator(context),

              // Modern Message Input Field
              _buildModernInputField(context, currentUserId, tappedUserId),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorScreen(AsyncSnapshot<String> snap) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
            appBar: AppBar(
              elevation: 0,
              centerTitle: true,
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: const Color(0xFF1E293B),
              title: CustomText(
                text: 'Chat',
                fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1E293B),
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80.w,
                    height: 80.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFEE2E2),
                    Color(0xFFFEF2F2),
                  ],
                ),
                    ),
                    child: Icon(
                      Icons.person_off,
                      size: 40.sp,
                color: const Color(0xFFEF4444),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  CustomText(
                    text: 'Unable to load user data',
                    fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFDC2626),
                  ),
                  SizedBox(height: 8.h),
                  CustomText(
                    text: snap.hasError ? 'Error: ${snap.error}' : 'Please login again',
                    fontSize: 14.sp,
              color: const Color(0xFF64748B),
                    textAlign: TextAlign.center,
              fontWeight: FontWeight.w500,
                  ),
                  SizedBox(height: 24.h),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                  Color(0xFF5170ff),
                  Color(0xFFff66c4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
                      shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25.r),
                      ),
                    ),
                    child: CustomText(
                      text: 'Go Back',
                      fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                      color: Colors.white,
                ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

 PreferredSizeWidget _buildModernAppBar(BuildContext context, String tappedUserName) {
  return AppBar(
    elevation: 1,
    backgroundColor: const Color(0xFFf4ecf9),
    foregroundColor: const Color(0xFF1E293B),
    toolbarHeight: 75.h, // reduced height
    centerTitle: true,
    flexibleSpace: Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFf4ecf9),
            Color(0xFFfef7ff),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E293B).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    ),
    leading: IconButton(
      onPressed: () => Navigator.pop(context),
      icon: Stack(
        children: [
          Positioned.fill(
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 25.sp,
              color: const Color(0xFF5170ff).withOpacity(0.3),
            ),
          ),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF5170ff), Color(0xFFff66c4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 25,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
    title: Stack(
      alignment: Alignment.center,
      children: [
        // Centered profile + name
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Profile icon
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 50.w,
                  height: 50.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5170ff), Color(0xFFff66c4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                Container(
                  width: 44.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFf4ecf9),
                  ),
                  child: Center(
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFF5170ff), Color(0xFFff66c4)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Icon(
                        Icons.person,
                        size: 22.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            // Name
            CustomText(
              text: tappedUserName,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ],
        ),

        // Call + Video Call buttons at right
        
      ],
    ),
    
    actions: [
  IconButton(
    onPressed: () {
      // Implement call functionality
    },
    icon: ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFF5170ff), Color(0xFFff66c4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Icon(
        Icons.call,
        size: 24.sp,
        color: Colors.white, 
      ),
    ),
  ),
  IconButton(
    onPressed: () {
      // Implement video call functionality
    },
    icon: ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFF5170ff), Color(0xFFff66c4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Icon(
        Icons.videocam,
        size: 24.sp,
        color: Colors.white,
      ),
    ),
  ),
  SizedBox(width: 8.w), 
]

  );
}





  Widget _buildLoadingState(BuildContext context) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
          Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF5170ff),
                  Color(0xFFff66c4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            CustomText(
                              text: 'Loading messages...',
            fontSize: 16.sp,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
                            ),
                          ],
                        ),
                      );
                    }

  Widget _buildErrorState(BuildContext context, String error) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80.w,
                              height: 80.h,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.red.shade100,
                  Colors.red.shade50,
                ],
              ),
                              ),
                              child: Icon(
                                Icons.error_outline,
                                size: 40.sp,
              color: Colors.red.shade400,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            CustomText(
                              text: 'Failed to load messages',
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.red.shade600,
                            ),
                            SizedBox(height: 8.h),
                            CustomText(
                              text: 'Please check your connection and try again',
                              fontSize: 14.sp,
                              color: Colors.grey.shade500,
            textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

  Widget _buildEmptyState(BuildContext context) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80.w,
                              height: 80.h,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFfef7ff),
                  Color(0xFFfef7ff),
                ],
              ),
                              ),
                              child: Icon(
                                Icons.chat_bubble_outline,
                                size: 40.sp,
              color: const Color(0xFF6366F1).withOpacity(0.7),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            CustomText(
                              text: 'Start a conversation',
                              fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
                            ),
                            SizedBox(height: 8.h),
                            CustomText(
                              text: 'Send a message to begin chatting',
                              fontSize: 14.sp,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
                            ),
                          ],
                        ),
                      );
                    }

  Widget _buildSendingMessage(BuildContext context, String currentUserId) {
                          return AnimatedBuilder(
      animation: _messageAnimationController,
                            builder: (context, child) {
                              return FadeTransition(
                                opacity: _fadeAnimation,
                                child: SlideTransition(
                                  position: _slideAnimation,
            child: _buildModernMessageBubble(
                                      context,
                                      _msgCtrl.text.trim(),
              true,
                                      Timestamp.now(),
                                      0,
                                      isSending: true,
                                  ),
                                ),
                              );
                            },
                          );
                        }
                        
Widget _buildAnimatedMessage(
  BuildContext context,
  String msgText,
  bool isMe,
  Timestamp? timestamp,
  int index,
  Map<String, dynamic> data,
  String chatRoomId,
) {
  final String time = timestamp != null
      ? TimeOfDay.fromDateTime(timestamp.toDate()).format(context)
      : '';

  // Status icon
  Widget statusIcon = SizedBox.shrink();
  if (isMe) {
    switch (data['status'] ?? 'sending') {
      case 'sending':
        statusIcon = SizedBox(
          height: 14,
          width: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white70,
          ),
        );
        break;
      case 'sent':
        statusIcon = Icon(Icons.check, size: 14, color: Colors.white70);
        break;
      case 'delivered':
        statusIcon = Icon(Icons.done_all, size: 14, color: Colors.white70);
        break;
      case 'read':
        statusIcon = Icon(Icons.done_all, size: 14, color: Colors.white70);
        break;
    }
  } else {
    if (data['status'] == 'sent') {
      FirebaseFirestore.instance
          .collection("chat rooms")
          .doc(chatRoomId)
          .collection("messages")
          .doc(data['messageId'])
          .update({'status': 'delivered'});
    }
  }

  return TweenAnimationBuilder(
  tween: Tween<double>(begin: 0, end: 1),
  duration: const Duration(milliseconds: 300),
  builder: (context, double value, child) {
    return Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, (1 - value) * 20),
        child: child,
      ),
    );
  },
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) const SizedBox(width: 6), // small left padding for !isMe

          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              gradient: isMe
                  ? const LinearGradient(
                      colors: [Color(0xFF5170FF), Color(0xFFFF66C4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [
                        Color(0xFFf4ecf9), // soft lavender
                        Color(0xFFfef7ff), // light pink/white
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(13),
                topRight: const Radius.circular(13),
                bottomLeft:
                    isMe ? const Radius.circular(13) : const Radius.circular(2),
                bottomRight:
                    isMe ? const Radius.circular(2) : const Radius.circular(13),
              ),
              border: isMe
                  ? null
                  : Border.all(color: const Color(0xFFe2d9f3), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Message Text
                Text(
                  msgText,
                  style: TextStyle(
                    color: isMe
                        ? Colors.white
                        : const Color(0xFF1E293B), // dark slate for readability
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                // Time + status
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 11,
                        color: isMe ? Colors.white70 : Colors.grey,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      statusIcon,
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);

}







  Widget _buildModernMessageBubble(
  BuildContext context,
  String message,
  bool isMe,
  Timestamp? timestamp,
  int index, {
  bool isSending = false,
}) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 6.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        // Avatar for received messages
        if (!isMe) ...[
          _buildUserAvatar(context, false),
          SizedBox(width: 8.w),
        ],

        // Message bubble
        Flexible(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: isMe ? null : Colors.white,
              gradient: isMe
                  ? const LinearGradient(
                      colors: [
                      Color(0xFF5170ff),
                      Color(0xFFff66c4),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r),
                bottomLeft: isMe ? Radius.circular(20.r) : Radius.circular(6.r),
                bottomRight: isMe ? Radius.circular(6.r) : Radius.circular(20.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: isMe
                      ? const Color(0xFF6366F1).withOpacity(0.25)
                      : const Color(0xFF1E293B).withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
              border: !isMe ? Border.all(color: const Color(0xFFE2E8F0), width: 1.5) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.isNotEmpty ? message : "[empty]",
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: isMe ? Colors.white : Colors.white60,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                if (isSending) ...[
                  SizedBox(height: 6.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 12.w,
                        height: 12.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Sending...',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.white.withOpacity(0.8),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
                if (timestamp != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    _formatTime(timestamp),
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: isMe ? Colors.white.withOpacity(0.7) : Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Avatar for sent messages
        if (isMe) ...[
          SizedBox(width: 8.w),
          _buildUserAvatar(context, true),
        ],
      ],
    ),
  );
}


  Widget _buildUserAvatar(BuildContext context, bool isMe) {
    return Container(
      width: 36.w,
      height: 36.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
        gradient: isMe
            ? const LinearGradient(
                  colors: [
                  Color(0xFF5170ff),
                  Color(0xFFff66c4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isMe ? null : const Color(0xFFE2E8F0),
        boxShadow: [
          BoxShadow(
            color: isMe 
                ? const Color(0xFF5170ff).withOpacity(0.3)
                : const Color(0xFF1E293B).withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
              ),
              child: Icon(
                Icons.person,
        size: 18.sp,
        color: isMe ? Colors.white : const Color(0xFF64748B),
      ),
    );
  }

  Widget _buildMessageStatus(Timestamp? messageTimestamp, {bool isSending = false}) {
    if (isSending) {
      return SizedBox(
        width: 12.w,
        height: 12.h,
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            Colors.white.withOpacity(0.7),
          ),
        ),
      );
    }
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.done_all,
          size: 14.sp,
          color: Colors.white.withOpacity(0.7),
        ),
      ],
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          _buildUserAvatar(context, false),
          SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E293B).withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            child: AnimatedBuilder(
              animation: _typingAnimation,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTypingDot(0),
                    SizedBox(width: 4.w),
                    _buildTypingDot(1),
                    SizedBox(width: 4.w),
                    _buildTypingDot(2),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return AnimatedBuilder(
      animation: _typingAnimation,
      builder: (context, child) {
        final delay = index * 0.2;
        final animationValue = (_typingAnimation.value - delay).clamp(0.0, 1.0);
        final opacity = (animationValue * 2 - 1).abs();
        
        return Container(
          width: 6.w,
          height: 6.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF94A3B8).withOpacity(opacity),
          ),
        );
      },
    );
  }

  Widget _buildModernInputField(BuildContext context, String currentUserId, String tappedUserId) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        // boxShadow: [
        //   BoxShadow(
        //     color: Color(0xFF1E293B),
        //     blurRadius: 20,
        //     offset: Offset(0, -5),
        //   ),
        // ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.5,
                    ),
                  ),
                  child: TextField(
                    controller: _msgCtrl,
                    focusNode: _msgFocus,
                    enabled: !_isSending,
                    textInputAction: TextInputAction.send,
                    minLines: 1,
                    maxLines: 4,
                    onSubmitted: !_isSending ? (_) => _send(currentUserId, tappedUserId) : null,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Poppins',
                      color: const Color(0xFF1E293B),
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Message...',
                      hintStyle: TextStyle(
                        fontFamily: 'Poppins',
                        color: const Color(0xFF94A3B8),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 11.h,
                      ),
                      isDense: true,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              AnimatedBuilder(
                animation: _sendButtonScaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _sendButtonScaleAnimation.value,
                    child: _isSending
                        ? Container(
                            height: 50.h,
                            width: 50.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: SizedBox(
                                height: 20.h,
                                width: 20.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF5170ff),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : GestureDetector(
                            onTap: () => _send(currentUserId, tappedUserId),
                            child: ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [
                                  Color(0xFF5170ff),
                                  Color(0xFFff66c4),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(bounds),
                              child: Icon(
                                Icons.send_rounded,
                                size: 30.sp, 
                                color: Colors.white,
                              ),
                            ),
                          ),

                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(Timestamp timestamp) {
    final dateTime = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${dateTime.day}/${dateTime.month}';
    } else if (difference.inHours > 0) {
      return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}