import 'package:stackfood_multivendor/features/home/screens/home_screen.dart';
import 'package:stackfood_multivendor/features/home/widgets/bad_weather_widget.dart';
import 'package:stackfood_multivendor/features/home/widgets/enjoy_off_banner_view_widget.dart';
import 'package:stackfood_multivendor/features/home/widgets/filter_view_widget.dart';
import 'package:stackfood_multivendor/features/home/widgets/highlight_widget_view.dart';
import 'package:stackfood_multivendor/features/home/widgets/order_again_view_widget.dart';
import 'package:stackfood_multivendor/features/home/widgets/refer_banner_view_widget.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/banner_view_widget1.dart';
// import 'package:stackfood_multivendor/features/home/widgets/theme1/banner_view_widget1.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/best_reviewed_item_widget1.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/category_widget1.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/cuisine_widget1.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/item_campaign_widget1.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/near_by_button_widget1.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/popular_item_widget1.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/popular_store_widget1.dart';
import 'package:stackfood_multivendor/features/notification/controllers/notification_controller.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/features/splash/controllers/theme_controller.dart';
import 'package:stackfood_multivendor/features/splash/domain/models/config_model.dart';
import 'package:stackfood_multivendor/features/auth/controllers/auth_controller.dart';
import 'package:stackfood_multivendor/features/location/controllers/location_controller.dart';
import 'package:stackfood_multivendor/helper/address_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/restaurant/controllers/restaurant_controller.dart';
import 'package:stackfood_multivendor/common/models/restaurant_model.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/product_view_widget.dart';
import 'package:stackfood_multivendor/common/widgets/paginated_list_view_widget.dart';
import 'package:stackfood_multivendor/helper/auth_helper.dart';
import 'package:stackfood_multivendor/features/address/controllers/address_controller.dart';
import 'package:stackfood_multivendor/features/category/controllers/category_controller.dart';
import 'package:stackfood_multivendor/common/widgets/custom_image_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_widget.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:stackfood_multivendor/features/home/controllers/home_controller.dart';
import 'package:stackfood_multivendor/common/widgets/proxy_image_widget.dart';
import 'package:stackfood_multivendor/features/search/screens/barcode_scanner_screen.dart';
import 'package:stackfood_multivendor/features/brand/controllers/brand_controller.dart';
import 'package:stackfood_multivendor/features/brand/domain/models/brand_model.dart';
import 'package:stackfood_multivendor/features/search/controllers/search_controller.dart' as app_search;
import 'package:stackfood_multivendor/util/app_constants.dart';

class Theme1HomeScreen extends StatefulWidget {
  final ScrollController scrollController;
  const Theme1HomeScreen({super.key, required this.scrollController});

  @override
  State<Theme1HomeScreen> createState() => _Theme1HomeScreenState();
}

