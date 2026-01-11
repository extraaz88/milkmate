import 'package:stackfood_multivendor/features/cart/controllers/cart_controller.dart';
import 'package:stackfood_multivendor/features/checkout/controllers/checkout_controller.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/place_order_body_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/place_order_body_model.dart' as place_order_model;
import 'package:stackfood_multivendor/features/checkout/domain/models/pricing_view_model.dart';
import 'package:stackfood_multivendor/features/checkout/widgets/payment_method_bottom_sheet.dart';
import 'package:stackfood_multivendor/features/coupon/controllers/coupon_controller.dart';
import 'package:stackfood_multivendor/features/profile/controllers/profile_controller.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/features/address/domain/models/address_model.dart';
import 'package:stackfood_multivendor/features/cart/domain/models/cart_model.dart';
import 'package:stackfood_multivendor/features/auth/controllers/auth_controller.dart';
import 'package:stackfood_multivendor/features/location/controllers/location_controller.dart';
import 'package:stackfood_multivendor/helper/address_helper.dart';
import 'package:stackfood_multivendor/helper/date_converter.dart';
import 'package:stackfood_multivendor/helper/price_converter.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/common/widgets/custom_button_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderPlaceButton extends StatelessWidget {
  final CheckoutController checkoutController;
  final LocationController locationController;
  final bool todayClosed;
  final bool tomorrowClosed;
  final double orderAmount;
  final double? deliveryCharge;
  final double tax;
  final double? discount;
  final double total;
  final double? maxCodOrderAmount;
  final int subscriptionQty;
  final List<CartModel> cartList;
  final bool isCashOnDeliveryActive;
  final bool isDigitalPaymentActive;
  final bool isOfflinePaymentActive;
  final bool isWalletActive;
  final bool fromCart;
  final TextEditingController guestNameTextEditingController;
  final TextEditingController guestNumberTextEditingController;
  final TextEditingController guestEmailController;
  final FocusNode guestNumberNode;
  final FocusNode guestEmailNode;
  final CouponController couponController;
  final double subTotal;
  final bool taxIncluded;
  final double taxPercent;
  final double extraPackagingAmount;

  const OrderPlaceButton({
    super.key, required this.checkoutController, required this.locationController,
    required this.todayClosed, required this.tomorrowClosed, required this.orderAmount, this.deliveryCharge,
    required this.tax, this.discount, required this.total, this.maxCodOrderAmount, required this.subscriptionQty,
    required this.cartList, required this.isCashOnDeliveryActive, required this.isDigitalPaymentActive,
    required this.isWalletActive, required this.fromCart, required this.guestNameTextEditingController, required this.guestNumberTextEditingController,
    required this.guestNumberNode, required this.isOfflinePaymentActive, required this.couponController, required this.subTotal,
    required this.taxIncluded, required this.taxPercent, required this.guestEmailController, required this.guestEmailNode, required this.extraPackagingAmount});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Dimensions.webMaxWidth,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: SafeArea(
        child: CustomButtonWidget(
            buttonText: 'place_order'.tr,
            radius: Dimensions.radiusDefault,
            isLoading: checkoutController.isLoading,
            onPressed: (checkoutController.isLoading || checkoutController.isDistanceLoading || checkoutController.isLoadingTimeSlots) ? null : () {
          DateTime scheduleStartDate = _processScheduleStartDate();
          DateTime scheduleEndDate = _processScheduleEndDate();
          bool isAvailable = _checkAvailability(scheduleStartDate, scheduleEndDate);
          bool isGuestLogIn = Get.find<AuthController>().isGuestLoggedIn();
          bool datePicked = _isDatePicked();

          if(checkoutController.isDmTipSave && checkoutController.selectedTips != AppConstants.tips.length - 1) {
            Get.find<AuthController>().saveDmTipIndex(checkoutController.selectedTips.toString());
          }
          if(!checkoutController.isDmTipSave){
            Get.find<AuthController>().saveDmTipIndex('0');
          }

          if(_showsWarningMessage(context, isGuestLogIn, datePicked, isAvailable)){
            debugPrint('Warning shows');
          } else {
            _placeOrder(isGuestLogIn, datePicked, scheduleStartDate);
          }
        }),
      ),
    );
  }

  void _placeOrder(bool isGuestLogIn, bool datePicked, DateTime scheduleStartDate) {
    try {
      print('DEBUG_ORDER: Starting place order process');
      
      AddressModel? finalAddress = _processFinalAddress(isGuestLogIn);
      print('DEBUG_ORDER: Address processed - ${finalAddress != null ? 'Valid' : 'NULL'}');
      if (finalAddress == null) {
        print('DEBUG_ORDER: ERROR - finalAddress is null');
      } else {
        print('DEBUG_ORDER: Address details - lat: ${finalAddress.latitude}, lng: ${finalAddress.longitude}');
      }
      
      List<place_order_model.OnlineCart> carts = _generateOnlineCartList();
      print('DEBUG_ORDER: Generated ${carts.length} cart items');
      
      List<place_order_model.SubscriptionDays> days = _generateSubscriptionDays();
      print('DEBUG_ORDER: Generated ${days.length} subscription days');

      // Set delivery option and time slot ID
      String? deliveryOption = null;
      int? timeSlotId = null;
      
      if (checkoutController.orderType == 'delivery') {
        // Ensure deliveryOption is never null for delivery orders
        deliveryOption = checkoutController.deliveryOption ?? AppConstants.deliveryOptionPaid;
        
        if (deliveryOption == AppConstants.deliveryOptionFree && 
            checkoutController.selectedTimeSlotId != null) {
          timeSlotId = checkoutController.selectedTimeSlotId;
          print('DEBUG_ORDER: Free delivery selected with time slot: $timeSlotId');
        } else if (deliveryOption == AppConstants.deliveryOptionFree) {
          print('DEBUG_ORDER: WARNING - Free delivery selected but timeSlotId is null');
        } else {
          print('DEBUG_ORDER: Paid delivery selected, time slot is not required');
        }
        
        // Add debug logging
        print('DEBUG_ORDER: Setting delivery option: $deliveryOption, timeSlotId: $timeSlotId');
      } else {
        print('DEBUG_ORDER: Order type is ${checkoutController.orderType} (not delivery)');
      }
      
      print('DEBUG_ORDER: Creating PlaceOrderBodyModel with following data:');
      print('DEBUG_ORDER: - Restaurant ID: ${checkoutController.restaurant?.id}');
      print('DEBUG_ORDER: - Order Type: ${checkoutController.orderType}');
      print('DEBUG_ORDER: - Payment Method: ${checkoutController.paymentMethodIndex}');
      print('DEBUG_ORDER: - Distance: ${checkoutController.distance}');
      print('DEBUG_ORDER: - Delivery Option: $deliveryOption');
      print('DEBUG_ORDER: - Time Slot ID: $timeSlotId');
      
      // Add these detailed checkpoints for order-related nullable fields
      print('DEBUG_ORDER: Critical nullable fields:');
      print('DEBUG_ORDER: - finalAddress: ${finalAddress != null ? 'Not null' : 'NULL'}');
      print('DEBUG_ORDER: - scheduleAt logic: !scheduleOrder=${!checkoutController.restaurant!.scheduleOrder!}, selected date/time slots: ${checkoutController.selectedDateSlot},${checkoutController.selectedTimeSlot}');
      print('DEBUG_ORDER: - couponCode: ${Get.find<CouponController>().discount! > 0 ? Get.find<CouponController>().coupon?.code : 'NULL'}');
      print('DEBUG_ORDER: - addressType: ${finalAddress?.addressType}');
      print('DEBUG_ORDER: - userInfoModel: ${Get.find<ProfileController>().userInfoModel != null ? 'Not null' : 'NULL'}');
      
      place_order_model.PlaceOrderBodyModel placeOrderBody = place_order_model.PlaceOrderBodyModel(
        cart: carts, 
        couponDiscountAmount: Get.find<CouponController>().discount ?? 0, 
        distance: checkoutController.distance ?? 0,
        couponDiscountTitle: Get.find<CouponController>().discount! > 0 ? Get.find<CouponController>().coupon!.title : null,
        scheduleAt: !checkoutController.restaurant!.scheduleOrder! ? null : (checkoutController.selectedDateSlot == 0
            && checkoutController.selectedTimeSlot == 0) ? null : DateConverter.dateToDateAndTime(scheduleStartDate),
        orderAmount: total, 
        orderNote: checkoutController.noteController.text, 
        orderType: checkoutController.orderType,
        paymentMethod: checkoutController.paymentMethodIndex == 0 ? 'cash_on_delivery'
            : checkoutController.paymentMethodIndex == 1 ? 'wallet'
            : checkoutController.paymentMethodIndex == 2 ? 'digital_payment' 
            : checkoutController.paymentMethodIndex == 4 ? 'upi' : 'offline_payment',
        couponCode: Get.find<CouponController>().discount! > 0 ? Get.find<CouponController>().coupon!.code : null,
        restaurantId: checkoutController.restaurant!.id,
        address: finalAddress!.address ?? '', 
        latitude: finalAddress.latitude ?? '0.0', 
        longitude: finalAddress.longitude ?? '0.0', 
        addressType: finalAddress.addressType ?? 'others',
        contactPersonName: finalAddress.contactPersonName ?? '${Get.find<ProfileController>().userInfoModel!.fName} '
            '${Get.find<ProfileController>().userInfoModel!.lName}',
        contactPersonNumber: finalAddress.contactPersonNumber ?? Get.find<ProfileController>().userInfoModel!.phone ?? '',
        discountAmount: discount ?? 0, 
        taxAmount: tax ?? 0, 
        cutlery: Get.find<CartController>().addCutlery ? 1 : 0,
        road: finalAddress.road ?? '', 
        house: finalAddress.house ?? '', 
        floor: finalAddress.floor ?? '',
        dmTips: checkoutController.orderType == 'take_away' ? '' : checkoutController.tips.toString(),
        subscriptionOrder: checkoutController.subscriptionOrder ? '1' : '0',
        subscriptionType: checkoutController.subscriptionType ?? '', 
        subscriptionQuantity: subscriptionQty.toString(),
        subscriptionDays: days, 
        subscriptionStartAt: checkoutController.subscriptionOrder ? DateConverter.dateToDateAndTime(checkoutController.subscriptionRange!.start) : '',
        subscriptionEndAt: checkoutController.subscriptionOrder ? DateConverter.dateToDateAndTime(checkoutController.subscriptionRange!.end) : '',
        unavailableItemNote: Get.find<CartController>().notAvailableIndex != -1 ? Get.find<CartController>().notAvailableList[Get.find<CartController>().notAvailableIndex] : '',
        deliveryInstruction: checkoutController.selectedInstruction != -1 ? AppConstants.deliveryInstructionList[checkoutController.selectedInstruction] : '',
        partialPayment: checkoutController.isPartialPay ? 1 : 0,
        guestId: isGuestLogIn ? int.parse(Get.find<AuthController>().getGuestId()) : 0,
        isBuyNow: fromCart ? 0 : 1,
        guestEmail: isGuestLogIn ? guestEmailController.text : null,
        extraPackagingAmount: (checkoutController.restaurant?.isExtraPackagingActive ?? false) ? 
                            (checkoutController.restaurant?.extraPackagingAmount ?? 0) : 0,
        deliveryOption: deliveryOption ?? AppConstants.deliveryOptionPaid,
        timeSlotId: timeSlotId,
        transactionReference: checkoutController.upiTransactionReference,
      );
      
      print('DEBUG_ORDER: PlaceOrderBodyModel created successfully');
      print('DEBUG_ORDER: Payment method: ${placeOrderBody.paymentMethod}, Transaction reference: ${placeOrderBody.transactionReference}');
      
      if(checkoutController.paymentMethodIndex == 3) {
        print('DEBUG_ORDER: Navigating to offline payment screen');
        try {
          // Check if restaurant or zoneId is null to avoid null errors
          if (checkoutController.restaurant == null || checkoutController.restaurant!.zoneId == null) {
            print('DEBUG_ORDER: ERROR - Restaurant or zoneId is null in offline payment');
            showCustomSnackBar('Restaurant information is incomplete. Please try again.');
            return;
          }
          
          Get.toNamed(RouteHelper.getOfflinePaymentScreen(
            placeOrderBody: placeOrderBody, 
            zoneId: checkoutController.restaurant!.zoneId!, 
            total: total,
            maxCodOrderAmount: maxCodOrderAmount, 
            fromCart: fromCart, 
            isCodActive: isCashOnDeliveryActive,
            pricingView: PricingViewModel(
              subTotal: subTotal, 
              subscriptionQty: subscriptionQty, 
              discount: discount ?? 0, 
              taxIncluded: taxIncluded,
              tax: tax, 
              deliveryCharge: deliveryCharge ?? 0, 
              total: total, 
              taxPercent: taxPercent,
            ),
          ));
        } catch(e) {
          print('DEBUG_ORDER: ERROR in offline payment navigation: $e');
          showCustomSnackBar('Something went wrong with the payment process. Please try again.');
        }
      } else {
        print('DEBUG_ORDER: Placing order through checkout controller');
        try {
          // Log every parameter to identify the null value
          print('DEBUG_ORDER: PARAMETER CHECK:');
          print('DEBUG_ORDER: PlaceOrderBody: ${placeOrderBody != null ? 'Not null' : 'NULL'}');
          print('DEBUG_ORDER: Restaurant: ${checkoutController.restaurant != null ? 'Not null' : 'NULL'}');
          print('DEBUG_ORDER: Restaurant ID: ${checkoutController.restaurant?.id}');
          print('DEBUG_ORDER: Restaurant zoneId: ${checkoutController.restaurant?.zoneId}');
          print('DEBUG_ORDER: total: $total');
          print('DEBUG_ORDER: maxCodOrderAmount: $maxCodOrderAmount');
          print('DEBUG_ORDER: fromCart: $fromCart');
          print('DEBUG_ORDER: isCashOnDeliveryActive: $isCashOnDeliveryActive');
          
          checkoutController.placeOrder(placeOrderBody, checkoutController.restaurant!.zoneId!, total, maxCodOrderAmount, fromCart, isCashOnDeliveryActive);
        } catch(e, stackTrace) {
          print('DEBUG_ORDER: EXACT NULL ERROR in placeOrder parameters: $e');
          print('DEBUG_ORDER: Full stack trace for null error: $stackTrace');
          rethrow; // Rethrow to be caught by the outer try-catch
        }
      }
    } catch (e, stackTrace) {
      print('DEBUG_ORDER: EXCEPTION when placing order: $e');
      print('DEBUG_ORDER: Stack trace: $stackTrace');
    }
  }

  bool _isDatePicked() {
    bool datePicked = false;
    for(DateTime? time in checkoutController.selectedDays) {
      if(time != null) {
        datePicked = true;
        break;
      }
    }
    return datePicked;
  }

  DateTime _processScheduleStartDate() {
    DateTime scheduleStartDate = DateTime.now();
    if(checkoutController.timeSlots != null && checkoutController.timeSlots!.isNotEmpty) {
      DateTime date = checkoutController.selectedDateSlot == 0 ? DateTime.now()
          : checkoutController.selectedDateSlot == 1 ? DateTime.now().add(const Duration(days: 1)) : checkoutController.selectedCustomDate?? DateTime.now();
      DateTime startTime = checkoutController.timeSlots![checkoutController.selectedTimeSlot!].startTime!;
      scheduleStartDate = DateTime(date.year, date.month, date.day, startTime.hour, startTime.minute+1);
    }
    return scheduleStartDate;
  }

  DateTime _processScheduleEndDate() {
    DateTime scheduleEndDate = DateTime.now();
    if(checkoutController.timeSlots != null && checkoutController.timeSlots!.isNotEmpty) {
      DateTime date = checkoutController.selectedDateSlot == 0 ? DateTime.now()
          : checkoutController.selectedDateSlot == 1 ? DateTime.now().add(const Duration(days: 1)) : checkoutController.selectedCustomDate?? DateTime.now();
      DateTime endTime = checkoutController.timeSlots![checkoutController.selectedTimeSlot!].endTime!;
      scheduleEndDate = DateTime(date.year, date.month, date.day, endTime.hour, endTime.minute+1);
    }
    return scheduleEndDate;
  }

  bool _checkAvailability(DateTime scheduleStartDate, DateTime scheduleEndDate) {
    bool isAvailable = true;
    if(checkoutController.timeSlots == null || checkoutController.timeSlots!.isEmpty) {
      isAvailable = false;
    } else {
      for (CartModel cart in cartList) {
        if (!DateConverter.isAvailable(
          cart.product!.availableTimeStarts, cart.product!.availableTimeEnds,
          time: checkoutController.restaurant!.scheduleOrder! ? scheduleStartDate : null,
        ) && !DateConverter.isAvailable(
          cart.product!.availableTimeStarts, cart.product!.availableTimeEnds,
          time: checkoutController.restaurant!.scheduleOrder! ? scheduleEndDate : null,
        )) {
          isAvailable = false;
          break;
        }
      }
    }
    return isAvailable;
  }

  bool _showsWarningMessage(BuildContext context, bool isGuestLogIn, bool datePicked, bool isAvailable) {
    if(isGuestLogIn && checkoutController.guestAddress == null && checkoutController.orderType != 'take_away'){
      showCustomSnackBar('please_setup_your_delivery_address_first'.tr);
      return true;
    } else if(isGuestLogIn && checkoutController.orderType == 'take_away' && guestNameTextEditingController.text.isEmpty){
      showCustomSnackBar('please_enter_contact_person_name'.tr);
      return true;
    } else if(isGuestLogIn && checkoutController.orderType == 'take_away' && guestNumberTextEditingController.text.isEmpty){
      showCustomSnackBar('please_enter_contact_person_number'.tr);
      return true;
    } else if(!isCashOnDeliveryActive && !isDigitalPaymentActive && !isWalletActive) {
      showCustomSnackBar('no_payment_method_is_enabled'.tr);
      return true;
    } else if(checkoutController.orderType == 'delivery' && 
             checkoutController.deliveryOption == AppConstants.deliveryOptionFree && 
             checkoutController.selectedTimeSlotId == null) {
      print('DEBUG_ORDER: ERROR - Free delivery requires a time slot selection but none was selected');
      print('DEBUG_ORDER: Free delivery data - deliveryOption: ${checkoutController.deliveryOption}, timeSlotId: ${checkoutController.selectedTimeSlotId}');
      showCustomSnackBar('please_select_a_time_slot'.tr);
      return true;
    } else if(checkoutController.orderType == 'delivery' && checkoutController.deliveryOption == null) {
      print('DEBUG_ORDER: ERROR - Delivery option is null for delivery order');
      showCustomSnackBar('please_select_a_delivery_option'.tr);
      return true;
    } else if(!Get.find<SplashController>().configModel!.instantOrder! && !checkoutController.restaurant!.instantOrder! && checkoutController.restaurant!.scheduleOrder! && (checkoutController.preferableTime.isEmpty || checkoutController.preferableTime == 'Not Available')) {
      showCustomSnackBar('please_select_order_preference_time'.tr);
      return true;
    } else if(checkoutController.paymentMethodIndex == -1) {
      if(ResponsiveHelper.isDesktop(context)){
        Get.dialog(Dialog(backgroundColor: Colors.transparent, child: PaymentMethodBottomSheet(
          isCashOnDeliveryActive: isCashOnDeliveryActive, isDigitalPaymentActive: isDigitalPaymentActive,
          isWalletActive: isWalletActive, totalPrice: total, isOfflinePaymentActive: isOfflinePaymentActive,
        )));
      }else{
        showModalBottomSheet(
          context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
          builder: (con) => PaymentMethodBottomSheet(
            isCashOnDeliveryActive: isCashOnDeliveryActive, isDigitalPaymentActive: isDigitalPaymentActive,
            isWalletActive: isWalletActive, totalPrice: total, isOfflinePaymentActive: isOfflinePaymentActive,
          ),
        );
      }
      return true;
    }else if(orderAmount < checkoutController.restaurant!.minimumOrder!) {
      showCustomSnackBar('${'minimum_order_amount_is'.tr} ${checkoutController.restaurant!.minimumOrder}');
      return true;
    }else if(checkoutController.subscriptionOrder && checkoutController.subscriptionRange == null) {
      showCustomSnackBar('select_a_date_range_for_subscription'.tr);
      return true;
    }else if(checkoutController.subscriptionOrder && !datePicked && checkoutController.subscriptionType == 'daily') {
      showCustomSnackBar('choose_time'.tr);
      return true;
    }else if(checkoutController.subscriptionOrder && !datePicked) {
      showCustomSnackBar('select_at_least_one_day_for_subscription'.tr);
      return true;
    }else if((checkoutController.selectedDateSlot == 0 && todayClosed) || (checkoutController.selectedDateSlot == 1 && tomorrowClosed) || (checkoutController.selectedDateSlot == 2 && checkoutController.customDateRestaurantClose)) {
      showCustomSnackBar('restaurant_is_closed'.tr);
      return true;
    }else if(checkoutController.paymentMethodIndex == 0 && Get.find<SplashController>().configModel!.cashOnDelivery! && maxCodOrderAmount != null && (total > maxCodOrderAmount!)){
      showCustomSnackBar('${'you_cant_order_more_then'.tr} ${PriceConverter.convertPrice(maxCodOrderAmount)} ${'in_cash_on_delivery'.tr}');
      return true;
    } else if (checkoutController.timeSlots == null || checkoutController.timeSlots!.isEmpty) {
      if(checkoutController.restaurant!.scheduleOrder! && !checkoutController.subscriptionOrder) {
        showCustomSnackBar('select_a_time'.tr);
      }else {
        showCustomSnackBar('restaurant_is_closed'.tr);
      }
      return true;
    }else if (!isAvailable && !checkoutController.subscriptionOrder) {
      showCustomSnackBar('one_or_more_products_are_not_available_for_this_selected_time'.tr);
      return true;
    } else if (checkoutController.orderType != 'take_away' && checkoutController.distance == -1 && deliveryCharge == -1) {
      showCustomSnackBar('delivery_fee_not_set_yet'.tr);
      return true;
    } else if(checkoutController.paymentMethodIndex == 1 && Get.find<ProfileController>().userInfoModel
        != null && Get.find<ProfileController>().userInfoModel!.walletBalance! < total) {
      showCustomSnackBar('you_do_not_have_sufficient_balance_in_wallet'.tr);
      return true;
    } else {
      return false;
    }
  }

  AddressModel? _processFinalAddress(bool isGuestLogIn) {
    AddressModel? finalAddress = isGuestLogIn ? checkoutController.guestAddress : checkoutController.address[checkoutController.addressIndex];

    if(isGuestLogIn && checkoutController.orderType == 'take_away') {
      String number = checkoutController.countryDialCode! + guestNumberTextEditingController.text;
      finalAddress = AddressModel(contactPersonName: guestNameTextEditingController.text, contactPersonNumber: number,
        address: AddressHelper.getAddressFromSharedPref()!.address!, latitude: AddressHelper.getAddressFromSharedPref()!.latitude,
        longitude: AddressHelper.getAddressFromSharedPref()!.longitude, zoneId: AddressHelper.getAddressFromSharedPref()!.zoneId,
        email: guestEmailController.text,
      );
    }

    if(!isGuestLogIn && finalAddress!.contactPersonNumber == 'null'){
      finalAddress.contactPersonNumber = Get.find<ProfileController>().userInfoModel!.phone;
    }
    return finalAddress;
  }

  List<place_order_model.OnlineCart> _generateOnlineCartList() {
    List<place_order_model.OnlineCart> carts = [];
    for (int index = 0; index < cartList.length; index++) {
      CartModel cart = cartList[index];
      List<int?> addOnIdList = [];
      List<int?> addOnQtyList = [];
      List<place_order_model.OrderVariation> variations = [];
      List<int?> optionIds = [];
      for (var addOn in cart.addOnIds!) {
        addOnIdList.add(addOn.id);
        addOnQtyList.add(addOn.quantity);
      }
      if(cart.product!.variations != null){
        for(int i=0; i<cart.product!.variations!.length; i++) {
          if(cart.variations![i].contains(true)) {
            variations.add(place_order_model.OrderVariation(name: cart.product!.variations![i].name, values: place_order_model.OrderVariationValue(label: [])));
            for(int j=0; j<cart.product!.variations![i].variationValues!.length; j++) {
              if(cart.variations![i][j]!) {
                variations[variations.length-1].values!.label!.add(cart.product!.variations![i].variationValues![j].level);
                if(cart.product!.variations![i].variationValues![j].optionId != null) {
                  optionIds.add(cart.product!.variations![i].variationValues![j].optionId);
                }
              }
            }
          }
        }
      }
      
      // Create tax details map if product has taxes
      Map<String, place_order_model.TaxDetail>? taxDetails;
      if (cart.product!.hasProductTax == 1 && cart.product!.taxType == 'percent') {
        taxDetails = {};
        
        // Add CGST if available
        if (cart.product!.cgst != null && cart.product!.cgst! > 0) {
          double cgstRate = cart.product!.cgst!;
          double discountedBasePrice = cart.product!.price!;
          
          // Apply product discount
          double? discount = cart.product!.restaurantDiscount == 0 ? cart.product!.discount : cart.product!.restaurantDiscount;
          String? discountType = cart.product!.restaurantDiscount == 0 ? cart.product!.discountType : 'percent';
          
          if (discount != null && discount > 0) {
            if (discountType == 'percent') {
              discountedBasePrice -= (discountedBasePrice * (discount / 100));
            } else if (discountType == 'amount') {
              discountedBasePrice -= discount;
            }
          }
          
          // Ensure price doesn't go below zero
          discountedBasePrice = discountedBasePrice < 0 ? 0 : discountedBasePrice;
          
          // Calculate CGST amount
          double cgstAmount = discountedBasePrice * (cgstRate / 100) * cart.quantity!;
          
          taxDetails['cgst'] = place_order_model.TaxDetail(
            rate: cgstRate,
            amount: cgstAmount,
          );
        }
        
        // Add SGST if available
        if (cart.product!.sgst != null && cart.product!.sgst! > 0) {
          double sgstRate = cart.product!.sgst!;
          double discountedBasePrice = cart.product!.price!;
          
          // Apply product discount
          double? discount = cart.product!.restaurantDiscount == 0 ? cart.product!.discount : cart.product!.restaurantDiscount;
          String? discountType = cart.product!.restaurantDiscount == 0 ? cart.product!.discountType : 'percent';
          
          if (discount != null && discount > 0) {
            if (discountType == 'percent') {
              discountedBasePrice -= (discountedBasePrice * (discount / 100));
            } else if (discountType == 'amount') {
              discountedBasePrice -= discount;
            }
          }
          
          // Ensure price doesn't go below zero
          discountedBasePrice = discountedBasePrice < 0 ? 0 : discountedBasePrice;
          
          // Calculate SGST amount
          double sgstAmount = discountedBasePrice * (sgstRate / 100) * cart.quantity!;
          
          taxDetails['sgst'] = place_order_model.TaxDetail(
            rate: sgstRate,
            amount: sgstAmount,
          );
        }
        
        // Add IGST if available
        if (cart.product!.igst != null && cart.product!.igst! > 0) {
          double igstRate = cart.product!.igst!;
          double discountedBasePrice = cart.product!.price!;
          
          // Apply product discount
          double? discount = cart.product!.restaurantDiscount == 0 ? cart.product!.discount : cart.product!.restaurantDiscount;
          String? discountType = cart.product!.restaurantDiscount == 0 ? cart.product!.discountType : 'percent';
          
          if (discount != null && discount > 0) {
            if (discountType == 'percent') {
              discountedBasePrice -= (discountedBasePrice * (discount / 100));
            } else if (discountType == 'amount') {
              discountedBasePrice -= discount;
            }
          }
          
          // Ensure price doesn't go below zero
          discountedBasePrice = discountedBasePrice < 0 ? 0 : discountedBasePrice;
          
          // Calculate IGST amount
          double igstAmount = discountedBasePrice * (igstRate / 100) * cart.quantity!;
          
          taxDetails['igst'] = place_order_model.TaxDetail(
            rate: igstRate,
            amount: igstAmount,
          );
        }
      }
      
      carts.add(place_order_model.OnlineCart(
        cart.id, cart.product!.id, cart.isCampaign! ? cart.product!.id : null,
        cart.discountedPrice.toString(), variations,
        cart.quantity, addOnIdList, cart.addOns, addOnQtyList, 'Food', 
        variationOptionIds: optionIds, 
        itemType: !fromCart ? "AppModelsItemCampaign" : null,
        taxDetails: taxDetails,
      ));
    }
    return carts;
  }

  List<place_order_model.SubscriptionDays> _generateSubscriptionDays() {
    List<place_order_model.SubscriptionDays> days = [];
    for(int index=0; index<checkoutController.selectedDays.length; index++) {
      if(checkoutController.selectedDays[index] != null) {
        days.add(place_order_model.SubscriptionDays(
          day: checkoutController.subscriptionType == 'weekly' ? (index == 6 ? 0 : (index + 1)).toString()
              : checkoutController.subscriptionType == 'monthly' ? (index + 1).toString() : index.toString(),
          time: DateConverter.dateToTime(checkoutController.selectedDays[index]!),
        ));
      }
    }
    return days;
  }

}
