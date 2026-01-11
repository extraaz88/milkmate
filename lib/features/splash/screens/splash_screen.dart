import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:stackfood_multivendor/common/widgets/no_internet_screen_widget.dart';
import 'package:stackfood_multivendor/features/auth/controllers/auth_controller.dart';
import 'package:stackfood_multivendor/features/cart/controllers/cart_controller.dart';
import 'package:stackfood_multivendor/features/favourite/controllers/favourite_controller.dart';
import 'package:stackfood_multivendor/features/language/controllers/localization_controller.dart';
import 'package:stackfood_multivendor/features/notification/domain/models/notification_body_model.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/features/splash/domain/models/deep_link_body.dart';
import 'package:stackfood_multivendor/helper/address_helper.dart';
import 'package:stackfood_multivendor/helper/maintance_helper.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/app_constants.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  final NotificationBodyModel? notificationBody;
  final DeepLinkBody? linkBody;
  const SplashScreen({super.key, required this.notificationBody, required this.linkBody});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final GlobalKey<ScaffoldState> _globalKey = GlobalKey();
  StreamSubscription<List<ConnectivityResult>>? _onConnectivityChanged;

  @override
  void initState() {
    super.initState();

    bool firstTime = true;
    _onConnectivityChanged = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      bool isConnected = result.contains(ConnectivityResult.wifi) || result.contains(ConnectivityResult.mobile);

      if(!firstTime) {
        ScaffoldMessenger.of(Get.context!).hideCurrentSnackBar();
        ScaffoldMessenger.of(Get.context!).showSnackBar(SnackBar(
          backgroundColor: isConnected ? Colors.green : Colors.red,
          duration: Duration(seconds: isConnected ? 3 : 6000),
          content: Text(isConnected ? 'connected'.tr : 'no_connection'.tr, textAlign: TextAlign.center),
        ));
        if(isConnected) {
          _route();
        }
      }

      firstTime = false;
    });

    Get.find<SplashController>().initSharedData();
    if(AddressHelper.getAddressFromSharedPref() != null && (AddressHelper.getAddressFromSharedPref()!.zoneIds == null
        || AddressHelper.getAddressFromSharedPref()!.zoneData == null)) {
      AddressHelper.clearAddressFromSharedPref();
    }
    if(Get.find<AuthController>().isGuestLoggedIn() || Get.find<AuthController>().isLoggedIn()) {
      Get.find<CartController>().getCartDataOnline();
    }
    _route();

  }

  @override
  void dispose() {
    super.dispose();

    _onConnectivityChanged?.cancel();
  }

  void _route() {
    Get.find<SplashController>().getConfigData(handleMaintenanceMode: false).then((isSuccess) {
      if (isSuccess) {
        Timer(const Duration(seconds: 1), () async {
          double? minimumVersion = _getMinimumVersion();
          bool needsUpdate = AppConstants.appVersion < minimumVersion;

          bool isInMaintenance = MaintenanceHelper.isMaintenanceEnable();
          if (needsUpdate || isInMaintenance) {
            Get.offNamed(RouteHelper.getUpdateRoute(needsUpdate));
          } else {
            _handleNavigation();
          }
        });
      } else {
        // Silently handle error and proceed to sign-in after delay
        Timer(const Duration(seconds: 2), () {
          Get.offNamed(RouteHelper.getSignInRoute('splash'));
        });
      }
    }).catchError((error) {
      // Handle any unexpected errors silently
      Timer(const Duration(seconds: 2), () {
        Get.offNamed(RouteHelper.getSignInRoute('splash'));
      });
    });
  }

  double _getMinimumVersion() {
    if (GetPlatform.isAndroid) {
      return Get.find<SplashController>().configModel!.appMinimumVersionAndroid!;
    } else if (GetPlatform.isIOS) {
      return Get.find<SplashController>().configModel!.appMinimumVersionIos!;
    } else {
      return 0;
    }
  }

  void _handleNavigation() async {
    if (widget.notificationBody != null && widget.linkBody == null) {
      _forNotificationRouteProcess();
    } else if (Get.find<AuthController>().isLoggedIn()) {
      _forLoggedInUserRouteProcess();
    } else if (Get.find<SplashController>().showIntro()!) {
      _newlyRegisteredRouteProcess();
    } else {
      // No guest login - directly go to sign in screen
      Get.offNamed(RouteHelper.getSignInRoute('splash'));
    }
  }

  void _forNotificationRouteProcess() {
    if(widget.notificationBody!.notificationType == NotificationType.order) {
      Get.toNamed(RouteHelper.getOrderDetailsRoute(widget.notificationBody!.orderId, fromNotification: true));
    }else if(widget.notificationBody!.notificationType == NotificationType.message) {
      Get.toNamed(RouteHelper.getChatRoute(notificationBody: widget.notificationBody, conversationID: widget.notificationBody!.conversationId, fromNotification: true));
    }else if(widget.notificationBody!.notificationType == NotificationType.block || widget.notificationBody!.notificationType == NotificationType.unblock){
      Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.notification));
    }else if(widget.notificationBody!.notificationType == NotificationType.add_fund || widget.notificationBody!.notificationType == NotificationType.referral_earn || widget.notificationBody!.notificationType == NotificationType.CashBack){
      Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true));
    }else{
      Get.toNamed(RouteHelper.getNotificationRoute(fromNotification: true));
    }
  }

  Future<void> _forLoggedInUserRouteProcess() async {
    try {
      Get.find<AuthController>().updateToken();
      try {
        // Add timeout to prevent splash screen from getting stuck
        await Get.find<FavouriteController>().getFavouriteList().timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            // If timeout occurs, just continue without favourites
          },
        );
      } catch (e) {
        // If any error occurs, just continue silently
      }
      if (AddressHelper.getAddressFromSharedPref() != null) {
        Get.offNamed(RouteHelper.getInitialRoute(fromSplash: true ));
      } else {
        Get.offNamed(RouteHelper.getAccessLocationRoute('splash'));
      }
    } catch (e) {
      // Handle any unexpected errors silently and proceed
      Get.offNamed(RouteHelper.getSignInRoute('splash'));
    }
  }

  void _newlyRegisteredRouteProcess() {
    // Automatically set English as default language and skip language selection screen
    Get.find<LocalizationController>().setLanguage(
      Locale(AppConstants.languages[0].languageCode!, AppConstants.languages[0].countryCode),
    );
    // Navigate directly to onboarding, skipping language selection
    Get.offNamed(RouteHelper.getOnBoardingRoute());
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _globalKey,
      body: GetBuilder<SplashController>(builder: (splashController) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor,
                Theme.of(context).primaryColor.withOpacity(0.8),
                Colors.white,
              ],
            ),
          ),
          child: splashController.hasConnection 
            ? Stack(
                children: [
                  // Animated milk drops background
                  ...List.generate(15, (index) => _MilkDropWidget(
                    delay: Duration(milliseconds: index * 200),
                    left: (index * 60.0) % Get.width,
                  )),
                  
                  // Main content
                  Center(
                    child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
                        // Animated logo with scale effect
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Image.asset(Images.logo, width: 100),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                        // Animated app name
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 20 * (1 - value)),
                                child: Column(
                                  children: [
              Text(
                "MilkMate",
                style: TextStyle(
                                        fontSize: 36,
                  fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 2,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withOpacity(0.3),
                                            offset: const Offset(0, 2),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Fresh Dairy, Delivered Daily",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white.withOpacity(0.9),
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        
                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                        
                        // Loading indicator
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 1200),
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Container(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  strokeWidth: 3,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                ),
              ),
            ],
              )
            : NoInternetScreen(child: SplashScreen(notificationBody: widget.notificationBody, linkBody: widget.linkBody)),
        );
      }),
    );
  }
}

// Animated milk drop widget
class _MilkDropWidget extends StatefulWidget {
  final Duration delay;
  final double left;

  const _MilkDropWidget({
    required this.delay,
    required this.left,
  });

  @override
  State<_MilkDropWidget> createState() => _MilkDropWidgetState();
}

class _MilkDropWidgetState extends State<_MilkDropWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    
    _animation = Tween<double>(begin: -100, end: Get.height + 100).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          left: widget.left,
          top: _animation.value,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
