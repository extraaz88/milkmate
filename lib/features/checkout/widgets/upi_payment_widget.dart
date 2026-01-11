import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_button_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_image_widget.dart';
import 'package:stackfood_multivendor/features/checkout/controllers/checkout_controller.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/upi_payment_method_model.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class UpiPaymentScreen extends StatefulWidget {
  final UpiPaymentMethodModel upiMethod;
  final double totalAmount;
  
  const UpiPaymentScreen({
    Key? key, 
    required this.upiMethod,
    required this.totalAmount,
  }) : super(key: key);

  @override
  State<UpiPaymentScreen> createState() => _UpiPaymentScreenState();
}

class _UpiPaymentScreenState extends State<UpiPaymentScreen> {
  final TextEditingController _transactionIdController = TextEditingController();
  final TextEditingController _payerNameController = TextEditingController();
  File? _paymentScreenshot;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    
    // Check for web platform at initialization
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.dialog(
          AlertDialog(
            title: Text('web_platform_limitation'.tr),
            content: Text('image_upload_not_supported_web'.tr),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back();
                  Get.back(); // Return to previous screen
                },
                child: Text('understand'.tr),
              ),
            ],
          ),
          barrierDismissible: false,
        );
      });
    }
  }

  @override
  void dispose() {
    _transactionIdController.dispose();
    _payerNameController.dispose();
    super.dispose();
  }

  Future<void> _selectImage() async {
    if (kIsWeb) {
      Get.snackbar(
        'error'.tr, 
        'image_upload_not_supported_web'.tr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _paymentScreenshot = File(image.path);
      });
    }
  }

  String _generateUpiString() {
    return 'upi://pay?pa=${widget.upiMethod.upiId}'
      '&pn=${Uri.encodeComponent(widget.upiMethod.merchantName)}'
      '&am=${widget.totalAmount}'
      '&cu=INR'
      '&tn=${Uri.encodeComponent("Payment for order")}';
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Get.back(result: null); // Explicitly return null to checkout screen
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('upi_payment'.tr),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Get.back(result: null), // Explicitly return null to checkout screen
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.upiMethod.methodName,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              
              Text(
                widget.upiMethod.instructions,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 1,
                      blurRadius: 5,
                    )
                  ],
                ),
                padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                child: Column(
                  children: [
                    Text(
                      'scan_to_pay'.tr,
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    
                    QrImageView(
                      data: _generateUpiString(),
                      version: QrVersions.auto,
                      size: 200.0,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${'amount'.tr}: ', style: robotoBold),
                        Text(
                          '₹${widget.totalAmount.toStringAsFixed(2)}',
                          style: robotoBold.copyWith(color: Theme.of(context).primaryColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              
              if (!kIsWeb) ...[
                TextField(
                  controller: _transactionIdController,
                  decoration: InputDecoration(
                    labelText: 'transaction_id'.tr,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                
                TextField(
                  controller: _payerNameController,
                  decoration: InputDecoration(
                    labelText: 'payer_name'.tr,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),
                
                InkWell(
                  onTap: _selectImage,
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).primaryColor),
                      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    ),
                    child: _paymentScreenshot != null
                      ? Image.file(_paymentScreenshot!, fit: BoxFit.cover)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.file_upload, size: 40, color: Theme.of(context).primaryColor),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Text('upload_payment_screenshot'.tr, style: robotoRegular),
                          ],
                        ),
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),
                
                GetBuilder<CheckoutController>(builder: (checkoutController) {
                  return !checkoutController.isLoading ? CustomButtonWidget(
                    buttonText: 'confirm_payment'.tr,
                    onPressed: () {
                      if (_transactionIdController.text.isEmpty) {
                        Get.snackbar('error'.tr, 'please_enter_transaction_id'.tr);
                        return;
                      }
                      if (_payerNameController.text.isEmpty) {
                        Get.snackbar('error'.tr, 'please_enter_payer_name'.tr);
                        return;
                      }
                      if (_paymentScreenshot == null) {
                        Get.snackbar('error'.tr, 'please_upload_payment_screenshot'.tr);
                        return;
                      }
                      
                      // Create payment details map
                      Map<String, String> paymentDetails = {
                        'transaction_id': _transactionIdController.text,
                        'payer_name': _payerNameController.text,
                        // We will handle the screenshot in the controller
                      };
                      
                      // Call checkout controller to process UPI payment
                      checkoutController.processUpiPayment(paymentDetails, _paymentScreenshot!, widget.upiMethod.id);
                    },
                  ) : Center(child: CircularProgressIndicator());
                }),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 48),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Text(
                        'web_platform_limitation'.tr,
                        style: robotoBold.copyWith(color: Colors.orange),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Text(
                        'please_use_mobile_app_for_upi_payments'.tr,
                        style: robotoRegular,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
} 