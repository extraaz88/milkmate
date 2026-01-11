import 'package:stackfood_multivendor/common/widgets/custom_asset_image_widget.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/features/order/domain/models/order_details_model.dart';
import 'package:stackfood_multivendor/features/order/domain/models/order_model.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/helper/price_converter.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderProductWidget extends StatelessWidget {
  final OrderModel order;
  final OrderDetailsModel orderDetails;
  final int? itemLength;
  final int? index;
  const OrderProductWidget({super.key, required this.order, required this.orderDetails, this.itemLength, this.index});
  
  @override
  Widget build(BuildContext context) {
    String addOnText = '';
    for (var addOn in orderDetails.addOns ?? []) {
      addOnText = '$addOnText${(addOnText.isEmpty) ? '' : ',  '}${addOn.name} (${addOn.quantity})';
    }

    String variationText = '';
    if(orderDetails.variation!.isNotEmpty) {
      if(orderDetails.variation!.isNotEmpty) {
        for(int index=0; index<orderDetails.variation!.length; index++) {
          variationText += '${variationText.isNotEmpty ? ', ' : ''}${orderDetails.variation![index].name} (';
          for(int i=0; i<orderDetails.variation![index].variationValues!.length; i++) {
            variationText += '${variationText.endsWith('(') ? '' : ', '}${orderDetails.variation![index].variationValues![i].level}';
        }
          variationText += ')';
        }
      }
    }else if(orderDetails.oldVariation!.isNotEmpty) {
      variationText = orderDetails.oldVariation![0].type!;
    }

    // Find if this item exists in unfulfilled_items
    UnfulfilledItem? unfulfilledItem;
    if (order.unfulfilledItems != null) {
      for (var item in order.unfulfilledItems!) {
        if (item.food_id == orderDetails.foodId || item.itemId == orderDetails.foodId) {
          unfulfilledItem = item;
          break;
        }
      }
    }
    
    // Calculate quantities based on data source
    int totalQuantity;
    int availableQuantity;
    int unavailableQuantity;
    String? reason;
    
    if (unfulfilledItem != null) {
      // Use data from unfulfilled_items if available
      totalQuantity = unfulfilledItem.original_quantity ?? orderDetails.quantity ?? 0;
      availableQuantity = unfulfilledItem.available_quantity ?? 0;
      unavailableQuantity = unfulfilledItem.unavailable_quantity ?? totalQuantity;
      reason = unfulfilledItem.reason;
    } else {
      // Fall back to orderDetails
      totalQuantity = orderDetails.quantity ?? 0;
      unavailableQuantity = orderDetails.unavailableQuantity ?? 0;
      availableQuantity = totalQuantity - unavailableQuantity;
      reason = orderDetails.unfulfilledReason;
    }
    
    bool isPartiallyFulfilled = unavailableQuantity > 0 && unavailableQuantity < totalQuantity;
    bool isFullyUnavailable = unavailableQuantity >= totalQuantity || availableQuantity <= 0;
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        border: Border.all(
          color: isFullyUnavailable 
              ? Theme.of(context).colorScheme.error.withOpacity(0.3)
              : isPartiallyFulfilled 
                  ? Colors.amber.withOpacity(0.3)
                  : Colors.transparent,
          width: 1,
        ),
      ),
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeLarge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          orderDetails.foodDetails!.imageFullUrl != null && orderDetails.foodDetails!.imageFullUrl!.isNotEmpty ? Padding(
            padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              child: Stack(
                children: [
                  CustomImageWidget(
                    height: 70, width: 70, fit: BoxFit.cover,
                    image: '${orderDetails.foodDetails!.imageFullUrl}',
                    isFood: true,
                  ),
                  if (isFullyUnavailable)
                    Container(
                      height: 70, width: 70,
                      color: Colors.black.withOpacity(0.6),
                      child: Center(
                        child: Text(
                          'out_of_stock'.tr,
                          style: robotoMedium.copyWith(
                            color: Colors.white,
                            fontSize: Dimensions.fontSizeSmall,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ) : const SizedBox.shrink(),

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                Expanded(child: Text(
                  orderDetails.foodDetails != null ? orderDetails.foodDetails!.name! : '',
                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                )),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                
                // Quantity badge with improved visibility
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isFullyUnavailable 
                        ? Theme.of(context).colorScheme.error.withOpacity(0.1)
                        : isPartiallyFulfilled 
                            ? Colors.amber.withOpacity(0.1)
                            : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    border: Border.all(
                      color: isFullyUnavailable 
                          ? Theme.of(context).colorScheme.error.withOpacity(0.5)
                          : isPartiallyFulfilled 
                              ? Colors.amber.withOpacity(0.5)
                              : Colors.green.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'x$totalQuantity',
                    style: robotoMedium.copyWith(
                      color: isFullyUnavailable 
                          ? Theme.of(context).colorScheme.error
                          : isPartiallyFulfilled 
                              ? Colors.amber.shade800
                              : Theme.of(context).primaryColor,
                      fontSize: Dimensions.fontSizeSmall,
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),

              // Availability status with visual indicators
              if (isPartiallyFulfilled || isFullyUnavailable)
                Container(
                  margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isFullyUnavailable 
                        ? Theme.of(context).colorScheme.error.withOpacity(0.05)
                        : Colors.amber.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    border: Border.all(
                      color: isFullyUnavailable 
                          ? Theme.of(context).colorScheme.error.withOpacity(0.2)
                          : Colors.amber.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isFullyUnavailable ? Icons.error : Icons.warning_amber_rounded,
                            size: 18,
                            color: isFullyUnavailable 
                                ? Theme.of(context).colorScheme.error 
                                : Colors.amber.shade800,
                          ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: Text(
                              isFullyUnavailable 
                                  ? 'out_of_stock'.tr
                                  : 'partially_available'.tr,
                              style: robotoMedium.copyWith(
                                color: isFullyUnavailable 
                                    ? Theme.of(context).colorScheme.error 
                                    : Colors.amber.shade800,
                                fontSize: Dimensions.fontSizeSmall,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      
                      // Availability status with clear numbers
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ordered'.tr,
                                  style: robotoRegular.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: Theme.of(context).disabledColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$totalQuantity',
                                  style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeDefault,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'available'.tr,
                                  style: robotoRegular.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: Theme.of(context).disabledColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$availableQuantity',
                                  style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeDefault,
                                    color: isFullyUnavailable
                                        ? Theme.of(context).colorScheme.error
                                        : Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      
                      // Visual indicator bar for availability
                      if (isPartiallyFulfilled) 
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: availableQuantity / totalQuantity,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.green.shade700,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      
                      // Reason for unavailability (if provided)
                      if (reason != null && reason.isNotEmpty) ...[
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${'reason'.tr}: ',
                              style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                reason,
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Theme.of(context).disabledColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

              Row(children: [
                Expanded(child: Text(
                  PriceConverter.convertPrice(orderDetails.price),
                  style: robotoMedium, textDirection: TextDirection.ltr,
                )),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                
                // Show actual amount based on available quantity
                if (isPartiallyFulfilled || isFullyUnavailable)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isFullyUnavailable
                          ? Theme.of(context).colorScheme.error.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    ),
                    child: Text(
                      isFullyUnavailable
                          ? '${PriceConverter.convertPrice(0)} (0x)'
                          : '${PriceConverter.convertPrice(orderDetails.price! * availableQuantity)} (${availableQuantity}x)',
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: isFullyUnavailable
                            ? Theme.of(context).colorScheme.error
                            : Colors.green.shade700,
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                  ),
              ]),

              addOnText.isNotEmpty ? Padding(
                padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                child: Row(children: [
                  Text('${'addons'.tr}: ', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
                  Flexible(child: Text(
                      addOnText,
                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                    ),
                  ),
                ]),
              ) : const SizedBox(),

              variationText.isNotEmpty ? Padding(
                padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                child: Row(children: [
                  Text('${'variations'.tr}: ', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
                  Flexible(child: Text(
                      variationText,
                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                    ),
                  ),
                ]),
              ) : const SizedBox(),

            ]),
          ),
        ]),
      ]),
    );
  }
}

