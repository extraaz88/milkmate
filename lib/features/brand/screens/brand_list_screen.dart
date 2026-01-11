import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/brand/controllers/brand_controller.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/common/widgets/footer_view_widget.dart';
import 'package:stackfood_multivendor/common/widgets/no_data_screen_widget.dart';
import 'package:stackfood_multivendor/common/widgets/proxy_image_widget.dart';

class BrandListScreen extends StatefulWidget {
  const BrandListScreen({Key? key}) : super(key: key);

  @override
  State<BrandListScreen> createState() => _BrandListScreenState();
}

class _BrandListScreenState extends State<BrandListScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<BrandController>().getBrandList(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: 'brands'.tr),
      body: GetBuilder<BrandController>(builder: (brandController) {
        return brandController.brandList != null ? brandController.brandList!.isNotEmpty ? RefreshIndicator(
          onRefresh: () async {
            await brandController.getBrandList(true);
          },
          child: Scrollbar(child: SingleChildScrollView(child: FooterViewWidget(
            child: SizedBox(
              width: Dimensions.webMaxWidth,
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: ResponsiveHelper.isDesktop(context) ? 6 : 
                               ResponsiveHelper.isTab(context) ? 4 : 3,
                  mainAxisSpacing: Dimensions.paddingSizeDefault,
                  crossAxisSpacing: Dimensions.paddingSizeDefault,
                  mainAxisExtent: 200, // Increased height
                ),
                itemCount: brandController.brandList!.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      Get.toNamed(RouteHelper.getBrandProductRoute(
                        brandController.brandList![index].id.toString(),
                        brandController.brandList![index].name ?? 'Brand',
                      ));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                        boxShadow: [BoxShadow(
                          color: Colors.grey[Get.isDarkMode ? 800 : 200]!,
                          blurRadius: 5, spreadRadius: 1,
                        )],
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          height: 120, // Increased height
                          width: 120, // Increased width
                          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                            child: ProxyImageWidget(
                              image: brandController.brandList![index].image != null
                                ? '${AppConstants.baseUrl}/storage/app/public/brand/${brandController.brandList![index].image}'
                                : '${AppConstants.baseUrl}/storage/app/public/brand/placeholder.png',
                              height: 120,
                              width: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeSmall),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                          child: Text(
                            brandController.brandList![index].name ?? '',
                            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                            maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                          child: Text(
                            '${brandController.brandList![index].productCount ?? 0} ${'products'.tr}',
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeExtraSmall,
                              color: Theme.of(context).disabledColor,
                            ),
                            maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                          ),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ))),
        ) : NoDataScreen(title: 'no_brand_found'.tr) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
} 