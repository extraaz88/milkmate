import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/brand/controllers/brand_controller.dart';
import 'package:stackfood_multivendor/features/restaurant/controllers/restaurant_controller.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/common/widgets/footer_view_widget.dart';
import 'package:stackfood_multivendor/common/widgets/no_data_screen_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_widget.dart';
import 'package:stackfood_multivendor/common/widgets/proxy_image_widget.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';

class BrandProductScreen extends StatefulWidget {
  final String? brandID;
  final String? brandName;
  
  const BrandProductScreen({Key? key, required this.brandID, required this.brandName}) : super(key: key);

  @override
  State<BrandProductScreen> createState() => _BrandProductScreenState();
}

class _BrandProductScreenState extends State<BrandProductScreen> {
  final ScrollController scrollController = ScrollController();
  String? _brandImage;
  String? _brandDescription;
  
  @override
  void initState() {
    super.initState();
    
    // Find brand details
    final brandController = Get.find<BrandController>();
    if (brandController.brandList != null) {
      for (var brand in brandController.brandList!) {
        if (brand.id.toString() == widget.brandID) {
          _brandImage = brand.image;
          _brandDescription = brand.description;
          break;
        }
      }
    }
    
    // Use a post-frame callback to avoid calling setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load products using the new API endpoint
      Get.find<BrandController>().getBrandProductsFromAPI(widget.brandID!);
    });
    
    // Legacy code - can be removed if no longer needed
    // Get.find<RestaurantController>().getRestaurantProductList(
    //  10, 1, widget.brandID ?? 'all', true
    // );
    
    // Pagination is handled by the restaurant controller currently
    // This can be updated to use the brand controller's pagination if necessary
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        int pageSize = Get.find<RestaurantController>().foodPageSize ?? 0;
        if (Get.find<RestaurantController>().restaurantProducts != null &&
            Get.find<RestaurantController>().restaurantProducts!.length < pageSize) {
          int page = (Get.find<RestaurantController>().foodOffset / 10).ceil();
          Get.find<RestaurantController>().showFoodBottomLoader();
          Get.find<RestaurantController>().getRestaurantProductList(
            10, page + 1, widget.brandID ?? 'all', false
          );
        }
      }
    });
  }
  
  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: widget.brandName ?? 'brand_products'.tr),
      body: GetBuilder<BrandController>(builder: (brandController) {
        return Column(children: [
          // Brand Header
          if (_brandImage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                        child: ProxyImageWidget(
                          image: '${AppConstants.baseUrl}/storage/app/public/brand/$_brandImage',
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeDefault),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.brandName ?? 'Brand',
                              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (_brandDescription != null && _brandDescription!.isNotEmpty) ...[
                              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                              Text(
                                _brandDescription!,
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Theme.of(context).disabledColor,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Product List
          brandController.isLoading 
            ? Expanded(child: Center(child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
              )))
            : brandController.brandProducts != null && brandController.brandProducts!.isNotEmpty
              ? Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      print('Refreshing brand products...');
                      await brandController.getBrandProductsFromAPI(widget.brandID!);
                      print('Refresh complete. Products count: ${brandController.brandProducts?.length ?? 0}');
                    },
                    child: Scrollbar(
                      controller: scrollController,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: FooterViewWidget(
                          child: SizedBox(
                            width: Dimensions.webMaxWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(10, 15, 10, 10),
                                  child: Text(
                                    '${brandController.brandProducts!.length} ${'products_found'.tr}',
                                    style: robotoMedium.copyWith(
                                      fontSize: Dimensions.fontSizeLarge,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ),
                                GridView.builder(
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveHelper.isDesktop(context) ? 5 : 
                                                  ResponsiveHelper.isTab(context) ? 3 : 2,
                                    mainAxisSpacing: Dimensions.paddingSizeSmall,
                                    crossAxisSpacing: Dimensions.paddingSizeSmall,
                                    mainAxisExtent: ResponsiveHelper.isDesktop(context) ? 260 : 
                                                  ResponsiveHelper.isTab(context) ? 250 : 230,
                                  ),
                                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: brandController.brandProducts!.length,
                                  itemBuilder: (context, index) {
                                    var product = brandController.brandProducts![index];
                                    
                                    // Print product type information for debugging
                                    print("Product at index $index has type: ${product.runtimeType}");
                                    
                                    return Container(
                                      width: double.infinity,
                                      child: ProductWidget(
                                        isRestaurant: false,
                                        product: product,
                                        restaurant: null,
                                        index: index,
                                        length: brandController.brandProducts!.length,
                                        isCampaign: false,
                                        inRestaurant: false,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : Expanded(child: NoDataScreen(title: 'no_products_found'.tr)),
        ]);
      }),
    );
  }
} 