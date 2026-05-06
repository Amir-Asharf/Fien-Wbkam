import 'package:url_launcher/url_launcher_string.dart';
import 'package:whatsapp_unilink/whatsapp_unilink.dart';

sendWhatsappMessage() async {
  final link = WhatsAppUnilink(
    phoneNumber: '+201067210792',
    text: "",
  );
  await launchUrlString('$link');
}