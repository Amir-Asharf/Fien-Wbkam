import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/styles/app_assets.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/features/notifications/notification_model.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/customer/screens/order_details_screen.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_dashboard_screen.dart';

class NotificationItem extends StatelessWidget {
  const NotificationItem({
    super.key,
    required this.notification,
  });
  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        context
            .read<NotificationsProvider>()
            .deleteNotification(notification: notification);
      },
      background: Container(
          alignment: Alignment.centerLeft,
          color: AppColors.redColor,
          
          child: IconButton(
              onPressed: () {},
              icon: Icon(
                IconlyLight.delete,
                color: AppColors.whiteColor,
              ))),
      child: InkWell(
        onTap: () async {
          if (notification.isRead == false) {
            notification.isRead = true;
            context
                .read<NotificationsProvider>()
                .markAsRead(notification: notification);
          }
          if(notification.orderId != null){
            navigateTo(OrderDetailsScreen(orderID: notification.orderId!));
          }else{
            navigateAndFinish(VendorDashboardScreen());
          }
          // if (notification.status == "offer") {
          //   navigateTo(ClientOrderWorkers(
          //       requestServiceModel: RequestServiceModel(
          //     id: notification.orderId!,
          //   )));
          // } else if (notification.status == "new request") {
          //   navigateTo(AllRequestServicesScreen());
          // } else if (notification.status == "request") {
          //   navigateTo(RequestServiceScreen(requestId: notification.orderId!));
          // }else if (notification.status == "Worker Status") {
          //   if(notification.title == "تمت الموافقة على حسابك ك فني"){
          //     CacheHelper().saveData(key: "isWorkerApproved", value: true);

          //   }
          //   navigateTo(UploadWorkerImages());
          // } else {
          //   navigateTo(OrderDetailsScreen(id: notification.orderId!));
          // }
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 20),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightWhite,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              SvgPicture.asset(notification.isRead!
                  ? Assets.imagesReadNotification
                  : Assets.imagesUnReadNotification),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(notification.title!, style: AppStyles.black12w600),
                    SizedBox(height: 5),
                    Text(notification.message!, style: AppStyles.grey12W400),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
