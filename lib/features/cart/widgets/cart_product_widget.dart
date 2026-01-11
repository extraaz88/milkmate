import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:flutter/cupertino.dart';
import 'package:stackfood_multivendor/common/widgets/custom_asset_image_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_ink_well_widget.dart';
import 'package:stackfood_multivendor/features/cart/controllers/cart_controller.dart';
import 'package:stackfood_multivendor/features/language/controllers/localization_controller.dart';
import 'package:stackfood_multivendor/features/cart/domain/models/cart_model.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/helper/cart_helper.dart';
import 'package:stackfood_multivendor/helper/price_converter.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_image_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_bottom_sheet_widget.dart';
import 'package:stackfood_multivendor/common/widgets/quantity_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartProductWidget extends StatelessWidget {
  final CartModel cart;
  final int cartIndex;
  final List<AddOns> addOns;
  final bool isAvailable;
  final bool isRestaurantOpen;
  const CartProductWidget({super.key, required this.cart, required this.cartIndex, required this.isAvailable, required this.addOns, required this.isRestaurantOpen});

  @override
  Widget build(BuildContext context) {
    String addOnText = CartHelper.setupAddonsText(cart: cart) ?? '';
    String variationText = CartHelper.setupVariationText(cart: cart);

    double? discount = cart.product!.restaurantDiscount == 0 ? cart.product!.discount : cart.product!.restaurantDiscount;
    String? discountType = cart.product!.restaurantDiscount == 0 ? cart.product!.discountType : 'percent';

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtraSmall : Dimensions.paddingSizeDefault),
          child: GetBuilder<CartController>(
            builder: (cartController) {
              return Dismissible(
                key: UniqueKey(),
                direction: DismissDirection.endToStart,
                dismissThresholds: const {DismissDirection.endToStart: 0.6},
                background: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(CupertinoIcons.trash, color: Colors.white),
                ),
                onDismissed: (direction) => cartController.removeFromCart(cartIndex),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    boxShadow: ResponsiveHelper.isDesktop(context) ? [] : [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5, spreadRadius: 1)],
                  ),
                  child: CustomInkWellWidget(
                    onTap: (){
                      ResponsiveHelper.isMobile(context) ? showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (con) => ProductBottomSheetWidget(product: cart.product, cartIndex: cartIndex, cart: cart),
                      ).then((value) => Get.find<CartController>().getCartDataOnline(),
                      ) : showDialog(context: context, builder: (con) => Dialog(
                        child: ProductBottomSheetWidget(product: cart.product, cartIndex: cartIndex, cart: cart),
                      ));
                    },
                    radius: Dimensions.radiusDefault,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall, horizontal: Dimensions.paddingSizeSmall),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [

                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            cart.product!.imageFullUrl != null ? Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  child: CustomImageWidget(
                                    image: '${cart.product!.imageFullUrl}',
                                    height: 60, width: 60, fit: BoxFit.cover, isFood: true,
                                  ),
                                ),
                                isAvailable ? const SizedBox() : Positioned(
                                  top: 0, left: 0, bottom: 0, right: 0,
                                  child: Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.radiusSmall), color: Colors.black.withOpacity(0.6)),
                                    child: Text('not_available_now_break'.tr, textAlign: TextAlign.center, style: robotoRegular.copyWith(
                                      color: Colors.white, fontSize: 8,
                                    )),
                                  ),
                                ),
                              ],
                            ) : const SizedBox(),
                            SizedBox(width: cart.product!.imageFullUrl != null ? Dimensions.paddingSizeSmall : 0),

                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                                Row(children: [
                                  Flexible(
                                    child: Text(
                                      cart.product!.name!,
                                      style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                                      maxLines: 2, overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                                  CustomAssetImageWidget(
                                    cart.product!.veg == 0 ? Images.nonVegImage : Images.vegImage,
                                    height: 11, width: 11,
                                  ),

                                  SizedBox(width: cart.product!.isRestaurantHalalActive! && cart.product!.isHalalFood! ? Dimensions.paddingSizeExtraSmall : 0),

                                  cart.product!.isRestaurantHalalActive! && cart.product!.isHalalFood! ? const CustomAssetImageWidget(
                                   Images.halalIcon, height: 13, width: 13) : const SizedBox(),

                                ]),
                                // const SizedBox(height: 2),
                                //
                                // RatingBarWidget(rating: cart.product!.avgRating, size: 12, ratingCount: cart.product!.ratingCount),
                                const SizedBox(height: 5),

                                Wrap(
                                  children: [
                                    Text(
                                      PriceConverter.convertPrice(cart.product!.price, discount: discount, discountType: discountType),
                                      style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall), textDirection: TextDirection.ltr,
                                    ),
                                    SizedBox(width: discount! > 0 ? Dimensions.paddingSizeExtraSmall : 0),

                                    discount > 0 ? Text(
                                      PriceConverter.convertPrice(cart.product!.price), textDirection: TextDirection.ltr,
                                      style: robotoMedium.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall, decoration: TextDecoration.lineThrough),
                                    ) : const SizedBox(),
                                  ],
                                ),

                                addOnText.isNotEmpty ? Padding(
                                  padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                                  child: Row(children: [
                                    // const SizedBox(width: 80),
                                    Text('${'addons'.tr}: ', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
                                    Flexible(child: Text(
                                      addOnText,
                                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                                    )),
                                  ]),
                                ) : const SizedBox(),

                                variationText.isNotEmpty ? Padding(
                                  padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    // const SizedBox(width: 80),
                                    Text('${'variations'.tr}: ', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall)),
                                    Flexible(child: Text(
                                      variationText,
                                      // 'removed from products and image should be small and variation section margin should be improved',
                                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                                    )),
                                  ]),
                                ) : const SizedBox(),

                              ]),
                            ),

                            GetBuilder<CartController>(builder: (cartController) {
                              return Padding(
                                padding: EdgeInsets.only(top: cart.product!.imageFullUrl == null ? Dimensions.paddingSizeSmall-2 : Dimensions.paddingSizeDefault+2),
                                child: Row(children: [

                                  QuantityButton(
                                    onTap: cartController.isLoading ? () {} : () {
                                      if (cart.quantity! > 1) {
                                        cartController.setQuantity(false, cart);
                                      }else {
                                        cartController.removeFromCart(cartIndex);
                                      }
                                    },
                                    isIncrement: false,
                                    showRemoveIcon: cart.quantity! == 1,
                                  ),

                                   AnimatedFlipCounter(
                                    duration: const Duration(milliseconds: 500),
                                    value: cart.quantity!.toDouble(),
                                    textStyle: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
                                  ),

                                  QuantityButton(
                                    onTap: cartController.isLoading ? (){} : () => cartController.setQuantity(true, cart),
                                    isIncrement: true,
                                    color: cartController.isLoading ? Theme.of(context).disabledColor : null,
                                  ),
                                ]),
                              );
                            }),

                          ]),
                          
                          // Tax Breakdown Widget - only show if product has tax
                          if (cart.product!.hasProductTax == 1)
                            ProductTaxBreakdownWidget(product: cart.product!, quantity: cart.quantity!),

                          ResponsiveHelper.isDesktop(context) ? const Padding(
                            padding: EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                            child: Divider(),
                          ) : const SizedBox()

                        ],
                      ),
                    ),
                  )
                ),
              );
            }
          ),
        ),

        isRestaurantOpen ? const SizedBox() : Positioned(
          left: 0, right: 0, bottom: 0, top: 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.radiusDefault),
              color: Theme.of(context).disabledColor.withOpacity(ResponsiveHelper.isDesktop(context) ? 0.1 : 0.3),
            ),
            margin: EdgeInsets.only(bottom: ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeDefault),
          ),
        )
      ],
    );
  }
}

