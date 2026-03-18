import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  User? _user;
  bool _isLoading = true;
  LoginType? _loginType;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    final lt = await _userService.getLoginType();
    LoginType loginType = lt ??
        (_userService.currentUser != null
            ? LoginType.firebase
            : LoginType.mongodb);
    _loginType = loginType;

    if (loginType == LoginType.mongodb) {
      final userData = await _userService.getUserData();
      setState(() {
        _user = User(
          uid: userData['uid'] ?? '',
          firstName: userData['firstName'] ?? '',
          lastName: userData['lastName'] ?? '',
          age: userData['age'] ?? '',
          gender: userData['gender'] ?? '',
          contactNumber: userData['contactNumber'] ?? '',
          email: userData['email'] ?? '',
          username: userData['username'] ?? '',
          address: userData['address'] ?? '',
          isActive: userData['isActive'] ?? false,
          type: userData['type'] ?? '',
        );
        _isLoading = false;
      });
    } else {
      final fu = _userService.currentUser;
      final prefsUser = await _userService.getUserData();
      setState(() {
        _user = User(
          uid: fu?.uid ?? prefsUser['uid'] ?? '',
          firstName: fu?.displayName ?? prefsUser['firstName'] ?? '',
          lastName: '',
          age: '',
          gender: '',
          contactNumber: '',
          email: fu?.email ?? prefsUser['email'] ?? '',
          username: fu?.displayName ?? prefsUser['username'] ?? '',
          address: prefsUser['address'] ?? '',
          isActive: true,
          type: 'firebase',
        );
        _isLoading = false;
      });
    }
  }

  Widget _buildInfoCard(String label, String value, IconData icon,
      {bool isStatus = false, bool editable = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF756AB6), width: 1),
      ),
      child: ListTile(
        dense: true, 
        leading: Icon(icon, color: const Color(0xFF756AB6), size: 22),
        title: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF756AB6),
          ),
        ),
        subtitle: Text(
          value.isNotEmpty ? value : "-",
          style: TextStyle(
            fontSize: 13,
            color: const Color(0xFF756AB6),
            fontWeight: isStatus ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        trailing: editable
            ? IconButton(
                icon: const Icon(Icons.edit, color: Color(0xFF756AB6), size: 20),
                onPressed: _showUpdateUsernameDialog,
              )
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Future<void> _showUpdateUsernameDialog() async {
    final controller = TextEditingController(text: _user?.username ?? '');

    final result = await showDialog<String>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFFFE5E5),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Update Username",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF756AB6),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'New username',
                    prefixIcon:
                        const Icon(Icons.person, color: Color(0xFF756AB6)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFF756AB6), width: 0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _gradientButton("Cancel", () {
                        Navigator.pop(context, null);
                      }),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _gradientButton("Save", () {
                        Navigator.pop(context, controller.text.trim());
                      }),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );

    if (result != null && result.isNotEmpty) {
      try {
        await _userService.updateUsernameByType(username: result);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Username updated')));
        await _loadUserData();
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed: $e')));
      }
    }
  }

  Widget _gradientButton(String text, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE5E5), Color(0xFFE0AED0), Color(0xFFAC87C5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFF756AB6), width: 0.5),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE5E5),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _user == null
              ? Center(
                  child: Text('No user data found',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600])))
              : SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      // Profile Header (smaller)
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: const Color(0xFF756AB6), width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 40, // smaller avatar
                              backgroundColor: const Color(0xFFAC87C5),
                              child: Text(
                                _user!.firstName.isNotEmpty
                                    ? _user!.firstName[0].toUpperCase()
                                    : "?",
                                style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "${_user!.firstName} ${_user!.lastName}",
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF756AB6)),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0AED0),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              _user!.type.toUpperCase(),
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF756AB6)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      
                      _buildInfoCard("Email", _user!.email, Icons.email),
                      _buildInfoCard("Username", _user!.username, Icons.person,
                          editable: true),
                      _buildInfoCard(
                          "Contact Number", _user!.contactNumber, Icons.phone),
                      _buildInfoCard("Age", _user!.age, Icons.cake),
                      _buildInfoCard("Gender", _user!.gender, Icons.people),
                      _buildInfoCard("Address", _user!.address, Icons.location_on),
                      _buildInfoCard(
                          "Status",
                          _user!.isActive ? "Active" : "Inactive",
                          _user!.isActive
                              ? Icons.check_circle
                              : Icons.cancel,
                          isStatus: true),
                    ],
                  ),
                ),
    );
  }
}
