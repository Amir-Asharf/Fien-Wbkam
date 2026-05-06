import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

class AddOfferProvider extends ChangeNotifier {
  TextEditingController offerNameController = TextEditingController();
  TextEditingController offerDescriptionController = TextEditingController();
  TextEditingController offerPriceController = TextEditingController();
  TextEditingController offerDiscountController = TextEditingController();
  TextEditingController offerStartDateController = TextEditingController();
  TextEditingController offerEndDateController = TextEditingController();

  XFile? offerImage;
  var formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    offerNameController.dispose();
    offerDescriptionController.dispose();
    offerPriceController.dispose();
    offerDiscountController.dispose();
    offerStartDateController.dispose();
    offerEndDateController.dispose();

    super.dispose();
  }

  selectOfferImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      offerImage = image;
      notifyListeners();
    }
  }
}