class _Theme1HomeScreenState extends State<Theme1HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _gridScrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    // ThemeController loads theme automatically in constructor
    
    // Use AddressController to get the address list
    if(AuthHelper.isLoggedIn() && !AuthHelper.isGuestLoggedIn()) {
      Get.find<AddressController>().getAddressList();
    }
    
    // Initialize restaurant with ID 10
    Get.find<RestaurantController>().getRestaurantProductList(10, 1, 'all', false);
    Get.find<RestaurantController>().getRestaurantDetails(Restaurant(id: 10));
    
    // Load categories with show loading parameter and force reload
    Get.find<CategoryController>().getCategoryList(true);
    
    // Fetch banner data from server with force reload to ensure fresh images
    Get.find<HomeController>().getBannerList(true);

    // Fetch brand data
    Get.find<BrandController>().getBrandList(true);
    
    if (Get.find<SplashController>().configModel == null) {
      Get.find<SplashController>().getConfigData();
    }
    
    // Add scroll listener for pagination
    widget.scrollController.addListener(_scrollListener);
  }
  
  void _scrollListener() {
    if (widget.scrollController.position.pixels == widget.scrollController.position.maxScrollExtent) {
      final restaurantController = Get.find<RestaurantController>();
      if (restaurantController.restaurantProducts != null && 
          restaurantController.foodPageSize != null && 
          restaurantController.restaurantProducts!.length < restaurantController.foodPageSize!) {
        int currentPage = (restaurantController.foodOffset / 10).ceil();
        restaurantController.showFoodBottomLoader();
        restaurantController.getRestaurantProductList(10, currentPage + 1, restaurantController.type, false);
      }
    }
  }
  
  @override
  void dispose() {
    widget.scrollController.removeListener(_scrollListener);
    _gridScrollController.dispose();
    super.dispose();
  }

  // Get an appropriate icon for a category based on its name
  IconData _getCategoryIcon(String? categoryName) {
    if (categoryName == null) return Icons.category;
    
    String name = categoryName.toLowerCase();
    
    if (name.contains('fruit') || name.contains('veg') || name.contains('produce')) {
      return Icons.eco;
    } else if (name.contains('meat') || name.contains('fish') || name.contains('seafood')) {
      return Icons.set_meal;
    } else if (name.contains('dairy') || name.contains('egg') || name.contains('milk')) {
      return Icons.egg;
    } else if (name.contains('bakery') || name.contains('bread') || name.contains('pastry')) {
      return Icons.bakery_dining;
    } else if (name.contains('drink') || name.contains('beverage') || name.contains('juice')) {
      return Icons.local_drink;
    } else if (name.contains('pantry') || name.contains('grocery') || name.contains('staple')) {
      return Icons.kitchen;
    } else if (name.contains('frozen') || name.contains('cold') || name.contains('ice')) {
      return Icons.ac_unit;
    } else if (name.contains('special') || name.contains('premium')) {
      return Icons.star;
    } else {
      return Icons.category;
    }
  }

  // Build a simple loading indicator for categories
  Widget _buildCategoryShimmer() {
    return Column(
      children: [
        Container(
          height: 60,
          width: 60,
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          ),
          child: Center(
            child: Icon(
              Icons.category,
              color: Colors.grey[400],
              size: 30,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 10,
          width: 50,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          ),
        ),
      ],
    );
  }

  void _openBarcodeScanner(BuildContext context) async {
    final String? barcode = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
    );
    
    if (barcode != null && barcode.isNotEmpty) {
      Get.toNamed(
        RouteHelper.getSearchRoute(),
        arguments: {'barcode': barcode}
      );
    }
  }

  void _openMyList(BuildContext context) {
    if (Get.find<AuthController>().isLoggedIn()) {
      Get.toNamed(RouteHelper.getFavouriteScreen());
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text('login_required'.tr),
          content: Text('please_login_to_access_saved_list'.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('cancel'.tr),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Get.toNamed(RouteHelper.getSignInRoute('saved-list'));
              },
              child: Text('login'.tr),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ConfigModel configModel = Get.find<SplashController>().configModel!;
    bool isLogin = Get.find<AuthController>().isLoggedIn();

    return Stack(
      children: [
        CustomScrollView(
          controller: widget.scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // App Bar
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                color: ResponsiveHelper.isDesktop(context) ? Colors.transparent : Theme.of(context).colorScheme.surface,
                child: Center(child: Container(
            width: Dimensions.webMaxWidth, height: 50, color: Theme.of(context).colorScheme.surface,
            child: Row(children: [
              Expanded(child: InkWell(
                onTap: () => Get.toNamed(RouteHelper.getAccessLocationRoute('home')),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeSmall,
                    horizontal: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeSmall : 0,
                  ),
                  child: GetBuilder<LocationController>(builder: (locationController) {
                    return Row(crossAxisAlignment: CrossAxisAlignment.center, mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          AddressHelper.getAddressFromSharedPref()!.addressType == 'home' ? Icons.home_filled
                              : AddressHelper.getAddressFromSharedPref()!.addressType == 'office' ? Icons.work : Icons.location_on,
                          size: 20, color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            AddressHelper.getAddressFromSharedPref()!.address!,
                            style: robotoRegular.copyWith(
                              color: Theme.of(context).textTheme.bodyLarge!.color, fontSize: Dimensions.fontSizeSmall,
                            ),
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, color: Theme.of(context).textTheme.bodyLarge!.color),
                      ],
                    );
                  }),
                ),
              )),
              InkWell(
                child: GetBuilder<NotificationController>(builder: (notificationController) {
                  return Stack(children: [
                    Icon(Icons.notifications, size: 25, color: Theme.of(context).textTheme.bodyLarge!.color),
                    notificationController.hasNotification ? Positioned(top: 0, right: 0, child: Container(
                      height: 10, width: 10, decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor, shape: BoxShape.circle,
                      border: Border.all(width: 1, color: Theme.of(context).cardColor),
                    ),
                    )) : const SizedBox(),
                  ]);
                }),
                onTap: () => Get.toNamed(RouteHelper.getNotificationRoute()),
              ),
            ]),
          )),
              ),
        ),

        // Search Button
            SliverToBoxAdapter(
              child: Container(
            height: 50, width: Dimensions.webMaxWidth,
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
            child: InkWell(
              onTap: () => Get.toNamed(RouteHelper.getSearchRoute()),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: Colors.grey[Get.isDarkMode ? 800 : 200]!, spreadRadius: 1, blurRadius: 5)],
                ),
                child: Row(children: [
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  Icon(
                    Icons.search, size: 25,
                    color: Theme.of(context).hintColor,
                  ),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  Expanded(child: Text(
                    'search_food_restaurant_or_brand'.tr,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor,
                    ),
                  )),
                  IconButton(
                    onPressed: () => _openBarcodeScanner(context),
                    icon: Icon(
                      Icons.qr_code_scanner,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _openMyList(context),
                    icon: Icon(
                      Icons.favorite,
                      color: Colors.red,
                    ),
                  ),
                ]),
              ),
            ),
              ),
        ),

            // Banner and widgets
        SliverToBoxAdapter(
          child: Center(child: SizedBox(
            width: Dimensions.webMaxWidth,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Custom Food Distribution Banner 
              const BannerViewWidget1(),
              
              const BadWeatherWidget(),
              isLogin ? const OrderAgainViewWidget() : const SizedBox(),
              configModel.mostReviewedFoods == 1 ? const BestReviewedItemWidget1() : const SizedBox(),
              configModel.popularFood == 1 ? const PopularItemWidget1(isPopular: true) : const SizedBox(),
              configModel.newRestaurant == 1 ? const PopularStoreWidget1(isPopular: false) : const SizedBox(),

              // Promotional Offers Section
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  vertical: Dimensions.paddingSizeSmall,
                  horizontal: Dimensions.paddingSizeSmall,
                ),
               
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(15, 15, 15, 10),
                        child: Text(
                          'Wholesale Benefits',
                          style: robotoBold.copyWith(fontSize: ResponsiveHelper.isDesktop(context) ? Dimensions.fontSizeLarge : Dimensions.fontSizeDefault),
                        ),
                      ),
                      Container(
                        height: ResponsiveHelper.isDesktop(context) ? 180 : 
                                ResponsiveHelper.isTab(context) ? 170 : 150,
                        width: double.infinity,
                        padding: EdgeInsets.only(
                          left: ResponsiveHelper.isDesktop(context) ? 15 : 10, 
                          right: ResponsiveHelper.isDesktop(context) ? 15 : 10, 
                          bottom: 5
                        ),
                        child: ListView(
                          physics: const BouncingScrollPhysics(),
                          scrollDirection: Axis.horizontal,
                          children: [
                            // Benefit 1: Direct Supply Chain
                            Container(
                              width: ResponsiveHelper.isDesktop(context) ? 320 : 
                                     ResponsiveHelper.isTab(context) ? 280 : 240,
                              margin: EdgeInsets.only(
                                right: ResponsiveHelper.isDesktop(context) ? 20 : 10
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Theme.of(context).primaryColor.withOpacity(0.8),
                                    Theme.of(context).primaryColor,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    right: -10,
                                    bottom: -10,
                                    child: Icon(
                                      Icons.local_shipping,
                                      size: ResponsiveHelper.isDesktop(context) ? 120 : 
                                            ResponsiveHelper.isTab(context) ? 100 : 80,
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? 16 : 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          ),
                                          child: Text(
                                            'DIRECT SUPPLY',
                                            style: robotoBold.copyWith(
                                              color: Theme.of(context).primaryColor,
                                              fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                       Dimensions.fontSizeLarge : Dimensions.fontSizeLarge,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: ResponsiveHelper.isDesktop(context) ? 12 : 8),
                                        Text(
                                          'Farm to Business',
                                          style: robotoBold.copyWith(
                                            fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                    Dimensions.fontSizeExtraLarge : Dimensions.fontSizeLarge,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          'Cutting out middlemen',
                                          style: robotoRegular.copyWith(
                                            color: Colors.white,
                                            fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                    Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall,
                                          ),
                                        ),
                                        SizedBox(height: ResponsiveHelper.isDesktop(context) ? 12 : 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.3),
                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          ),
                                          child: Text(
                                            'Fresher Products, Better Value',
                                            style: robotoMedium.copyWith(
                                              color: Colors.white,
                                              fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                      Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            // Benefit 2: Bulk Volume Advantage
                            Container(
                              width: ResponsiveHelper.isDesktop(context) ? 320 : 
                                     ResponsiveHelper.isTab(context) ? 280 : 240,
                              margin: EdgeInsets.only(
                                right: ResponsiveHelper.isDesktop(context) ? 20 : 10
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.orange.shade400,
                                    Colors.orange.shade700,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    right: -10,
                                    bottom: -10,
                                    child: Icon(
                                      Icons.inventory_2,
                                      size: ResponsiveHelper.isDesktop(context) ? 120 : 
                                            ResponsiveHelper.isTab(context) ? 100 : 80,
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? 16 : 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          ),
                                          child: Text(
                                            'BULK VOLUME',
                                            style: robotoBold.copyWith(
                                              color: Colors.orange.shade700,
                                              fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                       Dimensions.fontSizeLarge : Dimensions.fontSizeLarge,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: ResponsiveHelper.isDesktop(context) ? 12 : 8),
                                        Text(
                                          'Volume Advantage',
                                          style: robotoBold.copyWith(
                                            fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                    Dimensions.fontSizeExtraLarge : Dimensions.fontSizeLarge,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          'Purchase in quantity',
                                          style: robotoRegular.copyWith(
                                            color: Colors.white,
                                            fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                    Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall,
                                          ),
                                        ),
                                        SizedBox(height: ResponsiveHelper.isDesktop(context) ? 12 : 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.3),
                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          ),
                                          child: Text(
                                            'Consistent Supply & Pricing',
                                            style: robotoMedium.copyWith(
                                              color: Colors.white,
                                              fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                      Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Benefit 3: Quality Assurance
                            Container(
                              width: ResponsiveHelper.isDesktop(context) ? 320 : 
                                     ResponsiveHelper.isTab(context) ? 280 : 240,
                              margin: EdgeInsets.only(
                                right: ResponsiveHelper.isDesktop(context) ? 20 : 10
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.green.shade400,
                                    Colors.green.shade700,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    right: -10,
                                    bottom: -10,
                                    child: SizedBox(
                                      height: ResponsiveHelper.isDesktop(context) ? 120 : 
                                             ResponsiveHelper.isTab(context) ? 100 : 80,
                                      width: ResponsiveHelper.isDesktop(context) ? 120 : 
                                             ResponsiveHelper.isTab(context) ? 100 : 80,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                        child: CustomImageWidget(
                                          image: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb', // Example image URL
                                          fit: BoxFit.cover,
                                          height: ResponsiveHelper.isDesktop(context) ? 120 : 
                                                 ResponsiveHelper.isTab(context) ? 100 : 80,
                                          width: ResponsiveHelper.isDesktop(context) ? 120 : 
                                                 ResponsiveHelper.isTab(context) ? 100 : 80,
                                          placeholder: 'assets/image/placeholder.png',
                                        ),
                                      ),
                                    ),
                                  ),
              Padding(
                                    padding: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? 16 : 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          ),
                                          child: Text(
                                            'PREMIUM QUALITY',
                                            style: robotoBold.copyWith(
                                              color: Colors.green.shade700,
                                              fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                       Dimensions.fontSizeLarge : Dimensions.fontSizeLarge,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: ResponsiveHelper.isDesktop(context) ? 12 : 8),
                                        Text(
                                          'Quality Assurance',
                                          style: robotoBold.copyWith(
                                            fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                    Dimensions.fontSizeExtraLarge : Dimensions.fontSizeLarge,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          'Rigorous quality control',
                                          style: robotoRegular.copyWith(
                                            color: Colors.white,
                                            fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                    Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall,
                                          ),
                                        ),
                                        SizedBox(height: ResponsiveHelper.isDesktop(context) ? 12 : 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.3),
                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                          ),
                                          child: Text(
                                            'Standards You Can Trust',
                                            style: robotoMedium.copyWith(
                                              color: Colors.white,
                                              fontSize: ResponsiveHelper.isDesktop(context) ? 
                                                      Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // // Brand Section
              // Container(
              //   margin: const EdgeInsets.symmetric(
              //     vertical: Dimensions.paddingSizeSmall,
              //     horizontal: Dimensions.paddingSizeSmall,
              //   ),
              //   decoration: BoxDecoration(
              //     color: Theme.of(context).cardColor,
              //     borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //     boxShadow: [
              //       BoxShadow(
              //         color: Colors.grey.withOpacity(0.2),
              //         spreadRadius: 1,
              //         blurRadius: 5,
              //         offset: const Offset(0, 3),
              //       ),
              //     ],
              //   ),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Padding(
              //         padding: const EdgeInsets.fromLTRB(15, 15, 15, 10),
              //         child: Row(
              //           children: [
              //             Expanded(
              //               child: Text(
              //                 'Popular Brands',
              //                 style: robotoBold.copyWith(
              //                   fontSize: ResponsiveHelper.isDesktop(context) 
              //                       ? Dimensions.fontSizeLarge 
              //                       : Dimensions.fontSizeDefault
              //                 ),
              //               ),
              //             ),
              //             InkWell(
              //               onTap: () => Get.toNamed(RouteHelper.getBrandListRoute()),
              //               child: Text(
              //                 'See All',
              //                 style: robotoMedium.copyWith(
              //                   fontSize: Dimensions.fontSizeSmall,
              //                   color: Theme.of(context).primaryColor,
              //                 ),
              //               ),
              //             ),
              //           ],
              //         ),
              //       ),
              //       const SizedBox(height: 5),
              //       GetBuilder<BrandController>(
              //         builder: (brandController) {
              //           return brandController.brandList != null ? 
              //           brandController.brandList!.isNotEmpty ? 
              //           Container(
              //             height: 180,
              //             margin: const EdgeInsets.only(bottom: 15),
              //             width: double.infinity,
              //             child: CarouselSlider.builder(
              //               options: CarouselOptions(
              //                 viewportFraction: ResponsiveHelper.isDesktop(context) ? 0.18 : 
              //                                  ResponsiveHelper.isTab(context) ? 0.25 : 0.38,
              //                 autoPlay: true,
              //                 enlargeCenterPage: true,
              //                 disableCenter: false,
              //                 autoPlayInterval: const Duration(seconds: 4),
              //                 onPageChanged: (index, reason) {
              //                   brandController.setBrandIndex(index);
              //                 },
              //               ),
              //               itemCount: brandController.brandList!.length,
              //               itemBuilder: (context, index, _) {
              //                 return InkWell(
              //                   onTap: () {
              //                     // Fetch the products for this brand using the new API endpoint
              //                     Get.find<BrandController>().getBrandProductsFromAPI(
              //                       brandController.brandList![index].id.toString()
              //                     ).then((response) {
              //                       if (response.statusCode == 200) {
              //                         // Navigate to brand product screen
              //                         Get.toNamed(RouteHelper.getBrandProductRoute(
              //                           brandController.brandList![index].id.toString(),
              //                           brandController.brandList![index].name ?? 'Brand',
              //                         ));
              //                       } else {
              //                         // Show error if API call fails
              //                         ScaffoldMessenger.of(context).showSnackBar(
              //                           SnackBar(
              //                             content: Text('Failed to load brand products. Please try again.'),
              //                             backgroundColor: Colors.red,
              //                           ),
              //                         );
              //                       }
              //                     });
              //                   },
              //                   child: Container(
              //                     width: ResponsiveHelper.isDesktop(context) ? 180 : 150,
              //                     margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              //                     decoration: BoxDecoration(
              //                       color: Theme.of(context).cardColor,
              //                       borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //                       boxShadow: [
              //                         BoxShadow(
              //                           color: Colors.grey.withOpacity(0.2),
              //                           spreadRadius: 1,
              //                           blurRadius: 3,
              //                         ),
              //                       ],
              //                     ),
              //                     child: Column(
              //                       mainAxisAlignment: MainAxisAlignment.center,
              //                       children: [
              //                         // Brand Logo/Image
              //                         Container(
              //                           height: ResponsiveHelper.isDesktop(context) ? 120 : 
              //                                   ResponsiveHelper.isTab(context) ? 115 : 110,
              //                           width: ResponsiveHelper.isDesktop(context) ? 120 : 
              //                                  ResponsiveHelper.isTab(context) ? 115 : 110,
              //                           margin: const EdgeInsets.all(5),
              //                           decoration: BoxDecoration(
              //                             borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //                           ),
              //                           child: ClipRRect(
              //                             borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //                             child: ProxyImageWidget(
              //                               image: brandController.brandList![index].image != null
              //                                   ? '${AppConstants.baseUrl}/storage/app/public/brand/${brandController.brandList![index].image}'
              //                                   : '${AppConstants.baseUrl}/storage/app/public/brand/placeholder.png',
              //                               height: ResponsiveHelper.isDesktop(context) ? 120 : 
              //                                      ResponsiveHelper.isTab(context) ? 115 : 110,
              //                               width: ResponsiveHelper.isDesktop(context) ? 120 : 
              //                                     ResponsiveHelper.isTab(context) ? 115 : 110,
              //                               fit: BoxFit.cover,
              //                             ),
              //                           ),
              //                         ),
              //                         const SizedBox(height: 4),
              //                         // Brand Name
              //                         Padding(
              //                           padding: const EdgeInsets.symmetric(horizontal: 5),
              //                           child: Text(
              //                             brandController.brandList![index].name ?? 'Brand',
              //                             style: robotoMedium.copyWith(
              //                               fontSize: ResponsiveHelper.isDesktop(context) ? 
              //                                       Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall
              //                             ),
              //                             maxLines: 1,
              //                             overflow: TextOverflow.ellipsis,
              //                             textAlign: TextAlign.center,
              //                           ),
              //                         ),
                                      
              //                       ],
              //                     ),
              //                   ),
              //                 );
              //               },
              //             ),
              //           ) : 
              //           Center(child: Padding(
              //             padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              //             child: Text('No brands available', style: robotoMedium),
              //           )) : 
              //           Container(
              //             height: 180,
              //             margin: const EdgeInsets.only(bottom: 15),
              //             child: ListView.builder(
              //               shrinkWrap: true,
              //               scrollDirection: Axis.horizontal,
              //               physics: const BouncingScrollPhysics(),
              //               padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              //               itemCount: 5,
              //               itemBuilder: (context, index) {
              //                 return Container(
              //                   width: ResponsiveHelper.isDesktop(context) ? 180 : 150,
              //                   margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              //                   decoration: BoxDecoration(
              //                     color: Colors.grey[300],
              //                     borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //                   ),
              //                   child: Column(
              //                     mainAxisAlignment: MainAxisAlignment.center,
              //                     children: [
              //                       Container(
              //                         height: ResponsiveHelper.isDesktop(context) ? 120 : 110,
              //                         width: ResponsiveHelper.isDesktop(context) ? 120 : 110,
              //                         decoration: BoxDecoration(
              //                           color: Colors.grey[400],
              //                           borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //                         ),
              //                       ),
              //                       const SizedBox(height: 8),
              //                       Container(
              //                         height: 15,
              //                         width: 80,
              //                         decoration: BoxDecoration(
              //                           color: Colors.grey[400],
              //                           borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //                         ),
              //                       ),
              //                       const SizedBox(height: 5),
              //                       Container(
              //                         height: 10,
              //                         width: 50,
              //                         decoration: BoxDecoration(
              //                           color: Colors.grey[400],
              //                           borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                 );
              //               },
              //             ),
              //           );
              //         },
              //       ),
              //     ],
              //   ),
              // ),
            ]),
              )),
            ),
            
            // // Category Header
            // SliverToBoxAdapter(
            //   child: Container(
            //     width: double.infinity,
            //     margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeSmall),
            //     decoration: BoxDecoration(
            //       color: Theme.of(context).cardColor,
            //       borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            //       boxShadow: [
            //         BoxShadow(
            //           color: Colors.grey.withOpacity(0.2),
            //           spreadRadius: 1,
            //           blurRadius: 5,
            //           offset: const Offset(0, 3),
            //         ),
            //       ],
            //     ),
            //     child: Padding(
            //       padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
            //       child: GetBuilder<CategoryController>(
            //         builder: (categoryController) {
            //           return Column(
            //             crossAxisAlignment: CrossAxisAlignment.stretch,
            //             children: [
            //               // Row(
            //               //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //               //   children: [
            //               //     Expanded(
            //               //       child: Text(
            //               //         'Shop By Categories',
            //               //         style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            //               //       ),
            //               //     ),
            //               //     InkWell(
            //               //       onTap: () => Get.toNamed(RouteHelper.getCategoryRoute()),
            //               //       child: Text(
            //               //         'See All',
            //               //         style: robotoMedium.copyWith(
            //               //           fontSize: Dimensions.fontSizeSmall,
            //               //           color: Theme.of(context).primaryColor,
            //               //         ),
            //               //       ),
            //               //     ),
            //               //   ],
            //               // ),
            //               const SizedBox(height: Dimensions.paddingSizeSmall),
                          
            //               GridView.builder(
            //                 physics: const NeverScrollableScrollPhysics(),
            //                 shrinkWrap: true,
            //                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            //                   crossAxisCount: ResponsiveHelper.isDesktop(context) ? 8 : 
            //                                 ResponsiveHelper.isTab(context) ? 6 : 4,
            //                   childAspectRatio: 0.8,
            //                   crossAxisSpacing: ResponsiveHelper.isDesktop(context) ? 10 : 5,
            //                   mainAxisSpacing: ResponsiveHelper.isDesktop(context) ? 10 : 5,
            //                 ),
            //                 padding: EdgeInsets.fromLTRB(
            //                   Dimensions.paddingSizeSmall,
            //                   Dimensions.paddingSizeSmall,
            //                   Dimensions.paddingSizeSmall,
            //                   Dimensions.paddingSizeDefault,
            //                 ),
            //                 itemCount: categoryController.categoryList != null ? 
            //                   (categoryController.categoryList!.length > (ResponsiveHelper.isDesktop(context) ? 16 : 8) ? 
            //                   (ResponsiveHelper.isDesktop(context) ? 16 : 8) : categoryController.categoryList!.length) : 
            //                   (ResponsiveHelper.isDesktop(context) ? 16 : 8),
            //                 itemBuilder: (context, index) {
            //                   // Show shimmer while loading
            //                   if (categoryController.categoryList == null) {
            //                     return _buildCategoryShimmer();
            //                   }
                              
            //                   // Use real category data if available
            //                   if (categoryController.categoryList!.isNotEmpty) {
            //                   return InkWell(
            //                     onTap: () {
            //                       Get.toNamed(
            //                         RouteHelper.getCategoryProductRoute(
            //                             categoryController.categoryList![index].id, 
            //                             categoryController.categoryList![index].name ?? 'Category',
            //                         ),
            //                       );
            //                     },
            //                     child: Column(
            //                       mainAxisAlignment: MainAxisAlignment.center,
            //                       children: [
            //                         Container(
            //                           height: ResponsiveHelper.isDesktop(context) ? 80 : 
            //                                   ResponsiveHelper.isTab(context) ? 70 : 60,
            //                           width: ResponsiveHelper.isDesktop(context) ? 80 : 
            //                                  ResponsiveHelper.isTab(context) ? 70 : 60,
            //                           margin: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? 8 : 5),
            //                           decoration: BoxDecoration(
            //                               color: Theme.of(context).primaryColor.withOpacity(0.1),
            //                             borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            //                             boxShadow: [
            //                               BoxShadow(
            //                                 color: Colors.grey[Get.isDarkMode ? 800 : 200]!,
            //                                 blurRadius: 5,
            //                                 spreadRadius: 1,
            //                               ),
            //                             ],
            //                           ),
            //                             child: categoryController.categoryList![index].imageFullUrl != null ?
            //                             ClipRRect(
            //                               borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            //                               child: CustomImageWidget(
            //                                 image: categoryController.categoryList![index].imageFullUrl ?? '',
            //                                 fit: BoxFit.cover,
            //                                 height: ResponsiveHelper.isDesktop(context) ? 80 : 
            //                                       ResponsiveHelper.isTab(context) ? 70 : 60,
            //                                 width: ResponsiveHelper.isDesktop(context) ? 80 : 
            //                                      ResponsiveHelper.isTab(context) ? 70 : 60,
            //                                 placeholder: 'assets/image/placeholder.png',
            //                               ),
            //                             ) :
            //                             Icon(
            //                               _getCategoryIcon(categoryController.categoryList![index].name),
            //                             size: ResponsiveHelper.isDesktop(context) ? 40 : 
            //                                  ResponsiveHelper.isTab(context) ? 35 : 30,
            //                               color: Theme.of(context).primaryColor,
            //                           ),
            //                         ),
            //                         const SizedBox(height: 5),
            //                         SizedBox(
            //                           width: ResponsiveHelper.isDesktop(context) ? 90 : 
            //                                  ResponsiveHelper.isTab(context) ? 80 : 75,
            //                           child: Text(
            //                               categoryController.categoryList![index].name ?? 'Category',
            //                             style: robotoMedium.copyWith(
            //                               fontSize: ResponsiveHelper.isDesktop(context) ? 12 : 10
            //                             ),
            //                             maxLines: 2,
            //                             overflow: TextOverflow.ellipsis,
            //                             textAlign: TextAlign.center,
            //                           ),
            //                         ),
            //                       ],
            //                     ),
            //                   );
            //                   } else {
            //                     // Fallback when category list is empty
            //                     return _buildCategoryShimmer();
            //                   }
            //                 },
            //               ),
            //             ],
            //           );
            //         },
            //       ),
            //     ),
            //   ),
            // ),

            // Product Section Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, 15, Dimensions.paddingSizeSmall, 15),
                child: GetBuilder<RestaurantController>(builder: (restaurantController) {
                  return Row(children: [
                    Expanded(
                      child: Text(
                        restaurantController.restaurant != null 
                            ? restaurantController.restaurant!.name ?? 'Trending Products'.tr
                            : 'Trending Products'.tr,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  const FilterViewWidget(),
                  ]);
                }),
              ),
            ),

            // Product Grid
            GetBuilder<RestaurantController>(
              builder: (restaurantController) {
                // Initialize the product list for restaurant ID 10 if not already loaded
                if (restaurantController.restaurantProducts == null) {
                  restaurantController.getRestaurantProductList(10, 1, 'all', false);
                }
                
                if (restaurantController.restaurantProducts != null) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveHelper.isDesktop(context) ? 5 : 
                                      ResponsiveHelper.isTab(context) ? 3 : 2,
                        mainAxisSpacing: Dimensions.paddingSizeSmall,
                        crossAxisSpacing: Dimensions.paddingSizeSmall,
                        mainAxisExtent: ResponsiveHelper.isDesktop(context) ? 260 : 
                                      ResponsiveHelper.isTab(context) ? 250 : 220,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index < restaurantController.restaurantProducts!.length) {
                            return Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                              ),
                              child: ProductWidget(
                                isRestaurant: false,
                                product: restaurantController.restaurantProducts![index],
                                restaurant: null,
                                index: index,
                                length: restaurantController.restaurantProducts!.length,
                                isCampaign: false,
                                inRestaurant: false,
                              ),
                            );
                          } else {
                            return const SizedBox();
                          }
                        },
                        childCount: restaurantController.restaurantProducts!.length,
                      ),
                    ),
                  );
                } else {
                  return SliverToBoxAdapter(
                    child: SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                        ),
                      ),
                    ),
                  );
                }
              },
            ),

            // Loading indicator for pagination
            SliverToBoxAdapter(
              child: GetBuilder<RestaurantController>(builder: (restaurantController) {
                return restaurantController.foodPaginate ? Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                    ),
                  ),
                ) : const SizedBox();
              }),
            ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        ),
        
        // Add the floating category button
        FloatingCategoryButton(
          onCategorySelected: (String categoryId) {
            // When a category is selected from the floating button
            final restaurantController = Get.find<RestaurantController>();
            final categoryController = Get.find<CategoryController>();
            
            // Find the category name for the selected category ID
            String categoryName = 'Selected Category';
            for (var category in categoryController.categoryList ?? []) {
              if (category.id.toString() == categoryId) {
                categoryName = category.name ?? 'Selected Category';
                break;
              }
            }
            
            // Show a short message about the category selection
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Loading $categoryName products...'),
                duration: const Duration(seconds: 1),
                backgroundColor: Theme.of(context).primaryColor,
              ),
            );
            
            restaurantController.setFoodOffset(1);
            restaurantController.clearRestaurantProducts();
            restaurantController.getRestaurantProductList(10, 1, categoryId, true);
          },
        ),
      ],
    );
  }
}

