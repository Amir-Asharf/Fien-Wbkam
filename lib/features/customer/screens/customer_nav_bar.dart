// ignore_for_file: deprecated_member_use

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:iconly/iconly.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/screens/customer_home_page.dart';
import 'package:shebin_shop/features/customer/screens/customer_products_page.dart';
import 'package:shebin_shop/features/customer/screens/customer_settings_page.dart';
import 'package:shebin_shop/features/customer/screens/customer_stores_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const CustomerHomePage(),
    const CustomerProductsPage(),
    const CustomerStoresPage(),
    const CustomerSettingsPage(),
  ];

  void _onTabChanged(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBody: true, // Important: Allows body to go behind the navbar
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondryClr.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.secondryClr
                      .withValues(alpha: 0.7), // Semi-transparent
                  borderRadius: BorderRadius.circular(40.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  child: GNav(
                    gap: 8,
                    activeColor: Colors.white,
                    iconSize: 24.sp,
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    duration: const Duration(milliseconds: 400),
                    tabBackgroundColor: AppColors.primaryColor,
                    color: Colors.white.withValues(alpha: 0.8),
                    tabs: const [
                      GButton(
                        icon: IconlyBold.home,
                        text: '',
                      ),
                      GButton(
                        icon: IconlyBold.bag_2,
                        text: '',
                      ),
                      GButton(
                        icon: IconlyBold.buy,
                        text: '',
                      ),
                      GButton(
                        icon: IconlyBold.setting,
                        text: '',
                      ),
                    ],
                    selectedIndex: _currentIndex,
                    onTabChange: _onTabChanged,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
