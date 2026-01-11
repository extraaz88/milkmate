import 'package:carousel_slider/carousel_slider.dart';
import 'package:stackfood_multivendor/features/home/controllers/home_controller.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/features/product/domain/models/basic_campaign_model.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/common/models/restaurant_model.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/common/widgets/custom_image_widget.dart';
import 'package:stackfood_multivendor/common/widgets/proxy_image_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_bottom_sheet_widget.dart';
import 'package:stackfood_multivendor/features/restaurant/screens/restaurant_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'dart:math' as math;

class BannerViewWidget1 extends StatelessWidget {
  const BannerViewWidget1({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(builder: (homeController) {
      List<String?>? bannerList = homeController.bannerImageList;
      List<dynamic>? bannerDataList = homeController.bannerDataList;

      // Use three fixed images for the banner carousel
      final List<String> fixedBannerImages = [
        'https://t4.ftcdn.net/jpg/01/45/60/21/360_F_145602173_05uVexifBuCvWIKvsHGWNuIpPtp5ShkI.jpg',
        'https://upload.wikimedia.org/wikipedia/commons/3/35/DairyProductsGermany.jpg',
        'https://static.toiimg.com/thumb/msid-108571967,width-1280,height-720,imgsize-83482,resizemode-6,overlay-toi_sw,pt-32,y_pad-40/photo.jpg',
      ];

      return (bannerList != null && bannerList.isEmpty) 
          ? const SizedBox() 
          : Container(
        width: MediaQuery.of(context).size.width,
              height: GetPlatform.isDesktop ? 450 : MediaQuery.of(context).size.width * 0.5, // Increased height
              padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
              margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              child: bannerList != null 
                ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CarouselSlider.builder(
                options: CarouselOptions(
                  autoPlay: true,
                  enlargeCenterPage: true,
                  disableCenter: true,
                            viewportFraction: 0.92,
                  autoPlayInterval: const Duration(seconds: 7),
                            autoPlayAnimationDuration: const Duration(milliseconds: 800),
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enlargeFactor: 0.3,
                            scrollDirection: Axis.horizontal,
                  onPageChanged: (index, reason) {
                    homeController.setCurrentIndex(index, true);
                  },
                ),
                itemCount: fixedBannerImages.length,
                itemBuilder: (context, index, _) {
                  return InkWell(
                    onTap: () {
                      if(bannerDataList?[index] is Product) {
                        Product? product = bannerDataList?[index];
                                  ResponsiveHelper.isMobile(context) 
                                    ? showModalBottomSheet(
                                        context: context, 
                                        isScrollControlled: true, 
                                        backgroundColor: Colors.transparent,
                          builder: (con) => ProductBottomSheetWidget(product: product),
                                      ) 
                                    : showDialog(
                                        context: context, 
                                        builder: (con) => Dialog(
                                          child: ProductBottomSheetWidget(product: product)
                                        ),
                                      );
                                } else if(bannerDataList?[index] is Restaurant) {
                        Restaurant restaurant = bannerDataList?[index];
                        Get.toNamed(
                          RouteHelper.getRestaurantRoute(restaurant.id),
                          arguments: RestaurantScreen(restaurant: restaurant),
                        );
                                } else if(bannerDataList?[index] is BasicCampaignModel) {
                        BasicCampaignModel campaign = bannerDataList?[index];
                        Get.toNamed(RouteHelper.getBasicCampaignRoute(campaign));
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey[Get.isDarkMode ? 800 : 200]!,
                                      spreadRadius: 0.5,
                                      blurRadius: 3,
                                      offset: const Offset(0, 2),
                                    )
                                  ],
                      ),
                      child: ClipRRect(
                                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      // Banner image
                                      ProxyImageWidget(
                                        image: fixedBannerImages[index],
                                        fit: BoxFit.cover,
                                        height: GetPlatform.isDesktop ? 450 : MediaQuery.of(context).size.width * 0.5,
                                        placeholder: 'assets/image/placeholder.png',
                                        isBanner: true,
                                      ),
                                      
                                      // Gradient overlay for better visual appearance
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter,
                                            colors: [
                                              Colors.black.withOpacity(0.3),
                                              Colors.transparent,
                                            ],
                                            stops: const [0.0, 0.6],
                                          ),
                                        ),
                                      ),
                                      
                                      // Wholesale value proposition label
                                      Positioned(
                                        bottom: 12,
                                        left: 12,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Theme.of(context).primaryColor,
                                                Theme.of(context).primaryColor.withRed((Theme.of(context).primaryColor.red + 40).clamp(0, 255)),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.3),
                                                blurRadius: 3,
                                                offset: const Offset(0, 2),
                                              )
                                            ]
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              // First line: Primary message
                                              Text(
                                                bannerDataList?[index] is BasicCampaignModel 
                                                  ? (bannerDataList![index] as BasicCampaignModel).title ?? 'PREMIUM WHOLESALE'
                                                  : 'PREMIUM WHOLESALE',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              // Second line: Benefit proposition
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.check_circle,
                                                    color: Colors.white,
                                                    size: 10,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    'High Quality • Direct Supply',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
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

            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                      
                      // Improved indicator style
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: bannerList.map((bnr) {
                int index = bannerList.indexOf(bnr);
                          return Container(
                            width: index == homeController.currentIndex ? 18 : 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: index == homeController.currentIndex 
                                ? Theme.of(context).primaryColor 
                                : Theme.of(context).primaryColor.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(3),
                            ),
                );
              }).toList(),
            ),
          ],
                  )
                : Shimmer(
          duration: const Duration(seconds: 2),
          enabled: bannerList == null,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            color: Colors.grey[300],
                      )
                    ),
        ),
      );
    });
  }
}

class DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gapSize;
  final double dashSize;
  final double rotationAngle;

  const DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
    required this.gapSize,
    required this.dashSize,
    required this.rotationAngle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);
    
    // Save the canvas state
    canvas.save();
    
    // Apply rotation around center
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationAngle);
    canvas.translate(-center.dx, -center.dy);
    
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    
    double startAngle = 0;
    final double sweepAngle = 2 * math.pi * dashSize / (dashSize + gapSize);
    
    while (startAngle < 2 * math.pi) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle + 2 * math.pi * gapSize / (dashSize + gapSize);
    }
    
    // Restore the canvas state
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DashedCirclePainter oldDelegate) {
    return oldDelegate.rotationAngle != rotationAngle ||
           oldDelegate.color != color ||
           oldDelegate.strokeWidth != strokeWidth ||
           oldDelegate.dashSize != dashSize ||
           oldDelegate.gapSize != gapSize;
  }
}
