import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/checkout/controllers/checkout_controller.dart';
import 'package:stackfood_multivendor/helper/date_converter.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';

class DeliveryOptionWidget extends StatelessWidget {
  final CheckoutController checkoutController;
  final Function(String) onOptionSelected;

  const DeliveryOptionWidget({
    Key? key,
    required this.checkoutController,
    required this.onOptionSelected,
  }) : super(key: key);

  // Helper function to get a friendly day name based on the delivery date
  String _getFriendlyDayName(String? deliveryDate, String? dayName) {
    if (deliveryDate == null || dayName == null) return '';
    
    try {
      final DateTime now = DateTime.now();
      final DateTime deliveryDateTime = DateTime.parse(deliveryDate);
      
      // Check if it's today
      if (deliveryDateTime.year == now.year && 
          deliveryDateTime.month == now.month && 
          deliveryDateTime.day == now.day) {
        return 'Today';
      }
      
      // Check if it's tomorrow
      final DateTime tomorrow = now.add(const Duration(days: 1));
      if (deliveryDateTime.year == tomorrow.year && 
          deliveryDateTime.month == tomorrow.month && 
          deliveryDateTime.day == tomorrow.day) {
        return 'Tomorrow';
      }
      
      // Otherwise return the day name
      return dayName;
    } catch (e) {
      return dayName ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 10, offset: const Offset(0, 1))],
      ),
      margin: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.fontSizeDefault),
      padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delivery Option'.tr, style: robotoMedium),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          Row(children: [
            Expanded(
              child: _buildDeliveryOptionItem(
                context,
                title: 'Paid Delivery'.tr,
                subtitle: 'Standard Delivery'.tr,
                isSelected: checkoutController.deliveryOption == AppConstants.deliveryOptionPaid,
                onTap: () => onOptionSelected(AppConstants.deliveryOptionPaid),
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              child: _buildDeliveryOptionItem(
                context,
                title: 'Free Delivery'.tr,
                subtitle: 'Scheduled Delivery'.tr,
                isSelected: checkoutController.deliveryOption == AppConstants.deliveryOptionFree,
                onTap: () => onOptionSelected(AppConstants.deliveryOptionFree),
              ),
            ),
          ]),

          if (checkoutController.deliveryOption == AppConstants.deliveryOptionFree && 
              checkoutController.availableTimeSlots != null &&
              checkoutController.availableTimeSlots!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Text('Select Delivery Time'.tr, style: robotoMedium),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                
                SizedBox(
                  height: ResponsiveHelper.isDesktop(context) ? 150 : 130, // Increased height for day name
                  child: checkoutController.isLoadingTimeSlots
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: checkoutController.availableTimeSlots!.length,
                          itemBuilder: (context, index) {
                            final timeSlot = checkoutController.availableTimeSlots![index];
                            final isSelected = checkoutController.selectedTimeSlotId == timeSlot.id;
                            
                            // Get friendly day name
                            final String friendlyDayName = _getFriendlyDayName(
                              checkoutController.deliveryTimeModel?.freeDelivery?.deliveryDate,
                              timeSlot.dayName
                            );
                            
                            return Padding(
                              padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                              child: InkWell(
                                onTap: () => checkoutController.setSelectedTimeSlotId(timeSlot.id),
                                child: Container(
                                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? Theme.of(context).primaryColor 
                                        : Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                    border: Border.all(
                                      color: isSelected 
                                          ? Theme.of(context).primaryColor 
                                          : Theme.of(context).disabledColor.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Day name
                                      Text(
                                        friendlyDayName.tr,
                                        style: robotoMedium.copyWith(
                                          color: isSelected 
                                              ? Colors.white 
                                              : Theme.of(context).textTheme.bodyLarge!.color,
                                          fontSize: Dimensions.fontSizeSmall,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      // Start time
                                      Text(
                                        timeSlot.startTime!,
                                        style: robotoMedium.copyWith(
                                          color: isSelected 
                                              ? Colors.white 
                                              : Theme.of(context).textTheme.bodyLarge!.color,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        'to'.tr,
                                        style: robotoRegular.copyWith(
                                          color: isSelected 
                                              ? Colors.white 
                                              : Theme.of(context).textTheme.bodyLarge!.color,
                                          fontSize: Dimensions.fontSizeExtraSmall,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        timeSlot.endTime!,
                                        style: robotoMedium.copyWith(
                                          color: isSelected 
                                              ? Colors.white 
                                              : Theme.of(context).textTheme.bodyLarge!.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDeliveryOptionItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: isSelected 
              ? Theme.of(context).primaryColor.withOpacity(0.1) 
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          border: Border.all(
            color: isSelected 
                ? Theme.of(context).primaryColor 
                : Theme.of(context).disabledColor.withOpacity(0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected 
                          ? Theme.of(context).primaryColor 
                          : Theme.of(context).disabledColor,
                    ),
                  ),
                  child: Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected 
                          ? Theme.of(context).primaryColor 
                          : Colors.transparent,
                    ),
                  ),
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Text(
                  title,
                  style: robotoMedium.copyWith(
                    color: isSelected 
                        ? Theme.of(context).primaryColor 
                        : Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Text(
                subtitle,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).disabledColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 