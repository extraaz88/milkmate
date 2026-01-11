import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_loader_widget.dart';
import 'package:stackfood_multivendor/common/widgets/validate_check.dart';
import 'package:stackfood_multivendor/features/auth/controllers/auth_controller.dart';
import 'package:stackfood_multivendor/features/language/controllers/localization_controller.dart';
import 'package:stackfood_multivendor/features/profile/controllers/profile_controller.dart';
import 'package:stackfood_multivendor/features/profile/domain/models/update_user_model.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/helper/custom_validator.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_button_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_image_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_text_field_widget.dart';
import 'package:stackfood_multivendor/common/widgets/footer_view_widget.dart';
import 'package:stackfood_multivendor/common/widgets/menu_drawer_widget.dart';
import 'package:stackfood_multivendor/common/widgets/not_logged_in_screen.dart';
import 'package:stackfood_multivendor/common/widgets/dairy_animations_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> with TickerProviderStateMixin {
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  JustTheController toolController = JustTheController();
  final ScrollController scrollController = ScrollController();
  bool isPhoneVerified = false;
  bool isEmailVerified = false;
  String? _countryDialCode;
  bool _isPhoneLoading = true;

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _profilePicController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initCall();
  }

  void _initAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _profilePicController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _profilePicController, curve: Curves.easeOutBack),
    );

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _profilePicController.forward();
      }
    });
  }

  void _initCall(){
    AuthController authController  = Get.find<AuthController>();
    String? country = Get.find<SplashController>().configModel?.country;
    _countryDialCode = authController.getUserCountryCode().isNotEmpty 
        ? authController.getUserCountryCode()
        : (country != null ? CountryCode.fromCountryCode(country).dialCode : '+1');

    if(Get.find<AuthController>().isLoggedIn() && Get.find<ProfileController>().userInfoModel == null) {
      Get.find<ProfileController>().getUserInfo();
    }
    Get.find<ProfileController>().getUserInfo();
    Get.find<ProfileController>().initData();
  }

  @override
  void dispose() {
    toolController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _fadeController.dispose();
    _profilePicController.dispose();
    super.dispose();
  }

  void _splitPhoneNumber(String number) async {
    _isPhoneLoading = true;
    try{
      PhoneValid phoneNumber = await CustomValidator.isPhoneValid(number);
      _phoneController.text = phoneNumber.phone.replaceFirst('+${phoneNumber.countryCode}', '');
      _countryDialCode = '+${phoneNumber.countryCode}';
    }catch(_) {}
    setState(() {
      _isPhoneLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = Get.find<AuthController>().isLoggedIn();
    return Scaffold(
      backgroundColor: Theme.of(context).cardColor,
      appBar: CustomAppBarWidget(title: 'update_profile'.tr),
      endDrawer: const MenuDrawerWidget(), endDrawerEnableOpenDragGesture: false,
      body: Column(
        children: [

          GetBuilder<ProfileController>(builder: (profileController) {
            if(profileController.userInfoModel != null && _phoneController.text.isEmpty && _isPhoneLoading) {
              _splitPhoneNumber(profileController.userInfoModel?.phone ?? '');
              _nameController.text = '${profileController.userInfoModel?.fName ?? ''} ${profileController.userInfoModel?.lName ?? ''}';
              _emailController.text = profileController.userInfoModel?.email ?? '';
            }

            return Expanded(
              child: isLoggedIn ? profileController.userInfoModel != null ? ResponsiveHelper.isDesktop(context) ? webView(profileController, isLoggedIn) : FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor.withOpacity(0.05),
                        Theme.of(context).primaryColor.withOpacity(0.02),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(children: [
                    const SizedBox(height: 70),

                    Expanded(
                      child: Stack(clipBehavior: Clip.none, children: [

                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(Dimensions.radiusExtraLarge), 
                              topRight: Radius.circular(Dimensions.radiusExtraLarge),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).primaryColor.withOpacity(0.1), 
                                spreadRadius: 0, 
                                blurRadius: 30, 
                                offset: const Offset(0, -5),
                              ),
                            ],
                          ),
                        child: Column(children: [

                          Expanded(child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            child: Center(child: SizedBox(width: Dimensions.webMaxWidth, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const SizedBox(height: 70),

                              StaggeredListAnimation(
                                index: 0,
                                staggerDelay: 100,
                                child: CustomTextFieldWidget(
                                  titleText: 'enter_name'.tr,
                                  controller: _nameController,
                                  capitalization: TextCapitalization.words,
                                  inputType: TextInputType.name,
                                  focusNode: _nameFocus,
                                  nextFocus: _emailFocus,
                                  prefixIcon: CupertinoIcons.person_alt_circle_fill,
                                  labelText: 'name'.tr,
                                  required: true,
                                  validator: (value) => ValidateCheck.validateEmptyText(value, "please_enter_first_name".tr),
                                ),
                              ),
                              const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

                              !_isPhoneLoading ? StaggeredListAnimation(
                                index: 1,
                                staggerDelay: 100,
                                child: Stack(
                                children: [
                                  CustomTextFieldWidget(
                                    titleText: 'write_phone_number'.tr,
                                    controller: _phoneController,
                                    focusNode: _phoneFocus,
                                    inputType: TextInputType.phone,
                                    prefixIcon: CupertinoIcons.lock_fill,
                                    isEnabled: !(profileController.userInfoModel?.isPhoneVerified ?? false) || profileController.userInfoModel?.phone == null,
                                    fromUpdateProfile: true,
                                    labelText: 'phone'.tr,
                                    required: true,
                                    isPhone: true,
                                    onCountryChanged: (CountryCode countryCode) => _countryDialCode = countryCode.dialCode,
                                    countryDialCode: _countryDialCode ?? Get.find<LocalizationController>().locale.countryCode,
                                    suffixImage: (profileController.userInfoModel?.isPhoneVerified ?? false) ? Images.verifiedIcon : null,
                                  ),

                                  Positioned(
                                    right: 15, top: 15,
                                    child: !(profileController.userInfoModel?.isPhoneVerified ?? false) && (Get.find<SplashController>().configModel?.centralizeLoginSetup?.phoneVerificationStatus ?? false) ? InkWell(
                                      onTap: () async {
                                        if(!(profileController.userInfoModel?.isPhoneVerified ?? false) && (Get.find<SplashController>().configModel?.centralizeLoginSetup?.phoneVerificationStatus ?? false)) {
                                          Get.dialog(CustomLoaderWidget());
                                          await _updateProfile(profileController: profileController, fromButton: false, fromPhone: true);
                                        }
                                      },
                                      child: Image.asset(Images.unVerifiedIcon, height: 20, width: 20, fit: BoxFit.cover),
                                    ) : const SizedBox(),
                                  )
                                  ],
                                ),
                              ) : Center(child: CircularProgressIndicator()),
                              const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

                              StaggeredListAnimation(
                                index: 2,
                                staggerDelay: 100,
                                child: CustomTextFieldWidget(
                                  titleText: 'enter_email'.tr,
                                  controller: _emailController,
                                  focusNode: _emailFocus,
                                  inputType: TextInputType.emailAddress,
                                  prefixIcon: CupertinoIcons.mail_solid,
                                  labelText: 'email'.tr,
                                  required: true,
                                  validator: (value) => ValidateCheck.validateEmail(value),
                                  suffixImage: (profileController.userInfoModel?.isEmailVerified ?? false) && profileController.userInfoModel?.email == _emailController.text
                                      ? Images.verifiedIcon
                                      : (Get.find<SplashController>().configModel?.centralizeLoginSetup?.emailVerificationStatus ?? false)
                                      ? Images.unVerifiedIcon : null,
                                  suffixOnPressed: () async {
                                    if(!(profileController.userInfoModel?.isEmailVerified ?? false) || profileController.userInfoModel?.email != _emailController.text) {
                                      Get.dialog(CustomLoaderWidget());
                                      await _updateProfile(profileController: profileController, fromButton: false, fromPhone: false);
                                    }
                                  },
                                ),
                              ),

                            ]))),
                          )),

                          SafeArea(
                            child: ScaleUpAnimation(
                              delay: 400,
                              child: Container(
                                margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Theme.of(context).primaryColor,
                                      Theme.of(context).primaryColor.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                                      blurRadius: 15,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: CustomButtonWidget(
                                  isLoading: profileController.isLoading,
                                  onPressed: () => _updateProfile(profileController: profileController, fromButton: true, fromPhone: false),
                                  margin: EdgeInsets.zero,
                                  buttonText: 'update'.tr,
                                  color: Colors.transparent,
                                ),
                              ),
                            ),
                          ),

                        ]),
                      ),

                      Positioned(
                        top: -50, left: 0, right: 0,
                        child: Center(
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Theme.of(context).primaryColor.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Stack(children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Theme.of(context).cardColor,
                                      width: 4,
                                    ),
                                  ),
                                  child: ClipOval(child: profileController.pickedFile != null ? GetPlatform.isWeb ? Image.network(
                                    profileController.pickedFile!.path, width: 100, height: 100, fit: BoxFit.cover) : Image.file(
                                    File(profileController.pickedFile!.path), width: 100, height: 100, fit: BoxFit.cover) : CustomImageWidget(
                                    image: '${profileController.userInfoModel?.imageFullUrl ?? ''}',
                                    height: 100, width: 100, fit: BoxFit.cover, placeholder: isLoggedIn ? Images.profilePlaceholder : Images.guestIcon, imageColor: isLoggedIn ? Theme.of(context).hintColor : null,
                                  )),
                                ),

                                Positioned(
                                  bottom: 0, right: 0, top: 0, left: 0,
                                  child: InkWell(
                                    onTap: () => profileController.pickImage(),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.3), 
                                        shape: BoxShape.circle,
                                      ),
                                      child: Container(
                                        margin: const EdgeInsets.all(25),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).primaryColor.withOpacity(0.9),
                                          shape: BoxShape.circle,
                                          border: Border.all(width: 2, color: Colors.white),
                                        ),
                                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                      ),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ),

                    ]),
                  ),

                  ]),
                ),
              ) : const Center(child: CircularProgressIndicator()) : NotLoggedInScreen(callBack: (value){
                _initCall();
                setState(() {});
              }),
            );
          }),
        ],
      ),
    );
  }

  Widget webView(ProfileController profileController, bool isLoggedIn) {
    return SingleChildScrollView(
      controller: scrollController,
      child: FooterViewWidget(
        child: Stack(children: [

          SizedBox(height: 520, width: context.width),

          Container(
            height: 200, width: context.width,
            color: Theme.of(context).primaryColor.withOpacity(0.05),
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
                child: Text('edit_profile'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
              ),
            ),
          ),

          Positioned(
            top: 120, left: 0, right: 0,
            child: Center(
              child: Stack(clipBehavior : Clip.none, children: [

                Container(
                  alignment: Alignment.topCenter,
                  height: 400, width: Dimensions.webMaxWidth,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 10, offset: const Offset(0, 1))],
                  ),
                ),

                Positioned(
                  top: -50, left: 0, right: 0,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Stack(children: [

                      ClipOval(child: profileController.pickedFile != null ? GetPlatform.isWeb ? Image.network(
                        profileController.pickedFile!.path, width: 100, height: 100, fit: BoxFit.cover) : Image.file(
                        File(profileController.pickedFile!.path), width: 100, height: 100, fit: BoxFit.cover) : CustomImageWidget(
                        image: '${profileController.userInfoModel?.imageFullUrl ?? ''}',
                        height: 100, width: 100, fit: BoxFit.cover,
                        placeholder: isLoggedIn ? Images.profilePlaceholder : Images.guestIcon, imageColor: isLoggedIn ? Theme.of(context).hintColor : null,
                      )),

                      Positioned(
                        bottom: 0, right: 0, top: 0, left: 0,
                        child: InkWell(
                          onTap: () => profileController.pickImage(),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3), shape: BoxShape.circle,
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(25),
                              decoration: BoxDecoration(
                                border: Border.all(width: 2, color: Colors.white),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white),
                            ),
                          ),
                        ),
                      ),

                    ]),
                  ),
                ),


                Positioned(
                  top: 80,
                  child: SizedBox(
                    width: Dimensions.webMaxWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 90),
                      child: Column(children: [

                        Row(children: [

                          Expanded(
                            child: CustomTextFieldWidget(
                              titleText: 'enter_name'.tr,
                              controller: _nameController,
                              capitalization: TextCapitalization.words,
                              inputType: TextInputType.name,
                              focusNode: _nameFocus,
                              nextFocus: _emailFocus,
                              prefixIcon: CupertinoIcons.person_alt_circle_fill,
                              labelText: 'name'.tr,
                              required: true,
                              validator: (value) => ValidateCheck.validateEmptyText(value, "first_name_field_is_required".tr),
                            ),
                          ),
                          // const SizedBox(width: Dimensions.paddingSizeLarge),
                          //
                          // Expanded(
                          //   child: CustomTextFieldWidget(
                          //     titleText: 'write_last_name'.tr,
                          //     controller: _lastNameController,
                          //     capitalization: TextCapitalization.words,
                          //     inputType: TextInputType.name,
                          //     focusNode: _lastNameFocus,
                          //     nextFocus: _emailFocus,
                          //     prefixIcon: CupertinoIcons.person_alt_circle_fill,
                          //     labelText: 'last_name'.tr,
                          //     required: true,
                          //     validator: (value) => ValidateCheck.validateEmptyText(value, "last_name_field_is_required".tr),
                          //   ),
                          // ),

                        ]),
                        const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

                        Row(children: [

                          Expanded(
                            child: CustomTextFieldWidget(
                              titleText: 'enter_email'.tr,
                              controller: _emailController,
                              focusNode: _emailFocus,
                              inputType: TextInputType.emailAddress,
                              prefixIcon: CupertinoIcons.mail_solid,
                              labelText: 'email'.tr,
                              required: true,
                              validator: (value) => ValidateCheck.validateEmail(value),
                              suffixImage: (profileController.userInfoModel?.isEmailVerified ?? false) && profileController.userInfoModel?.email == _emailController.text
                                  ? Images.verifiedIcon
                                  : (Get.find<SplashController>().configModel?.centralizeLoginSetup?.emailVerificationStatus ?? false)
                                  ? Images.unVerifiedIcon : null,
                              suffixOnPressed: () {
                                if(!(profileController.userInfoModel?.isEmailVerified ?? false)) {
                                  _updateProfile(profileController: profileController, fromButton: false, fromPhone: false);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeLarge),

                          Expanded(
                            child: Stack(
                              children: [
                                !_isPhoneLoading ? CustomTextFieldWidget(
                                  titleText: 'phone'.tr,
                                  controller: _phoneController,
                                  focusNode: _phoneFocus,
                                  inputType: TextInputType.phone,
                                  isEnabled: !(profileController.userInfoModel?.isPhoneVerified ?? false) || profileController.userInfoModel?.phone == null,
                                  fromUpdateProfile: true,
                                  labelText: 'phone'.tr,
                                  required: true,
                                  isPhone: true,
                                  onCountryChanged: (CountryCode countryCode) => _countryDialCode = countryCode.dialCode,
                                  countryDialCode: _countryDialCode ?? Get.find<LocalizationController>().locale.countryCode,
                                  suffixImage: (profileController.userInfoModel?.isPhoneVerified ?? false) ? Images.verifiedIcon : null,
                                ) : Center(child: CircularProgressIndicator()),

                                Positioned(
                                  right: 10, top: 10,
                                  child: !(profileController.userInfoModel?.isPhoneVerified ?? false) && (Get.find<SplashController>().configModel?.centralizeLoginSetup?.phoneVerificationStatus ?? false) ? InkWell(
                                    onTap: () {
                                      if(!(profileController.userInfoModel?.isPhoneVerified ?? false) && (Get.find<SplashController>().configModel?.centralizeLoginSetup?.phoneVerificationStatus ?? false)) {
                                        _updateProfile(profileController: profileController, fromButton: false, fromPhone: true);
                                      }
                                    },
                                    child: Image.asset(Images.unVerifiedIcon, height: 25, width: 25, fit: BoxFit.cover),
                                  ) : const SizedBox(),
                                ),

                              ],
                            ),
                          ),

                        ]),
                        const SizedBox(height: 100),

                        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          CustomButtonWidget(
                            width: 200,
                            buttonText: 'update_profile'.tr,
                            fontSize: Dimensions.fontSizeDefault,
                            isBold: false,
                            radius: Dimensions.radiusSmall,
                            isLoading: profileController.isLoading,
                            onPressed: () => _updateProfile(profileController: profileController, fromButton: true, fromPhone: false),
                          ),
                        ]),

                      ]),
                    ),
                  ),
                ),

              ]),
            ),
          ),

        ]),
      ),
    );
  }

  Future<void> _updateProfile({required ProfileController profileController, required bool fromButton, required bool fromPhone}) async {
    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    
    if (_countryDialCode == null) {
      showCustomSnackBar('Country code is missing. Please try again.');
      return;
    }
    
    String numberWithCountryCode = _countryDialCode! + phoneNumber;
    PhoneValid phoneValid = await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (name.isEmpty) {
      showCustomSnackBar('enter_your_name'.tr);
    }else if(!phoneValid.isValid) {
      showCustomSnackBar('invalid_phone_number'.tr);
    }else if (email.isEmpty) {
      showCustomSnackBar('enter_email_address'.tr);
    }else if (!GetUtils.isEmail(email)) {
      showCustomSnackBar('enter_a_valid_email_address'.tr);
    }else if (phoneNumber.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    }else if (phoneNumber.length < 6) {
      showCustomSnackBar('enter_a_valid_phone_number'.tr);
    } else {
      UpdateUserModel updatedUser = UpdateUserModel(name: name, email: email, phone: numberWithCountryCode, buttonType: fromButton ? '' : fromPhone ? 'phone' : 'email');
      await profileController.updateUserInfo(updatedUser, Get.find<AuthController>().getUserToken(), fromButton: fromButton);
    }
  }
}
