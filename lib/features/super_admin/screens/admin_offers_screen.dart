import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/empty_list.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/super_admin/providers/admin_offers_provider.dart';
import 'package:shebin_shop/features/super_admin/screens/add_offer_screen.dart';
import 'package:shebin_shop/features/super_admin/widgets/offer_card_widget.dart';

class AdminOffersScreen extends StatelessWidget {
  const AdminOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AdminOffersProvider()..getOffers(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "العروض",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.whiteColor,
        ),
        body: Consumer<AdminOffersProvider>(builder: (context, provider, c) {
          return handleRequestView(
            errorMessage: provider.errorMessage ?? "هناك مشكله ",
            refresh: () => provider.getOffers(),
            statusRequest: provider.statusRequest,
            body: provider.isLoading
                ? Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(
                          child: provider.offers.isEmpty
                              ? EmptyList(message: "لا يوجد عروض")
                              : ListView.builder(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 14),
                                  itemCount: provider.offers.length,
                                  itemBuilder: (context, index) {
                                    var offer = provider.offers[index];
                                    return OfferCard(
                                      offer: offer,
                                      onDelete: () => _showDeleteDialog(
                                          context, provider, index),
                                    );
                                  },
                                )),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: MainButton(
                            title: 'إضافة عرض',
                            onPressed: () => navigateTo(AddOfferScreen())),
                      ),
                    ],
                  ),
          );
        }),
      ),
    );
  }
}

// Add this method to your AdminOffersScreen class
void _showDeleteDialog(
    BuildContext context, AdminOffersProvider provider, int index) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('حذف العرض'),
      content: const Text('هل أنت متأكد من حذف هذا العرض؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            provider.deleteOffer(provider.offers[index].id!);
          },
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('حذف'),
        ),
      ],
    ),
  );
}
