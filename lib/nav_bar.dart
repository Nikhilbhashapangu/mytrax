import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mytrax/controllers/session_controller.dart';
import 'package:mytrax/home_screen.dart';
import 'package:mytrax/main.dart';
import 'package:mytrax/stats_screen.dart';
import 'package:mytrax/treasure_screen.dart';

class MainNavigationScreenWithPageView extends StatefulWidget {
  @override
  State<MainNavigationScreenWithPageView> createState() =>
      _MainNavigationScreenWithPageViewState();
}

class _MainNavigationScreenWithPageViewState
    extends State<MainNavigationScreenWithPageView> {
  int _currentIndex = 0;
  late PageController _pageController;
  final controller = Get.put(SessionController());

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
              HapticFeedback.lightImpact();
            },
            children: [
              HomeScreen(),
              StatsScreen(),
              TreasureScreen(),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _buildCustomBottomNav(),
    );
  }

  Widget _buildCustomBottomNav() {
    return Container(
      margin: EdgeInsets.fromLTRB(30, 0, 30, 0),
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent, 
        borderRadius: BorderRadius.circular(60),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            index: 0,
            icon: Icons.home_rounded,
            activeColor: Colors.blueAccent,
          ),
          _buildNavItem(
            index: 1,
            icon: Icons.bar_chart_rounded,
            activeColor: Colors.blueAccent,
          ),
          _buildNavItem(
            index: 2,
            icon: Icons.stars_rounded,
            activeColor: Colors.blueAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          _pageController.animateToPage(
            index,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Icon(
            icon,
            color: isSelected ? activeColor : Colors.white54,
            size: isSelected ? 28 : 24,
          ),
        ),
      ),
    );
  }
}
