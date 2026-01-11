import 'dart:convert';

import 'package:stackfood_multivendor/api/api_client.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/offline_method_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/place_order_body_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/repositories/checkout_repository_interface.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:get/get_connect.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CheckoutRepository implements CheckoutRepositoryInterface {
  final ApiClient apiClient;
  CheckoutRepository({required this.apiClient});

  @override
  Future<int?> getDmTipMostTapped() async {
    int mostDmTipAmount = 0;
    Response response = await apiClient.getData(AppConstants.mostTipsUri, silentError: true);
    print('🛒 CHECKOUT API - DM Tips Response: ${response.body}');
    if(response.statusCode == 200){
      // Handle null value from API
      mostDmTipAmount = response.body['most_tips_amount'] ?? 0;
      print('🛒 CHECKOUT - Tips Amount: $mostDmTipAmount');
    }
    return mostDmTipAmount;
  }

  @override
  Future<List<OfflineMethodModel>> getOfflineMethodList() async {
    List<OfflineMethodModel> offlineMethodList = [];
    Response response = await apiClient.getData(AppConstants.offlineMethodListUri, silentError: true);
    print('🛒 CHECKOUT API - Offline Methods Response: ${response.body}');
    if (response.statusCode == 200) {
      // Check if response.body is a List before iterating
      if (response.body != null && response.body is List) {
        response.body.forEach((method) => offlineMethodList.add(OfflineMethodModel.fromJson(method)));
        print('🛒 CHECKOUT - Offline Methods Count: ${offlineMethodList.length}');
      } else {
        print('🛒 CHECKOUT - Offline Methods: Empty or not a list');
      }
    }
    return offlineMethodList;
  }

  @override
  Future<double> getExtraCharge(double? distance) async {
    double? extraCharge;
    Response response = await apiClient.getData('${AppConstants.vehicleChargeUri}?distance=$distance', silentError: true);
    print('🛒 CHECKOUT API - Extra Charge Response (Distance: $distance): ${response.body}');
    if (response.statusCode == 200) {
      extraCharge = double.parse(response.body.toString());
      print('🛒 CHECKOUT - Extra Charge Amount: $extraCharge');
    } else {
      extraCharge = 0;
      print('🛒 CHECKOUT - Extra Charge: 0 (API failed)');
    }
    return extraCharge;
  }

  @override
  Future<bool> saveOfflineInfo(String data) async {
    Response response = await apiClient.postData(AppConstants.offlinePaymentSaveInfoUri, jsonDecode(data));
    return (response.statusCode == 200);
  }

  @override
  Future<Response> placeOrder(PlaceOrderBodyModel orderBody) async {
    print('🛒 CHECKOUT API - Placing Order...');
    print('🛒 ORDER DATA: ${orderBody.toJson()}');
    Response response = await apiClient.postData(AppConstants.placeOrderUri, orderBody.toJson());
    print('🛒 CHECKOUT API - Place Order Response: ${response.body}');
    print('🛒 CHECKOUT - Order Status: ${response.statusCode}');
    return response;
  }

  @override
  Future<Response> sendNotificationRequest(String orderId, String? guestId) async {
    return await apiClient.getData('${AppConstants.sendCheckoutNotificationUri}/$orderId${guestId != null ? '?guest_id=$guestId' : ''}', silentError: true);
  }

  @override
  Future<Response> getDistanceInMeter(LatLng originLatLng, LatLng destinationLatLng) async {
    Response response = await apiClient.getData('${AppConstants.distanceMatrixUri}'
        '?origin_lat=${originLatLng.latitude}&origin_lng=${originLatLng.longitude}'
        '&destination_lat=${destinationLatLng.latitude}&destination_lng=${destinationLatLng.longitude}', silentError: true);
    print('🛒 CHECKOUT API - Distance Response: ${response.body}');
    if (response.statusCode == 200 && response.body != null) {
      var rows = response.body['rows'];
      if (rows != null && rows is List && rows.isNotEmpty) {
        var elements = rows[0]['elements'];
        if (elements != null && elements is List && elements.isNotEmpty) {
          var distance = elements[0]['distance'];
          print('🛒 CHECKOUT - Distance: ${distance?['text']} (${distance?['value']}m)');
        }
      }
    }
    return response;
  }

  @override
  Future<bool> updateOfflineInfo(String data) async {
    Response response = await apiClient.postData(AppConstants.offlinePaymentUpdateInfoUri, jsonDecode(data));
    return (response.statusCode == 200);
  }

  @override
  Future<Response> getDeliveryTimeEstimation(int restaurantId, double latitude, double longitude, {String? deliveryOption, double? distance}) async {
    String uri = '${AppConstants.estimateDeliveryTimeUri}?restaurant_id=$restaurantId&latitude=$latitude&longitude=$longitude';
    
    if (deliveryOption != null) {
      uri += '&delivery_option=$deliveryOption';
    }
    
    if (distance != null && deliveryOption == AppConstants.deliveryOptionPaid) {
      uri += '&distance=$distance';
    }
    
    Response response = await apiClient.getData(uri, silentError: true);
    print('🛒 CHECKOUT API - Delivery Time Response: ${response.body}');
    if (response.statusCode == 200 && response.body != null) {
      var restaurantTime = response.body['restaurant_delivery_time'];
      var paidDelivery = response.body['paid_delivery'];
      print('🛒 CHECKOUT - Restaurant Time: ${restaurantTime?['min']}-${restaurantTime?['max']} ${restaurantTime?['unit']}');
      print('🛒 CHECKOUT - Paid Delivery Time: ${paidDelivery?['estimated_delivery_time']} ${paidDelivery?['unit']}');
    }
    return response;
  }

  @override
  Future<Response> getAvailableTimeSlots(int zoneId, String date) async {
    Response response = await apiClient.getData('${AppConstants.availableTimeSlotsUri}?zone_id=$zoneId&date=$date', silentError: true);
    print('🛒 CHECKOUT API - Time Slots Response (Zone: $zoneId, Date: $date): ${response.body}');
    return response;
  }

  @override
  Future add(value) {
    // TODO: implement add
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    // TODO: implement delete
    throw UnimplementedError();
  }

  @override
  Future get(String? id) {
    // TODO: implement get
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset}) {
    // TODO: implement getList
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    // TODO: implement update
    throw UnimplementedError();
  }

  
}