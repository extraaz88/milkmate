import 'package:stackfood_multivendor/features/search/controllers/search_controller.dart' as search;
import 'package:stackfood_multivendor/features/search/widgets/item_view_widget.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/common/models/restaurant_model.dart';
import 'package:stackfood_multivendor/common/widgets/product_widget.dart';
import 'package:stackfood_multivendor/common/widgets/restaurant_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_bottom_sheet_widget.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/features/restaurant/screens/restaurant_screen.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';

class SearchResultWidget extends StatefulWidget {
  final String searchText;
  const SearchResultWidget({super.key, required this.searchText});

  @override
  SearchResultWidgetState createState() => SearchResultWidgetState();
}

class SearchResultWidgetState extends State<SearchResultWidget> with TickerProviderStateMixin {
  TabController? _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<search.SearchController>(builder: (searchController) {
      final screenWidth = MediaQuery.of(context).size.width;
      
      return Scaffold(
        body: SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          child: Center(
            child: SizedBox(
              width: Dimensions.webMaxWidth,
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    searchController.searchResult != null && searchController.searchResult!.isNotEmpty
                        ? Text(
                            'search_results'.tr,
                            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                          )
                        : const SizedBox(),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    
                    // Search Results display
                    searchController.searchResult != null
                        ? searchController.searchResult!.isNotEmpty
                            ? GridView.builder(
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: ResponsiveHelper.isDesktop(context) ? 4 : 2,
                                  childAspectRatio: ResponsiveHelper.isDesktop(context)
                                      ? 0.8
                                      : screenWidth < 400
                                          ? 0.7
                                          : 0.8,
                                  crossAxisSpacing: Dimensions.paddingSizeSmall,
                                  mainAxisSpacing: Dimensions.paddingSizeSmall,
                                ),
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: searchController.searchResult!.length,
                                itemBuilder: (context, index) {
                                  if (searchController.searchIsRestaurant.length > index && 
                                      searchController.searchIsRestaurant[index]) {
                                    // Restaurant results
                                    Restaurant restaurant = searchController.searchResult![index] as Restaurant;
                                    return InkWell(
                                      onTap: () {
                                        if(restaurant.restaurantStatus == 1) {
                                          Get.toNamed(RouteHelper.getRestaurantRoute(restaurant.id), 
                                            arguments: RestaurantScreen(restaurant: restaurant));
                                        } else if(restaurant.restaurantStatus == 0) {
                                          showCustomSnackBar('company_is_not_available'.tr);
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).cardColor,
                                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          boxShadow: [BoxShadow(
                                            color: Colors.grey.withOpacity(0.2),
                                            spreadRadius: 1,
                                            blurRadius: 5,
                                          )],
                                        ),
                                        child: RestaurantWidget(
                                          restaurant: restaurant,
                                        ),
                                      ),
                                    );
                                  } else {
                                    // Product results
                                    Product product = searchController.searchResult![index] as Product;
                                    return InkWell(
                                      onTap: () {
                                        if(product.restaurantStatus == 1) {
                                          ResponsiveHelper.isMobile(context) ? Get.bottomSheet(
                                            ProductBottomSheetWidget(product: product, inRestaurantPage: false, isCampaign: false),
                                            backgroundColor: Colors.transparent, isScrollControlled: true,
                                          ) : Get.dialog(
                                            Dialog(child: ProductBottomSheetWidget(product: product, inRestaurantPage: false)),
                                          );
                                        } else {
                                          showCustomSnackBar('item_is_not_available'.tr);
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).cardColor,
                                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          boxShadow: [BoxShadow(
                                            color: Colors.grey.withOpacity(0.2),
                                            spreadRadius: 1,
                                            blurRadius: 5,
                                          )],
                                        ),
                                        child: ProductWidget(
                                          product: product,
                                          isRestaurant: false,
                                          restaurant: null,
                                          index: index,
                                          length: searchController.searchResult!.length,
                                          isCampaign: false,
                                          inRestaurant: false,
                                        ),
                                      ),
                                    );
                                  }
                                })
                            : Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 200),
                                  child: Text('no_search_results_found'.tr),
                                ),
                              )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 200),
                              child: CircularProgressIndicator(
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
