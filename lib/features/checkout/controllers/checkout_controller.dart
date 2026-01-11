import 'package:country_code_picker/country_code_picker.dart';
import 'package:stackfood_multivendor/common/models/restaurant_model.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';
import 'package:stackfood_multivendor/features/home/screens/home_screen.dart';
import 'package:stackfood_multivendor/features/order/domain/models/order_model.dart';
import 'package:stackfood_multivendor/features/address/controllers/address_controller.dart';
import 'package:stackfood_multivendor/features/address/domain/models/address_model.dart';
import 'package:stackfood_multivendor/features/address/domain/services/address_service_interface.dart';
import 'package:stackfood_multivendor/features/address/widgets/address_card_widget.dart';
import 'package:stackfood_multivendor/features/auth/controllers/auth_controller.dart';
import 'package:stackfood_multivendor/features/cart/controllers/cart_controller.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/delivery_time_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/offline_method_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/place_order_body_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/timeslote_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/services/checkout_service_interface.dart';
import 'package:stackfood_multivendor/features/checkout/widgets/order_successfull_dialog_widget.dart';
import 'package:stackfood_multivendor/features/checkout/widgets/partial_pay_dialog.dart';
import 'package:stackfood_multivendor/features/coupon/controllers/coupon_controller.dart';
import 'package:stackfood_multivendor/features/language/controllers/localization_controller.dart';
import 'package:stackfood_multivendor/features/loyalty/controllers/loyalty_controller.dart';
import 'package:stackfood_multivendor/features/profile/controllers/profile_controller.dart';
import 'package:stackfood_multivendor/features/restaurant/controllers/restaurant_controller.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/helper/address_helper.dart';
import 'package:stackfood_multivendor/helper/date_converter.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_dropdown_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:universal_html/html.dart' as html;
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:async/async.dart';

import '../../splash/domain/models/config_model.dart';
import '../../checkout/domain/models/upi_payment_method_model.dart';

class CheckoutController extends GetxController implements GetxService {
  final CheckoutServiceInterface checkoutServiceInterface;
  final AddressServiceInterface addressServiceInterface;
  
  ConfigModel? _configModel;
  bool? _partialPayment;
  
  CheckoutController({required this.checkoutServiceInterface, required this.addressServiceInterface}) {
    _configModel = Get.find<SplashController>().configModel;
    
    // Safely initialize deliveryOption
    if (_deliveryOption == null) {
      print('DEBUG_ORDER_CONTROLLER: Initializing delivery option to PAID in controller constructor');
      _deliveryOption = AppConstants.deliveryOptionPaid;
    }
    
    // Safely initialize partialPayment with proper null handling
    _partialPayment = Get.find<SplashController>().configModel?.partialPaymentStatus == 1;
  }

  List<DropdownItem<int>> _addressList = [];
  List<DropdownItem<int>> get addressList => _addressList;

  List<AddressModel> _address = [];
  List<AddressModel> get address => _address;

  Restaurant? _restaurant;
  Restaurant? get restaurant => _restaurant;

  String _preferableTime = '';
  String get preferableTime => _preferableTime;

  List<OfflineMethodModel>? _offlineMethodList;
  List<OfflineMethodModel>? get offlineMethodList => _offlineMethodList;

  int _selectedOfflineBankIndex = 0;
  int get selectedOfflineBankIndex => _selectedOfflineBankIndex;

  bool _isPartialPay = false;
  bool get isPartialPay => _isPartialPay;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isDistanceLoading = false;
  bool get isDistanceLoading => _isDistanceLoading;

  int _selectedTips = 0;
  int get selectedTips => _selectedTips;

  double _tips = 0.0;
  double get tips => _tips;

  final TextEditingController couponController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController tipController = TextEditingController(text: '0');
  final TextEditingController streetNumberController = TextEditingController();
  final TextEditingController houseController = TextEditingController();
  final TextEditingController floorController = TextEditingController();
  final FocusNode streetNode = FocusNode();
  final FocusNode houseNode = FocusNode();
  final FocusNode floorNode = FocusNode();

  bool _customDateRestaurantClose = false;
  bool get customDateRestaurantClose => _customDateRestaurantClose;

  DateTime? _selectedCustomDate;
  DateTime? get selectedCustomDate => _selectedCustomDate;

  int? _mostDmTipAmount;
  int? get mostDmTipAmount => _mostDmTipAmount;

  String _orderType = 'delivery';
  String get orderType => _orderType;

  bool _subscriptionOrder = false;
  bool get subscriptionOrder => _subscriptionOrder;

  DateTimeRange? _subscriptionRange;
  DateTimeRange? get subscriptionRange => _subscriptionRange;

  String? _subscriptionType = 'daily';
  String? get subscriptionType => _subscriptionType;

  int _subscriptionTypeIndex = 0;
  int get subscriptionTypeIndex => _subscriptionTypeIndex;

  List<DateTime?> _selectedDays = [null];
  List<DateTime?> get selectedDays => _selectedDays;

  double? _distance;
  double? get distance => _distance;

  double? _extraCharge;
  double? get extraCharge => _extraCharge;

  double _viewTotalPrice = 0;
  double? get viewTotalPrice => _viewTotalPrice;

  int _paymentMethodIndex = -1;
  int get paymentMethodIndex => _paymentMethodIndex;

  List<TextEditingController> informationControllerList = [];
  // List<TextEditingController> get informationControllerList => _informationControllerList;

  List<FocusNode> informationFocusList = [];
  // List<FocusNode> get informationFocusList => _informationFocusList;

