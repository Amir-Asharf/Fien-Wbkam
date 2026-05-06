import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/check_if_is_login.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/widgets/empty_list.dart';
import 'package:shebin_shop/core/widgets/not_login_widget.dart';
import 'package:shebin_shop/features/notifications/notification_item.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/customer/widgets/customer_app_bar.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationsProvider>(context, listen: false)
          .getAllNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: CustomerAppBar(title: 'الاشعارات' , isHome: false),
      ),
      body:checkIsLogin() ?  Consumer<NotificationsProvider>(
        builder: (context, provider, child) {
          return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: 'حدث خطأ ما',
              refresh: () => provider.getAllNotifications(),
              body: RefreshIndicator(
            onRefresh: () async {
              provider.getAllNotifications();
            },
            child: provider.notifications.isEmpty
                ? ListView(
                    children: [
                      SizedBox(height: MediaQuery.sizeOf(context).height * 0.3),
                      Center(child: EmptyList(message: 'لا يوجد اشعارات')),
                    ],
                  )
                : ListView.builder(
                    itemCount: provider.notifications.length,
                    padding: EdgeInsets.all(24),
                    itemBuilder: (context, index) {
                      var notification = provider.notifications[index];
                      return NotificationItem(notification: notification);
                    },
                  ),
          ));
        },
      ) : NotLoginWidget(),
    );
  }
}
