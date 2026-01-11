import 'dart:convert';

class ProductModel {
  int? totalSize;
  String? limit;
  int? offset;
  List<Product>? products;

  ProductModel({this.totalSize, this.limit, this.offset, this.products});

  ProductModel.fromJson(Map<String, dynamic> json) {
    totalSize = json['total_size'];
    limit = json['limit'].toString();
    offset = (json['offset'] != null && json['offset'].toString().trim().isNotEmpty) ? int.parse(json['offset'].toString()) : null;
    if (json['products'] != null) {
      products = [];
      json['products'].forEach((v) {
        if (v['variations'] == null || v['variations'].isEmpty || v['variations'][0]['values'] != null) {
          products!.add(Product.fromJson(v));
        }
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_size'] = totalSize;
    data['limit'] = limit;
    data['offset'] = offset;
    if (products != null) {
      data['products'] = products!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Product {
  int? id;
  String? name;
  String? description;
  String? image;
  String? imageFullUrl;
  int? categoryId;
  List<CategoryIds>? categoryIds;
  List<Variation>? variations;
  List<AddOns>? addOns;
  List<ChoiceOptions>? choiceOptions;
  double? price;
  double? tax;
  double? discount;
  String? discountType;
  String? availableTimeStarts;
  String? availableTimeEnds;
  int? restaurantId;
  String? restaurantName;
  double? restaurantDiscount;
  int? restaurantStatus;
  bool? scheduleOrder;
  double? avgRating;
  int? ratingCount;
  int? veg;
  int? cartQuantityLimit;
  bool? isRestaurantHalalActive;
  bool? isHalalFood;
  String? stockType;
  int? itemStock;
  String? barcode;
  List<String>? nutritionsName;
  List<String>? allergiesName;
  double? sgst;
  double? cgst;
  double? igst;
  int? hasProductTax;
  String? taxType;
  String? youtubeLink;

  Product({
    this.id,
    this.name,
    this.description,
    this.image,
    this.imageFullUrl,
    this.categoryId,
    this.categoryIds,
    this.variations,
    this.addOns,
    this.choiceOptions,
    this.price,
    this.tax,
    this.discount,
    this.discountType,
    this.availableTimeStarts,
    this.availableTimeEnds,
    this.restaurantId,
    this.restaurantName,
    this.restaurantDiscount,
    this.restaurantStatus,
    this.scheduleOrder,
    this.avgRating,
    this.ratingCount,
    this.veg,
    this.cartQuantityLimit,
    this.isRestaurantHalalActive,
    this.isHalalFood,
    this.stockType,
    this.itemStock,
    this.barcode,
    this.nutritionsName,
    this.allergiesName,
    this.sgst,
    this.cgst,
    this.igst,
    this.hasProductTax,
    this.taxType,
    this.youtubeLink,
  });

  Product.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      name = json['name'] as String?;
      description = json['description'] as String?;
      image = json['image'] as String?;
      imageFullUrl = json['image_full_url'] ?? (image != null && image!.isNotEmpty 
          ? 'https://live.milkmate.co/storage/app/public/product/$image' 
          : null);

      categoryId = json['category_id'] is String 
          ? int.tryParse(json['category_id']) 
          : json['category_id'];
      
      if (json['category_ids'] != null) {
        categoryIds = [];
        if (json['category_ids'] is String) {
          try {
            var categoryIdJson = jsonDecode(json['category_ids']);
            if (categoryIdJson is List) {
              for (var v in categoryIdJson) {
                categoryIds!.add(CategoryIds.fromJson(v));
              }
            }
          } catch (e) {
            print('Error parsing category_ids string: $e');
          }
        } else {
          try {
            json['category_ids'].forEach((v) {
              categoryIds!.add(CategoryIds.fromJson(v));
            });
          } catch (e) {
            print('Error parsing category_ids: $e');
          }
        }
      }
      
      if (json['variations'] != null) {
        variations = [];
        try {
          if (json['variations'] is String) {
            List<dynamic> varList = jsonDecode(json['variations']);
            for (var v in varList) {
              variations!.add(Variation.fromJson(v));
            }
          } else {
            json['variations'].forEach((v) {
              variations!.add(Variation.fromJson(v));
            });
          }
        } catch (e) {
          print('Error parsing variations: $e');
        }
      }
      
      if (json['add_ons'] != null) {
        addOns = [];
        try {
          if (json['add_ons'] is String) {
            var addOnsList = jsonDecode(json['add_ons']);
            for (var v in addOnsList) {
              addOns!.add(AddOns.fromJson(v));
            }
          } else if (json['add_ons'].length > 0 && json['add_ons'][0] != '[') {
            json['add_ons'].forEach((v) {
              addOns!.add(AddOns.fromJson(v));
            });
          } 
        } catch (e) {
          print('Error parsing add_ons: $e');
        }
      } else if (json['addons'] != null) {
        addOns = [];
        try {
          json['addons'].forEach((v) {
            addOns!.add(AddOns.fromJson(v));
          });
        } catch (e) {
          print('Error parsing addons: $e');
        }
      }
      
      if (json['choice_options'] != null && json['choice_options'] is! String) {
        choiceOptions = [];
        try {
          json['choice_options'].forEach((v) {
            choiceOptions!.add(ChoiceOptions.fromJson(v));
          });
        } catch (e) {
          print('Error parsing choice_options: $e');
        }
      } else if (json['choice_options'] is String) {
        choiceOptions = [];
        try {
          List<dynamic> choices = jsonDecode(json['choice_options']);
          for (var v in choices) {
            choiceOptions!.add(ChoiceOptions.fromJson(v));
          }
        } catch (e) {
          print('Error parsing choice_options string: $e');
        }
      }
      
      // Handle numeric fields safely
      try {
        price = json['price'] != null ? double.tryParse(json['price'].toString()) ?? 0.0 : 0.0;
        tax = json['tax'] != null ? double.tryParse(json['tax'].toString()) : 0.0;
        discount = json['discount'] != null ? double.tryParse(json['discount'].toString()) ?? 0.0 : 0.0;
      } catch (e) {
        print('Error parsing numeric fields: $e');
        price = 0.0;
        tax = 0.0;
        discount = 0.0;
      }
      
      discountType = json['discount_type'] as String?;
      availableTimeStarts = json['available_time_starts'] as String?;
      availableTimeEnds = json['available_time_ends'] as String?;
      
      restaurantId = json['restaurant_id'] is String 
          ? int.tryParse(json['restaurant_id']) 
          : json['restaurant_id'];
      restaurantName = json['restaurant_name'] as String?;
      
      try {
        restaurantDiscount = json['restaurant_discount'] != null 
            ? double.tryParse(json['restaurant_discount'].toString()) ?? 0.0 
            : 0.0;
      } catch (e) {
        print('Error parsing restaurant_discount: $e');
        restaurantDiscount = 0.0;
      }
      
      // Ensure restaurantStatus is set to 1 by default if null or invalid
      try {
        restaurantStatus = json['restaurant_status'] != null 
            ? (json['restaurant_status'] is String 
                ? int.tryParse(json['restaurant_status']) ?? 1 
                : json['restaurant_status'])
            : 1; // Default to 1 if null
      } catch (e) {
        print('Error parsing restaurant_status: $e');
        restaurantStatus = 1; // Default to available
      }
      
      scheduleOrder = json['schedule_order'] is bool 
          ? json['schedule_order'] 
          : json['schedule_order'] == 1 || json['schedule_order'] == '1';
      
      try {
        avgRating = json['avg_rating'] != null 
            ? double.tryParse(json['avg_rating'].toString()) ?? 0.0 
            : 0.0;
      } catch (e) {
        print('Error parsing avg_rating: $e');
        avgRating = 0.0;
      }
      
      ratingCount = json['rating_count'] is String 
          ? int.tryParse(json['rating_count']) 
          : json['rating_count'] ?? 0;
      
      veg = json['veg'] != null ? int.tryParse(json['veg'].toString()) ?? 0 : 0;
      
      cartQuantityLimit = json['maximum_cart_quantity'] is String 
          ? int.tryParse(json['maximum_cart_quantity']) 
          : json['maximum_cart_quantity'];
      
      isRestaurantHalalActive = json['halal_tag_status'] == 1 || json['halal_tag_status'] == '1';
      isHalalFood = json['is_halal'] == 1 || json['is_halal'] == '1';
      
      stockType = json['stock_type'] as String?;
      
      itemStock = json['item_stock'] != null ? int.tryParse(json['item_stock'].toString()) : null;
      barcode = json['barcode'] as String?;
      
      try {
        nutritionsName = json['nutritions_name']?.cast<String>();
        allergiesName = json['allergies_name']?.cast<String>();
        
        // Parse tax fields
        sgst = json['sgst'] != null ? double.tryParse(json['sgst'].toString()) ?? 0.0 : 0.0;
        cgst = json['cgst'] != null ? double.tryParse(json['cgst'].toString()) ?? 0.0 : 0.0;
        igst = json['igst'] != null ? double.tryParse(json['igst'].toString()) ?? 0.0 : 0.0;
        hasProductTax = json['has_product_tax'] != null ? int.tryParse(json['has_product_tax'].toString()) ?? 0 : 0;
        taxType = json['tax_type'] as String? ?? 'percent';
        
        // Parse YouTube link
        youtubeLink = json['youtube_link'] as String?;
      } catch (e) {
        print('Error parsing nutrition/allergies/tax fields: $e');
        // Set default values for tax fields
        sgst = 0.0;
        cgst = 0.0;
        igst = 0.0;
        hasProductTax = 0;
        taxType = 'percent';
      }
      
      youtubeLink = json['youtube_link'] as String?;
    } catch (e) {
      print('Critical error in Product.fromJson: $e');
      // Set reasonable defaults for critical fields
      id = json['id'];
      name = json['name'] as String? ?? 'Unknown Product';
      price = 0.0;
      tax = 0.0;
      discount = 0.0;
      restaurantDiscount = 0.0;
      avgRating = 0.0;
      ratingCount = 0;
      veg = 0;
      sgst = 0.0;
      cgst = 0.0;
      igst = 0.0;
      hasProductTax = 0;
      taxType = 'percent';
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['description'] = description;
    data['image'] = image;
    data['image_full_url'] = imageFullUrl;
    data['category_id'] = categoryId;
    if (categoryIds != null) {
      data['category_ids'] = categoryIds!.map((v) => v.toJson()).toList();
    }
    if (variations != null) {
      data['variations'] = variations!.map((v) => v.toJson()).toList();
    }
    if (addOns != null) {
      data['add_ons'] = addOns!.map((v) => v.toJson()).toList();
    }
    if (choiceOptions != null) {
      data['choice_options'] = choiceOptions!.map((v) => v.toJson()).toList();
    }
    data['price'] = price;
    data['tax'] = tax;
    data['discount'] = discount;
    data['discount_type'] = discountType;
    data['available_time_starts'] = availableTimeStarts;
    data['available_time_ends'] = availableTimeEnds;
    data['restaurant_id'] = restaurantId;
    data['restaurant_name'] = restaurantName;
    data['restaurant_discount'] = restaurantDiscount;
    data['restaurant_status'] = restaurantStatus;
    data['schedule_order'] = scheduleOrder;
    data['avg_rating'] = avgRating;
    data['rating_count'] = ratingCount;
    data['veg'] = veg;
    data['maximum_cart_quantity'] = cartQuantityLimit;
    data['halal_tag_status'] = isRestaurantHalalActive;
    data['is_halal'] = isHalalFood;
    data['stock_type'] = stockType;
    data['item_stock'] = itemStock;
    data['barcode'] = barcode;
    data['nutritions_name'] = nutritionsName;
    data['allergies_name'] = allergiesName;
    data['sgst'] = sgst;
    data['cgst'] = cgst;
    data['igst'] = igst;
    data['has_product_tax'] = hasProductTax;
    data['tax_type'] = taxType;
    data['youtube_link'] = youtubeLink;
    return data;
  }
}

class CategoryIds {
  String? id;

  CategoryIds({this.id});

  CategoryIds.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    return data;
  }
}

class Variation {
  String? name;
  bool? multiSelect;
  int? min;
  int? max;
  bool? required;
  List<VariationValue>? variationValues;

  Variation({this.name, this.multiSelect, this.min, this.max, this.required, this.variationValues});

  Variation.fromJson(Map<String, dynamic> json) {
    if (json['max'] != null) {
      name = json['name'];
      multiSelect = json['type'] == 'multi';
      min = multiSelect! ? int.parse(json['min'].toString()) : 0;
      max = multiSelect! ? int.parse(json['max'].toString()) : 0;
      required = json['required'] == 'on';
      if (json['values'] != null) {
        variationValues = [];
        json['values'].forEach((v) {
          variationValues!.add(VariationValue.fromJson(v));
        });
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['type'] = multiSelect;
    data['min'] = min;
    data['max'] = max;
    data['required'] = required;
    if (variationValues != null) {
      data['values'] = variationValues!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class VariationValue {
  String? level;
  double? optionPrice;
  bool? isSelected;
  String? stockType;
  int? currentStock;
  int? optionId;

  VariationValue({this.level, this.optionPrice, this.isSelected, this.stockType, this.currentStock, this.optionId});

  VariationValue.fromJson(Map<String, dynamic> json) {
    level = json['label'];
    optionPrice = double.parse(json['optionPrice'].toString());
    isSelected = json['isSelected'];
    stockType = json['stock_type'];
    currentStock = int.tryParse(json['current_stock'].toString());
    optionId = json['option_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['label'] = level;
    data['optionPrice'] = optionPrice;
    data['isSelected'] = isSelected;
    data['stock_type'] = stockType;
    data['current_stock'] = currentStock;
    data['option_id'] = optionId;
    return data;
  }
}

class AddOns {
  int? id;
  String? name;
  double? price;
  String? stockType;
  int? addonStock;

  AddOns({
    this.id,
    this.name,
    this.price,
    this.stockType,
    this.addonStock,
  });

  AddOns.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'].toDouble();
    stockType = json['stock_type'];
    addonStock = json['addon_stock'] != null ? int.parse(json['addon_stock'].toString()) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['price'] = price;
    data['stock_type'] = stockType;
    data['addon_stock'] = addonStock;
    return data;
  }
}

class ChoiceOptions {
  String? name;
  String? title;
  List<String>? options;

  ChoiceOptions({this.name, this.title, this.options});

  ChoiceOptions.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    title = json['title'];
    options = json['options'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['title'] = title;
    data['options'] = options;
    return data;
  }
}