  List<TimeSlotModel>? _timeSlots;
  List<TimeSlotModel>? get timeSlots => _timeSlots;

  List<TimeSlotModel>? _allTimeSlots;
  List<TimeSlotModel>? get allTimeSlots => _allTimeSlots;

  List<int>? _slotIndexList;
  List<int>? get slotIndexList => _slotIndexList;

  int _selectedDateSlot = 0;
  int get selectedDateSlot => _selectedDateSlot;

  int? _selectedTimeSlot = 0;
  int? get selectedTimeSlot => _selectedTimeSlot;

  AddressModel? _guestAddress;
  AddressModel? get guestAddress => _guestAddress;

  int _addressIndex = 0;
  int get addressIndex => _addressIndex;

  bool _isDmTipSave = false;
  bool get isDmTipSave => _isDmTipSave;

  String? _digitalPaymentName;
  String? get digitalPaymentName => _digitalPaymentName;

  String? countryDialCode = Get.find<AuthController>().getUserCountryCode().isNotEmpty ? Get.find<AuthController>().getUserCountryCode()
      : CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode ?? Get.find<LocalizationController>().locale.countryCode;

  int _selectedInstruction = -1;
  int get selectedInstruction => _selectedInstruction;

  bool _canShowTimeSlot = false;
  bool get canShowTimeSlot => _canShowTimeSlot;

  bool _canShowTipsField = false;
  bool get canShowTipsField => _canShowTipsField;

  bool _isExpanded = false;
  bool get isExpanded => _isExpanded;

  bool _isLoadingUpdate = false;
  bool get isLoadingUpdate => _isLoadingUpdate;

  String _deliveryOption = AppConstants.deliveryOptionPaid;
  String get deliveryOption => _deliveryOption;

  bool _isLoadingTimeSlots = false;
  bool get isLoadingTimeSlots => _isLoadingTimeSlots;

  DeliveryTimeModel? _deliveryTimeModel;
  DeliveryTimeModel? get deliveryTimeModel => _deliveryTimeModel;

  List<TimeSlot>? _availableTimeSlots;
  List<TimeSlot>? get availableTimeSlots => _availableTimeSlots;

  int? _selectedTimeSlotId;
  int? get selectedTimeSlotId => _selectedTimeSlotId;

  UpiPaymentResponse? _upiPaymentResponse;
  UpiPaymentResponse? get upiPaymentResponse => _upiPaymentResponse;
  
  UpiPaymentMethodModel? _selectedUpiMethod;
  UpiPaymentMethodModel? get selectedUpiMethod => _selectedUpiMethod;
  
  bool _isUpiPaymentActive = false;
  bool get isUpiPaymentActive => _isUpiPaymentActive;

  String? _upiTransactionReference;
  String? get upiTransactionReference => _upiTransactionReference;
  set upiTransactionReference(String? value) {
    _upiTransactionReference = value;
    update();
  }

  void showTipsField(){
    _canShowTipsField = !_canShowTipsField;
    update();
  }

  void showHideTimeSlot(){
    _canShowTimeSlot = !_canShowTimeSlot;
    update();
  }

  void setDeliveryOption(String option) {
    _deliveryOption = option;
    if (option == AppConstants.deliveryOptionFree) {
      _tips = 0.0;
      tipController.text = '0';
    }
    
    // Try to get delivery time estimation
    if (_restaurant != null && AddressHelper.getAddressFromSharedPref() != null) {
      if (option == AppConstants.deliveryOptionPaid && _distance == null) {
        // Calculate distance first if it's not available
        _isDistanceLoading = true;
        update();
        
        double restaurantLat = double.parse(_restaurant!.latitude!);
        double restaurantLng = double.parse(_restaurant!.longitude!);
        double userLat = double.parse(AddressHelper.getAddressFromSharedPref()!.latitude!);
        double userLng = double.parse(AddressHelper.getAddressFromSharedPref()!.longitude!);
        
        getDistanceInKM(
          LatLng(restaurantLat, restaurantLng),
          LatLng(userLat, userLng)
        ).then((distance) {
          if (distance != null) {
            getDeliveryTimeEstimation(
              _restaurant!.id!,
              userLat,
              userLng,
              deliveryOption: option,
              distance: distance,
            );
          }
        });
      } else {
        getDeliveryTimeEstimation(
          _restaurant!.id!,
          double.parse(AddressHelper.getAddressFromSharedPref()!.latitude!),
          double.parse(AddressHelper.getAddressFromSharedPref()!.longitude!),
          deliveryOption: option,
          distance: _distance,
        );
      }
    }
    
    update();
  }

  void setSelectedTimeSlotId(int? id) {
    _selectedTimeSlotId = id;
    update();
  }

  Future<DeliveryTimeModel?> getDeliveryTimeEstimation(int restaurantId, double latitude, double longitude, {String? deliveryOption, double? distance}) async {
    _isLoading = true;
    update();
    try {
      DeliveryTimeModel? deliveryTimeModel = await checkoutServiceInterface.getDeliveryTimeEstimation(
        restaurantId, 
        latitude, 
        longitude, 
        deliveryOption: deliveryOption, 
        distance: distance
      );
      _deliveryTimeModel = deliveryTimeModel;
      if (deliveryTimeModel == null) {
        print("Warning: Delivery time estimation returned null");
      } else {
        print("Delivery time estimation successful: ${deliveryTimeModel.toJson()}");
      }
      _isLoading = false;
      update();
      return deliveryTimeModel;
    } catch (e) {
      print("Error in getDeliveryTimeEstimation: $e");
      _isLoading = false;
      update();
      return null;
    }
  }

