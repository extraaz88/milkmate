import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/common/models/restaurant_model.dart';

class SearchResultModel {
  int? totalSize;
  String? limit;
  String? offset;
  List<Restaurant>? restaurants;
  List<Product>? foods;

  SearchResultModel({
    this.totalSize,
    this.limit,
    this.offset,
    this.restaurants,
    this.foods,
  });

  SearchResultModel.fromJson(Map<String, dynamic> json) {
    totalSize = json['total_size'];
    limit = json['limit'].toString();
    offset = json['offset'].toString();
    if (json['restaurants'] != null) {
      restaurants = [];
      json['restaurants'].forEach((v) {
        restaurants!.add(Restaurant.fromJson(v));
      });
    }
    if (json['products'] != null) {
      foods = [];
      json['products'].forEach((v) {
        foods!.add(Product.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_size'] = totalSize;
    data['limit'] = limit;
    data['offset'] = offset;
    if (restaurants != null) {
      data['restaurants'] = restaurants!.map((v) => v.toJson()).toList();
    }
    if (foods != null) {
      data['products'] = foods!.map((v) => v.toJson()).toList();
    }
    return data;
  }
} 