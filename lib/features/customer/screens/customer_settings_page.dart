import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/send_whatsapp_message.dart';
import 'package:shebin_shop/core/widgets/not_login_widget.dart';
import 'package:shebin_shop/features/customer/screens/about_app_screen.dart';
import 'package:shebin_shop/features/notifications/notifications_screen.dart';
import 'package:shebin_shop/features/auth/screens/login_screen.dart';
import 'package:shebin_shop/features/customer/screens/change_password_screen.dart';
import 'package:shebin_shop/features/customer/screens/customer_edit_profile_screen.dart';
import 'package:shebin_shop/features/customer/screens/orders_screen.dart';
import 'package:shebin_shop/features/customer/widgets/customer_app_bar.dart';
import 'package:shebin_shop/features/customer/widgets/settings_card_widget.dart';

class CustomerSettingsPage extends StatelessWidget {
  const CustomerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: CustomerAppBar(title: 'الإعدادات'),
      ),
      body: CacheHelper().getData(key: 'TOKEN') != null
          ? ListView(
              padding: EdgeInsets.all(16),
              children: [
                SettingsCard(
                  icon: Icons.person,
                  title: 'الملف الشخصي',
                  subtitle: 'إدارة معلوماتك الشخصية',
                  onTap: () {
                    navigateTo(CustomerEditProfileScreen());
                  },
                ),
                SettingsCard(
                  icon: Icons.notifications,
                  title: 'الإشعارات',
                  subtitle: 'إعدادات الإشعارات والتنبيهات',
                  onTap: () => navigateTo(NotificationsScreen()),
                ),
                SettingsCard(
                  icon: Icons.shopping_cart,
                  title: "الطلبات",
                  subtitle: "إدارة الطلبات الخاصة بك",
                  onTap: () => navigateTo(OrdersScreen()),
                ),
                SettingsCard(
                  icon: Icons.security,
                  title: 'كلمه المرور',
                  subtitle: 'تغيير كلمة المرور الخاصة بك',
                  onTap: () {
                    navigateTo(ChangePasswordScreen());
                  },
                ),
                SettingsCard(
                  icon: Icons.help,
                  title: 'المساعدة والدعم',
                  subtitle: 'الحصول على المساعدة',
                  onTap: () {
                    sendWhatsappMessage();
                  },
                ),
                SettingsCard(
                  icon: Icons.info,
                  title: 'حول التطبيق',
                  subtitle: 'معلومات عن التطبيق',
                  onTap: () => navigateTo(AboutAppScreen()),
                ),
                SettingsCard(
                  icon: Icons.logout,
                  title: "تسجيل الخروج",
                  trailling: false,
                  onTap: () {
                    showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text('تسجيل الخروج'),
                            content: Text('هل أنت متأكد من تسجيل الخروج؟'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text('إلغاء'),
                              ),
                              TextButton(
                                onPressed: () {
                                  CacheHelper().clearData();
                                  navigateAndFinish(LoginScreen());
                                },
                                child: Text('تسجيل الخروج'),
                              ),
                            ],
                          );
                        });
                  },
                ),
              ],
            )
          : NotLoginWidget(),
    );
  }
}