  Future<List<TimeSlot>?> getAvailableTimeSlots(int zoneId, String date) async {
    _isLoadingTimeSlots = true;
    update();
    // Ensure the date is in the correct format (YYYY-MM-DD)
    if (date.contains(" ") || date.contains(":")) {
      date = DateConverter.dateToDateOnly(DateTime.parse(date));
    }
    
    List<TimeSlot>? timeSlots = await checkoutServiceInterface.getAvailableTimeSlots(zoneId, date);
    _availableTimeSlots = timeSlots;
    _isLoadingTimeSlots = false;
    update();
    return timeSlots;
  }

  void setInstruction(int index, {bool willUpdate = true}){
    _selectedInstruction = checkoutServiceInterface.selectInstruction(index, _selectedInstruction);
    if(willUpdate) {
      update();
    }
  }

  void setAddressIndex(int index, {bool canUpdate = true} ) {
    _addressIndex = index;
    if(canUpdate) {
      update();
    }
  }

  void setDateCloseRestaurant(bool status) {
    _customDateRestaurantClose = status;
    update();
  }

  void changeDigitalPaymentName(String name){
    _digitalPaymentName = name;
    update();
  }

  void _setGuestAddress(AddressModel? address) {
    _guestAddress = address;
    update();
  }

  Future<bool> saveOfflineInfo(String data) async {
    _isLoading = true;
    update();
    bool success = await checkoutServiceInterface.saveOfflineInfo(data);
    if (success) {
      _isLoading = false;
      _guestAddress = null;
    }
    update();
    return success;
  }

  void setGuestAddress(AddressModel? address) {
    _guestAddress = address;
    update();
  }

  void expandedUpdate(bool status){
    _isExpanded = status;
    update();
  }

  void setPaymentMethod(int index, {bool willUpdate = true}) {
    _paymentMethodIndex = index;
    
    // Handle setting digital payment name for UPI payments
    if (index == 4) {
      _digitalPaymentName = 'upi';
      print('DEBUG_PAYMENT: Setting digital payment name to upi');
    } else {
      // Reset digital payment name for other methods if needed
      if (_digitalPaymentName == 'upi_payment' || _digitalPaymentName == 'upi') {
        _digitalPaymentName = null;
        print('DEBUG_PAYMENT: Clearing digital payment name');
      }
    }
    
    if(willUpdate) {
      update();
    }
  }

  void selectOfflineBank(int index){
    _selectedOfflineBankIndex = index;
    update();
  }

  void changesMethod() {
    List<MethodInformations>? methodInformation = offlineMethodList![selectedOfflineBankIndex].methodInformations!;

    informationControllerList = checkoutServiceInterface.generateTextControllerList(methodInformation);
    informationFocusList = checkoutServiceInterface.generateFocusList(methodInformation);

    update();
  }

  Future<double?> getExtraCharge(double? distance) async {
    _extraCharge = await checkoutServiceInterface.getExtraCharge(distance);
    return _extraCharge;
  }

  void setTotalAmount(double amount){
    _viewTotalPrice = amount;
  }

  Future<void> setRestaurantDetails({int? restaurantId}) async {
    if(Get.find<RestaurantController>().restaurant == null) {
      await Get.find<RestaurantController>().getRestaurantDetails(Restaurant(id: restaurantId));
    }
    _restaurant = Get.find<RestaurantController>().restaurant;
    Future.delayed(const Duration(milliseconds: 600), () => update());
  }

  Future<void> initCheckoutData(int? restaurantID) async {
    Get.find<CouponController>().removeCouponData(false);
    clearPrevData();
    await Get.find<RestaurantController>().getRestaurantDetails(Restaurant(id: restaurantID));
    initializeTimeSlot(Get.find<RestaurantController>().restaurant!);
    insertAddresses(Get.context!, null);
    await getUpiPaymentMethods(); // Fetch UPI payment methods
    
    // Initialize delivery options
    if (Get.find<RestaurantController>().restaurant != null) {
      _restaurant = Get.find<RestaurantController>().restaurant;
      
      // Calculate distance first
      if (AddressHelper.getAddressFromSharedPref() != null) {
        double restaurantLat = double.parse(_restaurant!.latitude!);
        double restaurantLng = double.parse(_restaurant!.longitude!);
        double userLat = double.parse(AddressHelper.getAddressFromSharedPref()!.latitude!);
        double userLng = double.parse(AddressHelper.getAddressFromSharedPref()!.longitude!);
        
        _isDistanceLoading = true;
        update();
        
        getDistanceInKM(
          LatLng(restaurantLat, restaurantLng),
          LatLng(userLat, userLng)
        ).then((distance) {
          if (distance != null) {
            setDeliveryOption(AppConstants.deliveryOptionPaid);
          }
        });
      } else {
        setDeliveryOption(AppConstants.deliveryOptionPaid);
      }
    }

    if (_orderType == 'delivery' && _deliveryOption == null) {
      print('DEBUG_ORDER_CONTROLLER: Setting default delivery option to PAID during initialization');
      _deliveryOption = AppConstants.deliveryOptionPaid;
    }
  }

  bool isRestaurantClosed(DateTime dateTime, bool active, List<Schedules>? schedules, {int? customDateDuration}) {
    return Get.find<RestaurantController>().isRestaurantClosed(dateTime, active, schedules);
  }

  Future<void> getDmTipMostTapped() async {
    _mostDmTipAmount = await checkoutServiceInterface.getDmTipMostTapped();
    update();
  }

