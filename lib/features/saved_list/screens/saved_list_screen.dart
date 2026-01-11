import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/saved_list/controllers/saved_list_controller.dart';
import 'package:stackfood_multivendor/features/saved_list/widgets/product_item_widget.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/common/widgets/no_data_screen_widget.dart';

class SavedListScreen extends StatefulWidget {
  const SavedListScreen({Key? key}) : super(key: key);

  @override
  State<SavedListScreen> createState() => _SavedListScreenState();
}

class _SavedListScreenState extends State<SavedListScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Get.find<SavedListController>().getSavedItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: 'my_list'.tr,
        isBackButtonExist: true,
      ),
      body: GetBuilder<SavedListController>(
        builder: (controller) {
          return Column(
            children: [
              Container(
                width: Dimensions.webMaxWidth,
                color: Theme.of(context).cardColor,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: Theme.of(context).primaryColor,
                  indicatorWeight: 3,
                  labelColor: Theme.of(context).primaryColor,
                  unselectedLabelColor: Theme.of(context).disabledColor,
                  unselectedLabelStyle: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall),
                  labelStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor),
                  tabs: [
                    Tab(text: 'favorites'.tr),
                    Tab(text: 'frequently_bought'.tr),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Favorites Tab
                    controller.isLoading 
                    ? const Center(child: CircularProgressIndicator())
                    : controller.favoriteItems.isEmpty 
                      ? NoDataScreen(title: 'no_favorite_items_found'.tr)
                      : GridView.builder(
                        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: ResponsiveHelper.isDesktop(context) ? 4 : ResponsiveHelper.isTab(context) ? 3 : 2,
                          childAspectRatio: 0.7,
                          mainAxisSpacing: Dimensions.paddingSizeSmall,
                          crossAxisSpacing: Dimensions.paddingSizeSmall,
                        ),
                        itemCount: controller.favoriteItems.length,
                        itemBuilder: (context, index) {
                          return ProductItemWidget(
                            product: controller.favoriteItems[index],
                            isFavorite: true,
                          );
                        },
                      ),

                    // Frequently Bought Tab
                    controller.isLoading 
                    ? const Center(child: CircularProgressIndicator())
                    : controller.frequentItems.isEmpty 
                      ? NoDataScreen(title: 'no_frequently_bought_items_found'.tr)
                      : GridView.builder(
                        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: ResponsiveHelper.isDesktop(context) ? 4 : ResponsiveHelper.isTab(context) ? 3 : 2,
                          childAspectRatio: 0.7,
                          mainAxisSpacing: Dimensions.paddingSizeSmall,
                          crossAxisSpacing: Dimensions.paddingSizeSmall,
                        ),
                        itemCount: controller.frequentItems.length,
                        itemBuilder: (context, index) {
                          return ProductItemWidget(
                            product: controller.frequentItems[index],
                            isFavorite: false,
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
} 