import 'package:facebook_replication/screens/needs_screen.dart';
import 'package:facebook_replication/screens/proceeds_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/custom_text.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'volunteer_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, this.username = ''});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0; 
  late PageController pageController;

  final List<Widget> pages = [
    const ProceedsReportScreen(),
    NeedsScreen(),
    const VolunteerScreen(),
    const ProfileScreen(),
  ];

  final List<String> pageTitles = [
    'Dashboard',
    'Orphanage Needs',
    'Volunteer Opportunities',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    pageController = PageController(initialPage: 0); 
  }

  @override
  Widget build(BuildContext context) {
    final themeModel = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, 
        elevation: 2,
        title: CustomText(
          text: pageTitles[selectedIndex],
          fontSize: 17.sp,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF756AB6),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: PageView(
        controller: pageController,
        children: pages,
        onPageChanged: (page) {
          setState(() {
            selectedIndex = page;
          });
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: const Color(0xFF756AB6),
        unselectedItemColor: Colors.grey,
        currentIndex: selectedIndex,
        onTap: onTappedBar,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Needs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard),
            label: 'Volunteer',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void onTappedBar(int value) {
    setState(() {
      selectedIndex = value;
    });
    pageController.jumpToPage(value);
  }
}