// Adding a FloatingActionButton overlay to the main screen
class FloatingCategoryButton extends StatefulWidget {
  final Function(String) onCategorySelected;
  const FloatingCategoryButton({super.key, required this.onCategorySelected});

  @override
  State<FloatingCategoryButton> createState() => _FloatingCategoryButtonState();
}

class _FloatingCategoryButtonState extends State<FloatingCategoryButton> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryController>(
      builder: (categoryController) {
        return categoryController.categoryList != null ? Positioned(
          bottom: ResponsiveHelper.isDesktop(context) ? 100 : 60,
          right: ResponsiveHelper.isDesktop(context) ? 40 : 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Show categories in a vertical list when expanded
              if (_isExpanded)
                Container(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveHelper.isDesktop(context) ? 12 : 8, 
                    horizontal: ResponsiveHelper.isDesktop(context) ? 8 : 4
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    boxShadow: [BoxShadow(color: Colors.grey[Get.isDarkMode ? 800 : 300]!, blurRadius: 5, spreadRadius: 1)],
                  ),
                  constraints: BoxConstraints(
                    maxHeight: ResponsiveHelper.isDesktop(context) ? 400 : 300,
                    maxWidth: ResponsiveHelper.isDesktop(context) ? 250 : 200,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        categoryController.categoryList!.length > (ResponsiveHelper.isDesktop(context) ? 12 : 8) ? 
                          (ResponsiveHelper.isDesktop(context) ? 12 : 8) : categoryController.categoryList!.length,
                        (index) => InkWell(
                          onTap: () {
                            setState(() => _isExpanded = false);
                            widget.onCategorySelected(categoryController.categoryList![index].id.toString());
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveHelper.isDesktop(context) ? 10 : 8, 
                              horizontal: ResponsiveHelper.isDesktop(context) ? 15 : 12
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                  child: CustomImageWidget(
                                    image: '${categoryController.categoryList![index].imageFullUrl}',
                                    height: ResponsiveHelper.isDesktop(context) ? 30 : 25, 
                                    width: ResponsiveHelper.isDesktop(context) ? 30 : 25, 
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(width: ResponsiveHelper.isDesktop(context) ? 10 : 8),
                                Flexible(
                                  child: Text(
                                    categoryController.categoryList![index].name ?? '',
                                    style: robotoMedium.copyWith(
                                      fontSize: ResponsiveHelper.isDesktop(context) ? 
                                              Dimensions.fontSizeSmall + 1 : Dimensions.fontSizeSmall
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              SizedBox(height: ResponsiveHelper.isDesktop(context) ? 10 : 8),
              // Toggle button
              FloatingActionButton(
                heroTag: 'category_button',
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                backgroundColor: Theme.of(context).primaryColor,
                child: Icon(
                  _isExpanded ? Icons.close : Icons.category_outlined,
                  color: Colors.white,
                  size: ResponsiveHelper.isDesktop(context) ? 28 : 24,
                ),
              ),
            ],
          ),
        ) : const SizedBox();
      },
    );
  }
}
