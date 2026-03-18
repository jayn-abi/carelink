import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/user_service.dart';
import '../screens/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UserService _userService = UserService();

  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureDeletePassword = true;

  Future<void> _showChangePasswordDialog() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFFFE5E5),
        child: StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(18),
            child: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Change Password",
                    style: TextStyle(
                      fontSize: 18, // reduced
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF756AB6),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: currentCtrl,
                    decoration: _inputDecoration(
                      "Current Password",
                      Icons.lock_outline,
                      obscureToggle: () {
                        setState(() {
                          _obscureCurrentPassword = !_obscureCurrentPassword;
                        });
                      },
                      isObscure: _obscureCurrentPassword,
                    ),
                    obscureText: _obscureCurrentPassword,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: newCtrl,
                    decoration: _inputDecoration(
                      "New Password",
                      Icons.lock_reset,
                      obscureToggle: () {
                        setState(() {
                          _obscureNewPassword = !_obscureNewPassword;
                        });
                      },
                      isObscure: _obscureNewPassword,
                    ),
                    obscureText: _obscureNewPassword,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _gradientButton("Cancel", () {
                          Navigator.pop(context, false);
                        }),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _gradientButton("Change", () {
                          Navigator.pop(context, true);
                        }),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await _userService.changePasswordByType(
          currentPassword: currentCtrl.text.trim(),
          newPassword: newCtrl.text.trim(),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password changed successfully ')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  Future<void> _showDeleteAccountDialog() async {
    final passwordCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFFFE5E5),
        child: StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(18),
            child: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Delete Account",
                    style: TextStyle(
                      fontSize: 18, // reduced
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF756AB6),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "This will permanently delete your account.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black87, fontSize: 13), // reduced
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: passwordCtrl,
                    decoration: _inputDecoration(
                      "Confirm Password",
                      Icons.lock,
                      obscureToggle: () {
                        setState(() {
                          _obscureDeletePassword = !_obscureDeletePassword;
                        });
                      },
                      isObscure: _obscureDeletePassword,
                    ),
                    obscureText: _obscureDeletePassword,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _gradientButton("Cancel", () {
                          Navigator.pop(context, false);
                        }),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _gradientButton("Delete", () {
                          Navigator.pop(context, true);
                        }),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await _userService.deleteAccountByType(
          email: _userService.currentUser?.email,
          password: passwordCtrl.text.trim(),
        );
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeModel = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFE5E5),
      appBar: AppBar(
  title: const Text(
    "Settings",
    style: TextStyle(
      color: Color(0xFF756AB6),
      fontSize: 16, 
      fontWeight: FontWeight.w600,
    ),
  ),
  backgroundColor: Color(0xFFFFE5E5),
  elevation: 0,
  iconTheme: IconThemeData(color: Color(0xFF756AB6)),
),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _settingsCard(
              icon: Icons.lock_reset,
              color: const Color(0xFF756AB6),
              title: "Change Password",
              onTap: _showChangePasswordDialog,
            ),
            const SizedBox(height: 12),
            _settingsCard(
              icon: Icons.person_remove,
              color: const Color(0xFFAC87C5),
              title: "Delete Account",
              onTap: _showDeleteAccountDialog,
            ),
            const SizedBox(height: 12),
            _settingsCard(
              icon: Icons.logout,
              color: const Color(0xFF756AB6),
              title: "Logout",
              onTap: () async {
                await _userService.logout();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsCard({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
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
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Color(0xFF756AB6))),
        trailing: const Icon(Icons.arrow_forward_ios,
            color: Color(0xFF756AB6), size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _gradientButton(String text, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFE5E5),
            Color(0xFFE0AED0),
            Color(0xFFAC87C5),
          ],
          stops: [0.0, 0.5, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(0xFF756AB6), width: 0.5),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, color: Colors.white), // reduced
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon,
      {VoidCallback? obscureToggle, bool isObscure = false}) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 13), // reduced
      prefixIcon: Icon(icon, color: const Color(0xFF756AB6), size: 20),
      suffixIcon: obscureToggle != null
          ? IconButton(
              icon: Icon(
                isObscure ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF756AB6),
                size: 20,
              ),
              onPressed: obscureToggle,
            )
          : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 1.2),
      ),
    );
  }
}
