import 'package:dotted_border/dotted_border.dart';
import 'package:stackfood_multivendor/features/order/controllers/order_controller.dart';
import 'package:stackfood_multivendor/features/order/widgets/bottom_view_widget.dart';
import 'package:stackfood_multivendor/features/order/widgets/order_product_widget.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/features/order/domain/models/order_model.dart';
import 'package:stackfood_multivendor/helper/price_converter.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderPricingSection extends StatelessWidget {
  final double itemsPrice;
  final double addOns;
  final OrderModel order;
  final double subTotal;
  final double discount;
  final double couponDiscount;
  final double tax;
  final double dmTips;
  final double deliveryCharge;
  final double total;
  final OrderController orderController;
  final int? orderId;
  final String? contactNumber;
  final double extraPackagingAmount;
  final double referrerBonusAmount;
  final bool showCoupon;
  final bool showTips;
  final bool showReferrerBonus;
  final bool showExtraPackaging;
  final bool showAdditionalCharge;
  const OrderPricingSection({super.key, required this.itemsPrice, required this.addOns, required this.order, required this.subTotal, required this.discount,
    required this.couponDiscount, required this.tax, required this.dmTips, required this.deliveryCharge, required this.total, required this.orderController,
    this.orderId, this.contactNumber, required this.extraPackagingAmount, required this.referrerBonusAmount,
    required this.showCoupon, required this.showTips, required this.showReferrerBonus,
    required this.showExtraPackaging, required this.showAdditionalCharge});

  @override
  Widget build(BuildContext context) {
    bool subscription = order.subscription != null;
    bool taxIncluded = order.taxStatus ?? false;

    return Container(
      decoration: ResponsiveHelper.isDesktop(context) ? BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
      ) : null,
      child: Column(children: [
        ResponsiveHelper.isDesktop(context) ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
            child: Text('item_info'.tr, style: robotoMedium),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orderController.orderDetails!.length,
            itemBuilder: (context, index) {
              return OrderProductWidget(order: order, orderDetails: orderController.orderDetails![index]);
            },
          ),
        ]) : const SizedBox(),

        const SizedBox(height: Dimensions.paddingSizeSmall),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
          child: Column(children: [

            // items price
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Item Subtotal'.tr, style: robotoRegular),
              Text(PriceConverter.convertPrice(itemsPrice), style: robotoRegular, textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            // addons
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('addons'.tr, style: robotoRegular),
              Text('(+) ${PriceConverter.convertPrice(addOns)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]),

            const SizedBox(height: Dimensions.paddingSizeSmall),

            // subtotal
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('subtotal'.tr, style: robotoMedium),
              Text(PriceConverter.convertPrice(subTotal), style: robotoMedium, textDirection: TextDirection.ltr),
            ]),

            const SizedBox(height: Dimensions.paddingSizeSmall),

            // discount
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('discount'.tr, style: robotoRegular),
              Text('(-) ${PriceConverter.convertPrice(discount)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            showCoupon ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('coupon_discount'.tr, style: robotoRegular),
              Text(
                '(-) ${PriceConverter.convertPrice(couponDiscount)}',
                style: robotoRegular, textDirection: TextDirection.ltr,
              ),
            ]) : const SizedBox(),
            SizedBox(height: showCoupon ? Dimensions.paddingSizeSmall : 0),

            // delivery fee
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('delivery_fee'.tr, style: robotoRegular),
              Text('(+) ${PriceConverter.convertPrice(deliveryCharge)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]),
            SizedBox(height: showExtraPackaging ? Dimensions.paddingSizeSmall : 0),

            showExtraPackaging ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('extra_packaging'.tr, style: robotoRegular),
              Text('(+) ${PriceConverter.convertPrice(extraPackagingAmount)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]) : const SizedBox(),
            SizedBox(height: showAdditionalCharge ? Dimensions.paddingSizeSmall : 0),

            showAdditionalCharge ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('additional_charge'.tr, style: robotoRegular),
              Text('(+) ${PriceConverter.convertPrice(order.additionalCharge)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]) : const SizedBox(),
            SizedBox(height: showReferrerBonus ? Dimensions.paddingSizeSmall : 0),

            showReferrerBonus ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('referrer_discount'.tr, style: robotoRegular),
              Text('(-) ${PriceConverter.convertPrice(referrerBonusAmount)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]) : const SizedBox(),

            Builder(
              builder: (context) {
                // Calculate tax breakdown for fulfilled items only
                double cgstAmount = 0;
                double sgstAmount = 0;
                double igstAmount = 0;
                double productLevelTax = 0;
                bool hasProductTax = false;
                
                // Check if order has CGST, SGST, IGST values from API
                if (order.cgstAmount != null || order.sgstAmount != null || order.igstAmount != null) {
                  cgstAmount = order.cgstAmount ?? 0;
                  sgstAmount = order.sgstAmount ?? 0;
                  igstAmount = order.igstAmount ?? 0;
                  productLevelTax = cgstAmount + sgstAmount + igstAmount;
                  hasProductTax = productLevelTax > 0;
                  
                  // Debug tax values from API
                  print('DEBUG TAX: Using API values - CGST: $cgstAmount, SGST: $sgstAmount, IGST: $igstAmount');
                } else {
                  // Calculate from order details if API values not available
                  print('DEBUG TAX: No API tax values, calculating from order details');
                  for (var orderDetail in orderController.orderDetails!) {
                    // Skip unfulfilled items
                    int availableQty = (orderDetail.quantity ?? 0) - (orderDetail.unavailableQuantity ?? 0);
                    if (availableQty <= 0) continue;
                    
                    if (orderDetail.foodDetails?.hasProductTax == 1) {
                      hasProductTax = true;
                      
                      // Calculate per-unit tax
                      double discountedBasePrice = orderDetail.price ?? 0;
                      if (orderDetail.foodDetails?.igst != null && orderDetail.foodDetails!.igst! > 0) {
                        igstAmount += discountedBasePrice * (orderDetail.foodDetails!.igst! / 100) * availableQty;
                      } else {
                        if (orderDetail.foodDetails?.sgst != null) {
                          sgstAmount += discountedBasePrice * (orderDetail.foodDetails!.sgst! / 100) * availableQty;
                        }
                        if (orderDetail.foodDetails?.cgst != null) {
                          cgstAmount += discountedBasePrice * (orderDetail.foodDetails!.cgst! / 100) * availableQty;
                        }
                      }
                    }
                  }
                  productLevelTax = cgstAmount + sgstAmount + igstAmount;
                }
                
                // Calculate restaurant-level tax
                double restaurantTax = tax - productLevelTax;
                if (restaurantTax < 0) restaurantTax = 0;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Show CGST if available
                    cgstAmount > 0 ? Column(
                      children: [
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('cgst'.tr, style: robotoRegular),
                          Text('(+) ${PriceConverter.convertPrice(cgstAmount)}', style: robotoRegular, textDirection: TextDirection.ltr),
                        ]),
                      ],
                    ) : const SizedBox(),
                    
                    // Show SGST if available
                    sgstAmount > 0 ? Column(
              children: [
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('sgst'.tr, style: robotoRegular),
                          Text('(+) ${PriceConverter.convertPrice(sgstAmount)}', style: robotoRegular, textDirection: TextDirection.ltr),
                        ]),
              ],
            ) : const SizedBox(),
                    
                    // Show IGST if available
                    igstAmount > 0 ? Column(
                      children: [
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('igst'.tr, style: robotoRegular),
                          Text('(+) ${PriceConverter.convertPrice(igstAmount)}', style: robotoRegular, textDirection: TextDirection.ltr),
                        ]),
                      ],
                    ) : const SizedBox(),
                    
                    // Show restaurant VAT/tax if applicable
                    restaurantTax > 0 ? Column(
              children: [
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('vat_tax'.tr, style: robotoRegular),
                          Text('(+) ${PriceConverter.convertPrice(restaurantTax)}', style: robotoRegular, textDirection: TextDirection.ltr),
                        ]),
                      ],
                    ) : const SizedBox(),
                  ],
                );
              }
            ),

            showTips ? Column(children: [
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('delivery_man_tips'.tr, style: robotoRegular),
                Text('(+) ${PriceConverter.convertPrice(dmTips)}', style: robotoRegular, textDirection: TextDirection.ltr),
              ]),
            ]) : const SizedBox(),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              child: Divider(thickness: 1, color: Theme.of(context).hintColor.withOpacity(0.5)),
            ),

            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('total_amount'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
              Text(
                PriceConverter.convertPrice(itemsPrice + addOns - discount - couponDiscount + (taxIncluded ? 0 : tax)
                    + deliveryCharge + extraPackagingAmount + order.additionalCharge! + dmTips - referrerBonusAmount),
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), textDirection: TextDirection.ltr,
              ),
            ]),

            subscription ? Column(children: [
              const SizedBox(height: Dimensions.paddingSizeLarge),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('subscription_date'.tr, style: robotoMedium),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(child: Text(
                  '${order.subscription!.type == 'weekly' ? 'weekly'.tr : order.subscription!.type == 'monthly' ? 'monthly'.tr : 'daily'.tr} '
                      '(${order.subscription!.startAt} - ${order.subscription!.endAt})',
                  style: robotoMedium, textAlign: TextAlign.right,
                )),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('subscription_type'.tr, style: robotoMedium),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Text(order.subscription!.type ?? '', style: robotoMedium),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('subscription_order_count'.tr, style: robotoMedium),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Text(order.subscription!.quantity?.toString() ?? '0', style: robotoMedium),
              ]),
            ]) : const SizedBox(),

          ]),
        ),

        ResponsiveHelper.isDesktop(context) ? BottomViewWidget(orderController: orderController, order: order, orderId: orderId, total: total, contactNumber: contactNumber) : const SizedBox(),

      ]),
    );
  }
}
