import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/features/saved_list/controllers/saved_list_controller.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/helper/price_converter.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:stackfood_multivendor/util/styles.dart';

class ProductItemWidget extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  
  const ProductItemWidget({
    Key? key, 
    required this.product,
    this.isFavorite = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String baseUrl = '${Get.find<SplashController>().configModel?.logoFullUrl?.replaceAll('/storage/app/public/business/', '')}/storage/app/public/product';
    
    return InkWell(
      onTap: () {
        Get.toNamed(
          RouteHelper.getSearchRestaurantProductRoute(product.id),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          boxShadow: [BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1, blurRadius: 5,
          )],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusSmall)),
              child: Image.network(
                '$baseUrl/${product.image}',
                height: 120, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  Images.placeholderPng,
                  height: 120, width: double.infinity, fit: BoxFit.cover,
                ),
              ),
            ),
            isFavorite ? Positioned(
              top: 5, right: 5,
              child: InkWell(
                onTap: () {
                  Get.find<SavedListController>().toggleFavorite(product);
                },
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  ),
                  child: Icon(
                    Icons.favorite,
                    size: 20,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ) : const SizedBox(),
          ]),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    product.name ?? '',
                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  product.restaurantName != null ? Text(
                    product.restaurantName ?? '',
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: Theme.of(context).disabledColor,
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ) : const SizedBox(),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        PriceConverter.convertPrice(product.price ?? 0),
                        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 2,
                          horizontal: Dimensions.paddingSizeExtraSmall,
                        ),
                        decoration: BoxDecoration(
                          color: product.avgRating != null && product.avgRating! > 0 
                            ? Colors.green 
                            : Colors.grey,
                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.star, color: Colors.white, size: 12),
                            SizedBox(width: 2),
                            Text(
                              product.avgRating != null ? product.avgRating!.toStringAsFixed(1) : '0.0',
                              style: robotoRegular.copyWith(
                                color: Colors.white, fontSize: Dimensions.fontSizeExtraSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
} 