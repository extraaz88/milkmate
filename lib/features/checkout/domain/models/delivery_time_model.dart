class DeliveryTimeModel {
  RestaurantDeliveryTime? restaurantDeliveryTime;
  PaidDelivery? paidDelivery;
  FreeDelivery? freeDelivery;

  DeliveryTimeModel({
    this.restaurantDeliveryTime,
    this.paidDelivery,
    this.freeDelivery,
  });

  DeliveryTimeModel.fromJson(Map<String, dynamic> json) {
    restaurantDeliveryTime = json['restaurant_delivery_time'] != null
        ? RestaurantDeliveryTime.fromJson(json['restaurant_delivery_time'])
        : null;
    paidDelivery = json['paid_delivery'] != null
        ? PaidDelivery.fromJson(json['paid_delivery'])
        : null;
    freeDelivery = json['free_delivery'] != null
        ? FreeDelivery.fromJson(json['free_delivery'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (restaurantDeliveryTime != null) {
      data['restaurant_delivery_time'] = restaurantDeliveryTime!.toJson();
    }
    if (paidDelivery != null) {
      data['paid_delivery'] = paidDelivery!.toJson();
    }
    if (freeDelivery != null) {
      data['free_delivery'] = freeDelivery!.toJson();
    }
    return data;
  }
}

class RestaurantDeliveryTime {
  String? min;
  String? max;
  String? unit;

  RestaurantDeliveryTime({
    this.min,
    this.max,
    this.unit,
  });

  RestaurantDeliveryTime.fromJson(Map<String, dynamic> json) {
    min = json['min'];
    max = json['max'];
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['min'] = min;
    data['max'] = max;
    data['unit'] = unit;
    return data;
  }
}

class PaidDelivery {
  int? estimatedDeliveryTime;
  String? unit;

  PaidDelivery({
    this.estimatedDeliveryTime,
    this.unit,
  });

  PaidDelivery.fromJson(Map<String, dynamic> json) {
    estimatedDeliveryTime = json['estimated_delivery_time'];
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['estimated_delivery_time'] = estimatedDeliveryTime;
    data['unit'] = unit;
    return data;
  }
}

class FreeDelivery {
  String? deliveryDate;
  bool? isSameDay;
  List<TimeSlot>? timeSlots;
  bool? hasAvailableSlots;

  FreeDelivery({
    this.deliveryDate,
    this.isSameDay,
    this.timeSlots,
    this.hasAvailableSlots,
  });

  FreeDelivery.fromJson(Map<String, dynamic> json) {
    deliveryDate = json['delivery_date'];
    isSameDay = json['is_same_day'];
    if (json['time_slots'] != null) {
      timeSlots = <TimeSlot>[];
      json['time_slots'].forEach((v) {
        timeSlots!.add(TimeSlot.fromJson(v));
      });
    }
    hasAvailableSlots = json['has_available_slots'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['delivery_date'] = deliveryDate;
    data['is_same_day'] = isSameDay;
    if (timeSlots != null) {
      data['time_slots'] = timeSlots!.map((v) => v.toJson()).toList();
    }
    data['has_available_slots'] = hasAvailableSlots;
    return data;
  }
}

class TimeSlot {
  int? id;
  String? startTime;
  String? endTime;
  int? dayOfWeek;
  String? dayName;

  TimeSlot({
    this.id,
    this.startTime,
    this.endTime,
    this.dayOfWeek,
    this.dayName,
  });

  TimeSlot.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    startTime = json['start_time'];
    endTime = json['end_time'];
    dayOfWeek = json['day_of_week'];
    dayName = json['day_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['start_time'] = startTime;
    data['end_time'] = endTime;
    data['day_of_week'] = dayOfWeek;
    data['day_name'] = dayName;
    return data;
  }
} 