  void setPreferenceTimeForView(String time, bool instanceOrder, {bool isUpdate = true}){
    _preferableTime = checkoutServiceInterface.setPreferenceTimeForView(time, instanceOrder);
    if(isUpdate) {
      update();
    }
  }

  void setCustomDate(DateTime? date, bool instanceOrder, {bool canUpdate = true}) {
    _selectedCustomDate = date;
    // _selectedTimeSlot = checkoutServiceInterface.selectTimeSlot(instanceOrder);

    if(canUpdate) {
      update();
    }
  }

  Future<void> getOfflineMethodList() async {
    _offlineMethodList = await checkoutServiceInterface.getOfflineMethodList();
    update();
  }

  void changePartialPayment({bool isUpdate = true}){
    _isPartialPay = !_isPartialPay;
    if(isUpdate) {
      update();
    }
  }

  void stopLoader({bool isUpdate = true}) {
    _isLoading = false;
    if(isUpdate) {
      update();
    }
  }

  void updateTimeSlot(int? index, bool instanceOrder, {bool notify = true}) {
    if(!instanceOrder) {
      if(index == 0) {
        if(notify) {
          showCustomSnackBar('instance_order_is_not_active'.tr);
        }
      } else {
        _selectedTimeSlot = index;
      }
    } else {
      _selectedTimeSlot = index;
    }
    if(notify) {
      update();
    }
  }

  void updateTips(int index, {bool notify = true}) {
    _selectedTips = index;
    _tips = checkoutServiceInterface.updateTips(index, _selectedTips);

    if(notify) {
      update();
    }
  }

  Future<void> addTips(double tips, {bool notify = true}) async {
    _tips = tips;
    if(notify) {
      update();
    }
  }

  void setOrderType(String type, {bool notify = true}) {
    _orderType = type;
    
    // Initialize delivery option with default value when order type is delivery
    if (type == 'delivery' && _deliveryOption == null) {
      print('DEBUG_ORDER_CONTROLLER: Setting default delivery option to PAID since it was null');
      _deliveryOption = AppConstants.deliveryOptionPaid;
    }
    
    if(notify) {
      update();
    }
  }

  void setSubscription(bool isSubscribed) {
    _subscriptionOrder = isSubscribed;
    _orderType = 'delivery';
    update();
  }

  void setSubscriptionRange(DateTimeRange range) {
    _subscriptionRange = range;
    update();
  }

  void setSubscriptionType(String? type, int index) {
    _subscriptionType = type;
    _selectedDays = [];
    for(int index=0; index < (type == 'weekly' ? 7 : type == 'monthly' ? 31 : 1); index++) {
      _selectedDays.add(null);
    }
    _subscriptionTypeIndex = index;
    update();
  }