class ProductTaxBreakdownWidget extends StatefulWidget {
  final Product product;
  final int quantity;

  const ProductTaxBreakdownWidget({
    super.key, 
    required this.product,
    required this.quantity,
  });

  @override
  State<ProductTaxBreakdownWidget> createState() => _ProductTaxBreakdownWidgetState();
}

class _ProductTaxBreakdownWidgetState extends State<ProductTaxBreakdownWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // Only calculate tax if has_product_tax is 1
    if (widget.product.hasProductTax != 1) {
      return const SizedBox();
    }

    final basePrice = widget.product.price ?? 0.0;
    double discountedBasePrice = basePrice;
    double sgstAmt = 0.0, cgstAmt = 0.0, igstAmt = 0.0;
    double totalTax = 0.0;
    
    // Apply product discount to get actual base price for tax calculation
    if (widget.product.discount != null && widget.product.discount! > 0) {
      if (widget.product.discountType == 'percent') {
        discountedBasePrice = basePrice - (basePrice * (widget.product.discount! / 100));
      } else if (widget.product.discountType == 'amount') {
        discountedBasePrice = basePrice - widget.product.discount!;
      }
    }
    
    // Apply restaurant discount if applicable
    if (widget.product.restaurantDiscount != null && widget.product.restaurantDiscount! > 0) {
      discountedBasePrice = basePrice - (basePrice * (widget.product.restaurantDiscount! / 100));
    }
    
    // Ensure price doesn't go below zero
    discountedBasePrice = discountedBasePrice < 0 ? 0 : discountedBasePrice;

    // Calculate per-unit tax
    if (widget.product.taxType == 'percent') {
      if (widget.product.igst != null && widget.product.igst! > 0) {
        igstAmt = discountedBasePrice * (widget.product.igst! / 100);
      } else {
        if (widget.product.sgst != null) sgstAmt = discountedBasePrice * (widget.product.sgst! / 100);
        if (widget.product.cgst != null) cgstAmt = discountedBasePrice * (widget.product.cgst! / 100);
      }
      totalTax = sgstAmt + cgstAmt + igstAmt;
    }

    // Calculate total amounts based on quantity
    final totalDiscountedBasePrice = discountedBasePrice * widget.quantity;
    final totalSgstAmt = sgstAmt * widget.quantity;
    final totalCgstAmt = cgstAmt * widget.quantity;
    final totalIgstAmt = igstAmt * widget.quantity;
    final totalTaxAmount = totalTax * widget.quantity;
    final finalPrice = totalDiscountedBasePrice + totalTaxAmount;

    return Container(
      margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        border: Border.all(color: Theme.of(context).disabledColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Collapsible header
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: Theme.of(context).primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                      Text(
                        'Tax Breakdown'.tr,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '₹${totalTaxAmount.toStringAsFixed(2)}',
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Collapsible content
          if (_isExpanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeSmall,
                0,
                Dimensions.paddingSizeSmall,
                Dimensions.paddingSizeSmall,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Base Price'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                      Text(
                        '₹${discountedBasePrice.toStringAsFixed(2)} × ${widget.quantity} = ₹${totalDiscountedBasePrice.toStringAsFixed(2)}',
                        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ),
                  
                  if (totalIgstAmt > 0) ...[
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('IGST (${widget.product.igst}%)', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                        Text(
                          '₹${igstAmt.toStringAsFixed(2)} × ${widget.quantity} = ₹${totalIgstAmt.toStringAsFixed(2)}',
                          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ),
                  ] else ...[
                    if (totalSgstAmt > 0) ...[
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('SGST (${widget.product.sgst}%)', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                          Text(
                            '₹${sgstAmt.toStringAsFixed(2)} × ${widget.quantity} = ₹${totalSgstAmt.toStringAsFixed(2)}',
                            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                    ],
                    
                    if (totalCgstAmt > 0) ...[
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('CGST (${widget.product.cgst}%)', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                          Text(
                            '₹${cgstAmt.toStringAsFixed(2)} × ${widget.quantity} = ₹${totalCgstAmt.toStringAsFixed(2)}',
                            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                    ],
                  ],
                  
                  if (totalTaxAmount > 0) ...[
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Tax'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
                        Text(
                          '₹${totalTaxAmount.toStringAsFixed(2)}',
                          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ),
                  ],
                  
                  const Divider(),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Final Price'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
                      Text(
                        '₹${finalPrice.toStringAsFixed(2)}',
                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

