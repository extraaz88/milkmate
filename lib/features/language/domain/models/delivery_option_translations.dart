import 'package:get/get.dart';

class DeliveryOptionTranslations {
  static Map<String, Map<String, String>> get translations => {
    'en': {
      'delivery_option': 'Delivery Option',
      'paid_delivery': 'Paid Delivery',
      'free_delivery': 'Free Delivery',
      'standard_delivery': 'Standard immediate delivery',
      'scheduled_delivery': 'Scheduled delivery with time slots',
      'select_delivery_time_slot': 'Select Delivery Time Slot',
      'today': 'Today',
      'tomorrow': 'Tomorrow',
      'to': 'to',
    },
    'ar': {
      'delivery_option': 'خيار التوصيل',
      'paid_delivery': 'توصيل مدفوع',
      'free_delivery': 'توصيل مجاني',
      'standard_delivery': 'توصيل فوري قياسي',
      'scheduled_delivery': 'توصيل مجدول مع فترات زمنية',
      'select_delivery_time_slot': 'اختر فترة التوصيل',
      'today': 'اليوم',
      'tomorrow': 'غدا',
      'to': 'إلى',
    },
    'es': {
      'delivery_option': 'Opción de entrega',
      'paid_delivery': 'Entrega pagada',
      'free_delivery': 'Entrega gratuita',
      'standard_delivery': 'Entrega estándar inmediata',
      'scheduled_delivery': 'Entrega programada con franjas horarias',
      'select_delivery_time_slot': 'Seleccionar franja horaria',
      'today': 'Hoy',
      'tomorrow': 'Mañana',
      'to': 'a',
    },
    'bn': {
      'delivery_option': 'ডেলিভারি অপশন',
      'paid_delivery': 'পেইড ডেলিভারি',
      'free_delivery': 'ফ্রি ডেলিভারি',
      'standard_delivery': 'স্ট্যান্ডার্ড তাৎক্ষণিক ডেলিভারি',
      'scheduled_delivery': 'সময় স্লট সহ নির্ধারিত ডেলিভারি',
      'select_delivery_time_slot': 'ডেলিভারি টাইম স্লট নির্বাচন করুন',
      'today': 'আজ',
      'tomorrow': 'আগামীকাল',
      'to': 'থেকে',
    },
  };

  static void init() {
    translations.forEach((key, value) {
      value.forEach((k, v) {
        var translationKey = k.tr;
        if (translationKey == k) {
          // Translation doesn't exist yet, add it
          Get.translations[key]?[k] = v;
        }
      });
    });
  }
} 