  void addDay(int index, TimeOfDay? time) {
    if(time != null) {
      _selectedDays[index] = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, time.hour, time.minute);
    }else {
      _selectedDays[index] = null;
    }
    update();
  }

  Future<bool> checkBalanceStatus(double totalPrice, {double discount = 0, double extraCharge = 0}) async {
    totalPrice = (totalPrice - discount) + extraCharge;
    if(isPartialPay){
      changePartialPayment();
    }
    debugPrint('--total : $totalPrice , compare balance : ${Get.find<ProfileController>().userInfoModel!.walletBalance! < totalPrice}');
    if((Get.find<ProfileController>().userInfoModel!.walletBalance! < totalPrice) && (Get.find<ProfileController>().userInfoModel!.walletBalance! != 0.0)){
      Get.dialog(PartialPayDialog(isPartialPay: true, totalPrice: totalPrice), useSafeArea: false,);
    }else{
      Get.dialog(PartialPayDialog(isPartialPay: false, totalPrice: totalPrice), useSafeArea: false,);
    }

    update();
    return true;
  }

  void insertAddresses(BuildContext context, AddressModel? addressModel, {bool notify = false}) {
    _addressList = [];
    _address = [];

    _addressList.add(
        DropdownItem<int>(value: -1, child: SizedBox(
          width: context.width > Dimensions.webMaxWidth ? Dimensions.webMaxWidth-50 : context.width-50,
          child: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Row(children: [
              const Expanded(child: SizedBox()),
              Text(
                'add_new_address'.tr,
                style: robotoMedium.copyWith(color: Theme.of(context).primaryColor),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Icon(Icons.add_circle_outline_sharp, size: 20, color: Theme.of(context).primaryColor)
            ]),
          ),
        ))
    );

    _address.add(AddressHelper.getAddressFromSharedPref()!);
    _addressList.add(
        DropdownItem<int>(value: 0, child: SizedBox(
          width: context.width > Dimensions.webMaxWidth ? Dimensions.webMaxWidth-50 : context.width-50,
          child: AddressCardWidget(
            address: AddressHelper.getAddressFromSharedPref(),
            fromAddress: false, fromCheckout: true,
          ),
        ))
    );

    if(Get.find<RestaurantController>().restaurant != null) {
      if(Get.find<AddressController>().addressList != null) {
        int i = 0;
        for(int index=0; index<Get.find<AddressController>().addressList!.length; index++) {
          if(Get.find<AddressController>().addressList![index].zoneIds!.contains(Get.find<RestaurantController>().restaurant!.zoneId)) {

            _address.add(Get.find<AddressController>().addressList![index]);
            _addressList.add(DropdownItem<int>(value: i + 1, child: SizedBox(
              width: context.width > Dimensions.webMaxWidth ? Dimensions.webMaxWidth-50 : context.width-50,
              child: AddressCardWidget(
                address: Get.find<AddressController>().addressList![index],
                fromAddress: false, fromCheckout: true,
              ),
            )));
            i++;
          }
        }

      }

      if(addressModel != null) {
        _address.add(addressModel);
        _addressList.add(DropdownItem<int>(value: _address.length- 1, child: SizedBox(
          width: context.width > Dimensions.webMaxWidth ? Dimensions.webMaxWidth-50 : context.width-50,
          child: AddressCardWidget(
            address: addressModel,
            fromAddress: false, fromCheckout: true,
          ),
        )));
        setAddressIndex(_address.length- 1);
      }

      _addressList.add(
          DropdownItem<int>(value: -2, child: SizedBox(
            width: context.width > Dimensions.webMaxWidth ? Dimensions.webMaxWidth-50 : context.width-50,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              child: Row(children: [
                const Expanded(child: SizedBox()),

                Icon(Icons.my_location_sharp, size: 20, color: Theme.of(context).primaryColor),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                Text(
                  'use_my_current_location'.tr,
                  style: robotoMedium.copyWith(color: Theme.of(context).primaryColor),
                ),
                const Expanded(child: SizedBox()),

              ]),
            ),
          ))
      );
    }
    if(notify) {
      update();
    }
  }

  Future<void> initializeTimeSlot(Restaurant restaurant) async {
    _timeSlots = await checkoutServiceInterface.initializeTimeSlot(restaurant, Get.find<SplashController>().configModel!.scheduleOrderSlotDuration);
    _allTimeSlots = await checkoutServiceInterface.initializeTimeSlot(restaurant, Get.find<SplashController>().configModel!.scheduleOrderSlotDuration);

    _validateSlot(_allTimeSlots!, DateTime.now(), notify: false);
  }

  void updateDateSlot(DateTime date, bool instanceOrder) {
    if(!instanceOrder && _selectedTimeSlot == 0) {
      _selectedTimeSlot = 1;
    }
    if(_allTimeSlots != null) {
      _validateSlot(_allTimeSlots!, date);
    }
    update();
  }

  void updateDateSlotIndex(int index) {
    _selectedDateSlot = index;
    update();
  }

  void _validateSlot(List<TimeSlotModel> slots, DateTime date, {bool notify = true}) {
    _timeSlots = checkoutServiceInterface.validateTimeSlot(slots, date);
    _slotIndexList = checkoutServiceInterface.validateSlotIndexes(slots, date);

    if(notify) {
      update();
    }
  }

  Future<double?> getDistanceInKM(LatLng originLatLng, LatLng destinationLatLng, {bool isDuration = false, bool isRiding = false, bool fromDashboard = false}) async {
    _isDistanceLoading = true;
    update();
    _distance = await checkoutServiceInterface.getDistanceInKM(originLatLng, destinationLatLng, isDuration: isDuration);

    if(!fromDashboard) {
      await getExtraCharge(_distance);
    }
    _isDistanceLoading = false;
    update();
    return _distance;
  }

  Future<String> placeOrder(PlaceOrderBodyModel placeOrderBody, int? zoneID, double amount, double? maximumCodOrderAmount, bool fromCart,
      bool isCashOnDeliveryActive, {bool isOfflinePay = false}) async {
    try {
      print('DEBUG_ORDER_CONTROLLER: -------- PLACE ORDER START --------');
      print('DEBUG_ORDER_CONTROLLER: Payment method: ${placeOrderBody.paymentMethod}');
      print('DEBUG_ORDER_CONTROLLER: Delivery option: ${placeOrderBody.deliveryOption}');
      print('DEBUG_ORDER_CONTROLLER: Order type: ${placeOrderBody.orderType}');
      print('DEBUG_ORDER_CONTROLLER: Order amount: ${placeOrderBody.orderAmount}');
      print('DEBUG_ORDER_CONTROLLER: Transaction reference: ${placeOrderBody.transactionReference}');
      print('DEBUG_ORDER_CONTROLLER: Current UPI transaction reference: $_upiTransactionReference');
      print('DEBUG_ORDER_CONTROLLER: Digital payment name: $digitalPaymentName');
      print('DEBUG_ORDER_CONTROLLER: Payment method index: $paymentMethodIndex');
      
      // Ensure delivery option is set for delivery orders
      if (placeOrderBody.orderType == 'delivery' && (placeOrderBody.deliveryOption == null || placeOrderBody.deliveryOption!.isEmpty)) {
        print('DEBUG_ORDER_CONTROLLER: Setting default delivery option to paid');
        placeOrderBody.deliveryOption = AppConstants.deliveryOptionPaid;
      }
      
      // Make sure UPI payment is properly identified
      if (paymentMethodIndex == 4 || digitalPaymentName == 'upi') {
        print('DEBUG_ORDER_CONTROLLER: UPI payment detected, setting payment method to upi');
        placeOrderBody.paymentMethod = 'upi';
      }
      
      // If UPI payment and transaction reference exists, update the body
      if ((placeOrderBody.paymentMethod == 'upi' || placeOrderBody.paymentMethod == 'upi_payment' || 
          digitalPaymentName == 'upi') && _upiTransactionReference != null) {
        print('DEBUG_ORDER_CONTROLLER: Adding UPI transaction reference: $_upiTransactionReference');
        placeOrderBody.transactionReference = _upiTransactionReference;
        print('DEBUG_ORDER_CONTROLLER: UPI payment with transaction reference, treating as pre-paid');
      } else if (placeOrderBody.paymentMethod == 'upi' || placeOrderBody.paymentMethod == 'upi_payment') {
        print('DEBUG_ORDER_CONTROLLER: Warning - UPI payment without transaction reference');
      }
      
      // Convert to JSON to check for any serialization issues
      final jsonData = placeOrderBody.toJson();
      print('DEBUG_ORDER_CONTROLLER: Final order JSON data: $jsonData');
      
      _isLoading = true;
      update();
      String orderID = '';
      
      print('DEBUG_ORDER_CONTROLLER: Calling place order API...');
      Response response = await checkoutServiceInterface.placeOrder(placeOrderBody);
      print('DEBUG_ORDER_CONTROLLER: API response received: ${response.statusCode}');
      print('DEBUG_ORDER_CONTROLLER: Response body: ${response.body}');
      
      _isLoading = false;
      if (response.statusCode == 200) {
        String? message = response.body['message'];
        orderID = response.body['order_id'].toString();
        print('DEBUG_ORDER_CONTROLLER: Order placed successfully with ID: $orderID');
        print('DEBUG_ORDER_CONTROLLER: Success message: $message');

        // Skip notification request for UPI payments
        bool isUpiPayment = placeOrderBody.paymentMethod == 'upi' || 
                           digitalPaymentName == 'upi' || 
                           paymentMethodIndex == 4;
        
        if (!isUpiPayment) {
          print('DEBUG_ORDER_CONTROLLER: Sending notification request');
          Response notificationResponse = await checkoutServiceInterface.sendNotificationRequest(orderID, Get.find<AuthController>().isLoggedIn() ? null : Get.find<AuthController>().getGuestId());
          print('DEBUG_ORDER_CONTROLLER: Notification response: ${notificationResponse.statusCode}');
          print('DEBUG_ORDER_CONTROLLER: Notification body: ${notificationResponse.body}');
        
          // Always reload home data if notification request is successful
          if(notificationResponse.statusCode == 200) {
            await HomeScreen.loadData(true);
          }
        } else {
          print('DEBUG_ORDER_CONTROLLER: Skipping notification request for UPI payment');
          // Still reload home data for consistency
          await HomeScreen.loadData(true);
        }

        if(!isOfflinePay) {
          print('DEBUG_ORDER_CONTROLLER: Processing order success actions');
          // Handle successful order directly instead of using _callback
          if(fromCart) {
            Get.find<CartController>().clearCartList();
          }
          _setGuestAddress(null);
          stopLoader();
          if(paymentMethodIndex == 0 || paymentMethodIndex == 1 || (paymentMethodIndex == 4 && _upiTransactionReference != null) || 
          (digitalPaymentName == 'upi' && _upiTransactionReference != null)) {
            // Cash on Delivery, Wallet payment or UPI with transaction reference - go directly to success page
            double total = ((amount / 100) * Get.find<SplashController>().configModel!.loyaltyPointItemPurchasePoint!);
            Get.find<LoyaltyController>().saveEarningPoint(total.toStringAsFixed(0));
            print('DEBUG_ORDER_CONTROLLER: Navigating to success screen for COD/wallet/UPI payment');
            print('DEBUG_ORDER_CONTROLLER: UPI transaction reference check: ${_upiTransactionReference}');
            if(ResponsiveHelper.isDesktop(Get.context)) {
              Get.offNamed(RouteHelper.getInitialRoute());
              Future.delayed(const Duration(seconds: 2), () => Get.dialog(Center(child: SizedBox(height: 350, width: 500, child: OrderSuccessfulDialogWidget(orderID: orderID, contactNumber: placeOrderBody.contactPersonNumber)))));
            } else {
              Get.offNamed(RouteHelper.getOrderSuccessRoute(orderID, 'success', amount, placeOrderBody.contactPersonNumber));
            }
          } else if(digitalPaymentName == 'upi') {
            // UPI payment (with or without transaction reference) - handle in app
            double total = ((amount / 100) * Get.find<SplashController>().configModel!.loyaltyPointItemPurchasePoint!);
            Get.find<LoyaltyController>().saveEarningPoint(total.toStringAsFixed(0));
            print('DEBUG_ORDER_CONTROLLER: UPI payment detected - handling within app without redirection');
            if(ResponsiveHelper.isDesktop(Get.context)) {
              Get.offNamed(RouteHelper.getInitialRoute());
              Future.delayed(const Duration(seconds: 2), () => Get.dialog(Center(child: SizedBox(height: 350, width: 500, child: OrderSuccessfulDialogWidget(orderID: orderID, contactNumber: placeOrderBody.contactPersonNumber)))));
            } else {
              Get.offNamed(RouteHelper.getOrderSuccessRoute(orderID, 'success', amount, placeOrderBody.contactPersonNumber));
            }
          } else {
            // Other online payment methods - redirect to payment gateway
            print('DEBUG_ORDER_CONTROLLER: Navigating to payment screen for other payment methods');
            if(GetPlatform.isWeb) {
              // Skip redirection for UPI payments
              if(digitalPaymentName == 'upi') {
                print('DEBUG_ORDER_CONTROLLER: UPI payment on web - handling without redirection');
                Get.offNamed(RouteHelper.getOrderSuccessRoute(orderID, 'success', amount, placeOrderBody.contactPersonNumber));
                return orderID;
              }
              
              await Get.find<AuthController>().saveGuestNumber(placeOrderBody.contactPersonNumber ?? '');
              String? hostname = html.window.location.hostname;
              String protocol = html.window.location.protocol;
              String selectedUrl = '${AppConstants.baseUrl}/payment-mobile?order_id=$orderID&customer_id=${Get.find<ProfileController>().userInfoModel?.id ?? Get.find<AuthController>().getGuestId()}'
                  '&payment_method=$digitalPaymentName&payment_platform=web&&callback=$protocol//$hostname${RouteHelper.orderSuccess}?id=$orderID&amount=$amount&status=';
              print('DEBUG_ORDER_CONTROLLER: Redirecting to payment URL: $selectedUrl');
              // html.window.open(selectedUrl, "_self");
            } else {
              print('DEBUG_ORDER_CONTROLLER: Navigating to payment route in app');
              Get.offNamed(RouteHelper.getPaymentRoute(
                OrderModel(id: int.parse(orderID), userId: Get.find<ProfileController>().userInfoModel?.id ?? 0, orderAmount: amount, restaurant: Get.find<RestaurantController>().restaurant),
                digitalPaymentName, guestId: Get.find<AuthController>().getGuestId(), contactNumber: placeOrderBody.contactPersonNumber,
              ));
            }
          }
          clearPrevData();
          updateTips(0);
          Get.find<CouponController>().removeCouponData(false);
        } else {
          Get.find<CartController>().getCartDataOnline();
        }
        print('DEBUG_ORDER_CONTROLLER: -------- Order placed successfully $orderID ----------');
      } else {
        print('DEBUG_ORDER_CONTROLLER: Order placement failed: ${response.statusCode} - ${response.statusText}');
        print('DEBUG_ORDER_CONTROLLER: Error response body: ${response.body}');
        if(!isOfflinePay){
          // Handle failure directly instead of using _callback
          showCustomSnackBar(response.statusText);
        } else {
          showCustomSnackBar(response.statusText);
        }
      }
      print('DEBUG_ORDER_CONTROLLER: -------- PLACE ORDER END --------');
      update();
      return orderID;
    } catch (e, stackTrace) {
      print('DEBUG_ORDER_CONTROLLER: EXCEPTION in placeOrder: $e');
      print('DEBUG_ORDER_CONTROLLER: Stack trace: $stackTrace');
      _isLoading = false;
      update();
      
      if(!isOfflinePay){
        // Handle error directly instead of using _callback
        showCustomSnackBar(e.toString());
      } else {
        showCustomSnackBar(e.toString());
      }
      return '';
    }
  }

  void clearPrevData() {
    _addressIndex = 0;
    _paymentMethodIndex = -1;
    _selectedDateSlot = 0;
    _selectedTimeSlot = 0;
    _distance = null;
    _subscriptionOrder = false;
    _selectedDays = [null];
    _subscriptionType = 'daily';
    _subscriptionRange = null;
    _isDmTipSave = false;
  }

  void toggleDmTipSave() {
    _isDmTipSave = !_isDmTipSave;
    update();
  }

  Future<bool> updateOfflineInfo(String data) async {
    _isLoadingUpdate = true;
    update();
    bool success = await checkoutServiceInterface.updateOfflineInfo(data);
    if (success) {
      _isLoadingUpdate = false;
    }
    update();
    return success;
  }

  Future<void> getUpiPaymentMethods() async {
    try {
      _isLoading = true;
      update();
      
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/v1/config/qr-payment-method-list'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${Get.find<AuthController>().getUserToken()}'
        },
      );
      
      if (response.statusCode == 200) {
        _upiPaymentResponse = UpiPaymentResponse.fromJson(
          json.decode(response.body)
        );
        _isUpiPaymentActive = _upiPaymentResponse != null && 
                             _upiPaymentResponse!.success && 
                             _upiPaymentResponse!.methods.isNotEmpty;
      } else {
        _isUpiPaymentActive = false;
      }
      
      _isLoading = false;
      update();
    } catch (e) {
      _isUpiPaymentActive = false;
      _isLoading = false;
      update();
      print('Error fetching UPI payment methods: $e');
    }
  }
  
  void setSelectedUpiMethod(UpiPaymentMethodModel method) {
    _selectedUpiMethod = method;
    update();
  }
  
  Future<void> processUpiPayment(Map<String, String> paymentDetails, File paymentScreenshot, int methodId) async {
    try {
      _isLoading = true;
      update();
      
      print('DEBUG_UPI_PAYMENT: -------- UPI PAYMENT START --------');
      print('DEBUG_UPI_PAYMENT: Payment details: $paymentDetails');
      print('DEBUG_UPI_PAYMENT: Method ID: $methodId');
      
      // Check if running on Web
      if (kIsWeb) {
        print('DEBUG_UPI_PAYMENT: Running on Web platform - using different image handling approach');
        // For web, we need a different approach since File objects aren't supported
        // Show a message to the user about the limitation
        showCustomSnackBar('Image upload is not fully supported on web. Please use the mobile app for UPI payments with screenshots.', isError: true);
        _isLoading = false;
        update();
        return;
      }
      
      print('DEBUG_UPI_PAYMENT: Screenshot file path: ${paymentScreenshot.path}');
      
      // Create multipart request with the correct endpoint
      var request = http.MultipartRequest(
        'POST', 
        Uri.parse('${AppConstants.baseUrl}/api/v1/customer/order/payment-proof')
      );
      
      // Add headers
      request.headers.addAll({
        'Authorization': 'Bearer ${Get.find<AuthController>().getUserToken()}'
      });
      
      // Add payment details matching the cURL request
      request.fields['transaction_id'] = paymentDetails['transaction_id'] ?? '';
      request.fields['payer_name'] = paymentDetails['payer_name'] ?? '';
      request.fields['payment_date'] = DateConverter.dateToDateOnly(DateTime.now());
      request.fields['method_id'] = methodId.toString();
      
      // Print request details for debugging
      print('DEBUG_UPI_PAYMENT: Request URL: ${request.url}');
      print('DEBUG_UPI_PAYMENT: Request fields: ${request.fields}');
      print('DEBUG_UPI_PAYMENT: Request headers: ${request.headers}');
      
      // Add payment screenshot
      var stream = http.ByteStream(DelegatingStream.typed(paymentScreenshot.openRead()));
      var length = await paymentScreenshot.length();
      var multipartFile = http.MultipartFile(
        'payment_screenshot', 
        stream, 
        length,
        filename: basename(paymentScreenshot.path)
      );
      request.files.add(multipartFile);
      print('DEBUG_UPI_PAYMENT: Added screenshot file: ${multipartFile.filename}, size: $length bytes');
      
      // Send request
      print('DEBUG_UPI_PAYMENT: Sending request...');
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      // Print full response for debugging
      print('DEBUG_UPI_PAYMENT: Response status: ${response.statusCode}');
      print('DEBUG_UPI_PAYMENT: Response headers: ${response.headers}');
      print('DEBUG_UPI_PAYMENT: Response body: ${response.body}');
      
      // Handle response
      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        print('DEBUG_UPI_PAYMENT: Parsed JSON response: $jsonResponse');
        
        // Check if success field exists and is true and save transaction reference
        if (jsonResponse != null && jsonResponse['success'] == true && jsonResponse['transaction_reference'] != null) {
          // Use the setter to ensure update is called
          upiTransactionReference = jsonResponse['transaction_reference'];
          print('DEBUG_UPI_PAYMENT: Successfully set transaction reference: $_upiTransactionReference');
          
          // Set payment method to UPI
          setPaymentMethod(4);
          _digitalPaymentName = 'upi';
          print('DEBUG_UPI_PAYMENT: Payment method set to UPI (index 4), digitalPaymentName: $_digitalPaymentName');
          
          // Complete loading before navigation
          _isLoading = false;
          update();
          
          print('DEBUG_UPI_PAYMENT: Returning to previous screen with transaction reference');
          // Force navigation back to checkout screen
          Get.back(result: {'transaction_reference': _upiTransactionReference});
          
          // Show success message after navigation
          Future.delayed(Duration(milliseconds: 500), () {
            showCustomSnackBar('Payment proof uploaded successfully. Use reference: ${_upiTransactionReference}', isError: false);
          });
          
          print('DEBUG_UPI_PAYMENT: -------- UPI PAYMENT END --------');
          return;
        } else {
          // Extract message or use default
          String errorMessage = 'Failed to upload payment proof';
          if (jsonResponse != null && jsonResponse['message'] != null) {
            errorMessage = jsonResponse['message'];
          }
          print('DEBUG_UPI_PAYMENT: Error in response: $errorMessage');
          showCustomSnackBar(errorMessage);
        }
      } else {
        // More detailed error message
        print('DEBUG_UPI_PAYMENT: Error status code: ${response.statusCode}');
        try {
          var errorJson = json.decode(response.body);
          String errorMessage = 'Failed to upload payment proof';
          if (errorJson != null && errorJson['message'] != null) {
            errorMessage = errorJson['message'];
          }
          print('DEBUG_UPI_PAYMENT: Parsed error message: $errorMessage');
          showCustomSnackBar('$errorMessage (Status: ${response.statusCode})');
        } catch (e) {
          print('DEBUG_UPI_PAYMENT: Failed to parse error response: $e');
          showCustomSnackBar('Failed to upload payment proof. Status: ${response.statusCode}');
        }
      }
      
      print('DEBUG_UPI_PAYMENT: -------- UPI PAYMENT END --------');
      _isLoading = false;
      update();
    } catch (e, stackTrace) {
      _isLoading = false;
      update();
      print('DEBUG_UPI_PAYMENT: Error uploading payment proof: $e');
      print('DEBUG_UPI_PAYMENT: Stack trace: $stackTrace');
      showCustomSnackBar('An error occurred: $e');
    }
  }

  void navigateToUpiPayment() async {
    // Check if running on Web
    if (kIsWeb) {
      showCustomSnackBar('UPI payment with screenshot upload is not fully supported on web. Please use the mobile app for this feature.', isError: true);
      return;
    }
    
    // Ensure we have a selected UPI method
    if (selectedUpiMethod == null) {
      showCustomSnackBar('Please select a UPI payment method first', isError: true);
      return;
    }
    
    try {
      final result = await Get.toNamed(
        RouteHelper.getUpiPaymentRoute(
          selectedUpiMethod!,
          _viewTotalPrice
        ),
        preventDuplicates: true
      );
      
      print('DEBUG_UPI_PAYMENT: Result from UPI screen: $result');
      
      // If result contains transaction reference, use it
      if (result != null && result['transaction_reference'] != null) {
        // Set transaction reference
        upiTransactionReference = result['transaction_reference'];
        
        // Show success message
        showCustomSnackBar(
          'UPI payment proof uploaded. Transaction Reference: $_upiTransactionReference', 
          isError: false
        );
        
        // Ensure the payment method is set to UPI
        setPaymentMethod(4);
        
        // Update the UI
        update();
        
        print('DEBUG_UPI_PAYMENT: Transaction reference set in checkout: $_upiTransactionReference');
      } else {
        print('DEBUG_UPI_PAYMENT: Returned from UPI screen without transaction reference');
      }
    } catch (e) {
      print('DEBUG_UPI_PAYMENT: Error in navigation: $e');
    }
  }
}