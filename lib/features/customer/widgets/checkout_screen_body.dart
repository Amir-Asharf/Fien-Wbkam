import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/models/delivery_method_model.dart';
import 'package:shebin_shop/features/customer/providers/cheout_provider.dart';
import 'package:shebin_shop/features/customer/widgets/product_card_widget.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';

class CheckoutScreenBody extends StatefulWidget {
  final List<DeliveryMethodModel> deliveryMethods;
  final ProductModel? productModel;

  const CheckoutScreenBody({
    super.key,
    required this.deliveryMethods,
    this.productModel,
  });

  @override
  State<CheckoutScreenBody> createState() => _CheckoutScreenBodyState();
}

class _CheckoutScreenBodyState extends State<CheckoutScreenBody> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();

  // Selected delivery method
  DeliveryMethodModel? _selectedDeliveryMethod;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Create the checkout JSON
  Map<String, dynamic> _createCheckoutData() {
    return {
      "basketId": CacheHelper().getData(key: "userId"),
      "deliveryMethodId": _selectedDeliveryMethod?.id ?? 0,
      "shippingAddress": {
        "id": 0,
        "firstName": _firstNameController.text,
        "lastName": _lastNameController.text,
        "street": _streetController.text,
        "city": _cityController.text,
        "phoneNumber": _phoneController.text,
      }
    };
  }

  Map<String, dynamic> _createBuyNowData() {
    return {
      "items": {
        "productId": widget.productModel!.id,
        "name": widget.productModel!.name,
        "imageUrl": widget.productModel!.productImages![0].imageUrl,
        "price": widget.productModel!.price,
        "quantity": 1
      },
      "deliveryMethodId": _selectedDeliveryMethod?.id ?? 0,
      "shippingAddress": {
        "id": 0,
        "firstName": _firstNameController.text,
        "lastName": _lastNameController.text,
        "street": _streetController.text,
        "city": _cityController.text,
        "phoneNumber": _phoneController.text,
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Delivery Method Section
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.productModel != null) buildProductMethod(),
                      Text(
                        'طريقة التوصيل',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<DeliveryMethodModel>(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        value: _selectedDeliveryMethod,
                        decoration: const InputDecoration(
                          labelText: 'اختر طريقة التوصيل',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.local_shipping),
                        ),
                        items: widget.deliveryMethods.map((method) {
                          return DropdownMenuItem<DeliveryMethodModel>(
                            value: method,
                            child: Text(
                              method.name ?? 'غير معروف',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          );
                        }).toList(),
                        onChanged: (DeliveryMethodModel? newValue) {
                          setState(() {
                            _selectedDeliveryMethod = newValue;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'يرجى اختيار طريقة التوصيل';
                          }
                          return null;
                        },
                      ),

                      // Display selected delivery method details
                      if (_selectedDeliveryMethod != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedDeliveryMethod!.name ??
                                          'غير معروف',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (_selectedDeliveryMethod!.deliveryTime !=
                                        null)
                                      Text(
                                        'وقت التوصيل: ${_selectedDeliveryMethod!.deliveryTime}',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 14,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                '${_selectedDeliveryMethod!.price} جنية',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Shipping Address Section
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'عنوان الشحن',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),

                      // First Name
                      TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _firstNameController,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الأول',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال الاسم الأول';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // Last Name
                      TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _lastNameController,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الأخير',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال الاسم الأخير';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // Street
                      TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _streetController,
                        decoration: const InputDecoration(
                          labelText: 'عنوان الشارع',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.home),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال عنوان الشارع';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // City
                      TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _cityController,
                        decoration: const InputDecoration(
                          labelText: 'المدينة',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_city),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال اسم المدينة';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // Phone Number
                      TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الهاتف',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال رقم الهاتف';
                          } else if (value.length != 11) {
                            return 'يرجى إدخال رقم هاتف صحيح';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Submit Button
              Consumer<ChekoutProvider>(
                  builder: (context, chekoutProvider, child) {
                return chekoutProvider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              if (_selectedDeliveryMethod == null) {
                                showErrorToast('يرجى اختيار طريقة التوصيل');
                              } else {
                                if(widget.productModel != null){
                                  await chekoutProvider.buyNow(_createBuyNowData());
                                }else{
                                  await chekoutProvider.createOrder(_createCheckoutData());
                                }
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'إتمام الطلب',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Card buildProductMethod() {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.greyColor.withAlpha(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: widget.productModel!.productImages![0].imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorWidget: (context, url, error) => Icon(
                    Icons.store,
                    size: 30,
                    color: AppColors.secondryClr,
                  ),
                ),
              ),
            ),
            horizontalSpace(13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.productModel!.name!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  verticalSpace(4),
                  Text(
                    "المتجر : ${widget.productModel!.shopName!}",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  verticalSpace(4),
                  Text(
                    "الكميه : ${1}",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  verticalSpace(8),
                  Text(
                    'ج.م ${widget.productModel!.price!}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
