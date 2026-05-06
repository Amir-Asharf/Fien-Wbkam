import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/features/customer/providers/profile_provider.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileProvider()..aboutAppMessage(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حول التطبيق'),
        ),
        body: Consumer<ProfileProvider>(builder: (context, provider, child) {
          return handleRequestView(
            errorMessage: provider.errorMessage ?? "هناك مشكلة",
            refresh: () => provider.aboutAppMessage(),
            statusRequest: provider.statusRequest,
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  provider.aboutApp,
                  textAlign: TextAlign.center,
                  style: AppStyles.black16W500,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
