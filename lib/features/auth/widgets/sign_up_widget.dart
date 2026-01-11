import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:stackfood_multivendor/common/models/response_model.dart';
import 'package:stackfood_multivendor/common/widgets/validate_check.dart';
import 'package:stackfood_multivendor/features/cart/controllers/cart_controller.dart';
import 'package:stackfood_multivendor/features/language/controllers/localization_controller.dart';
import 'package:stackfood_multivendor/features/profile/controllers/profile_controller.dart';
import 'package:stackfood_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor/features/auth/controllers/auth_controller.dart';
import 'package:stackfood_multivendor/features/auth/domain/models/signup_body_model.dart';
import 'package:stackfood_multivendor/features/auth/screens/sign_in_screen.dart';
import 'package:stackfood_multivendor/features/auth/widgets/trams_conditions_check_box_widget.dart';
import 'package:stackfood_multivendor/helper/custom_validator.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/helper/route_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_button_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignUpWidget extends StatefulWidget {
  const SignUpWidget({super.key});

  @override
  SignUpWidgetState createState() => SignUpWidgetState();
}

class SignUpWidgetState extends State<SignUpWidget> with SingleTickerProviderStateMixin {
  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  final FocusNode _referCodeFocus = FocusNode();
  final TextEditingController _fNameController = TextEditingController();
  final TextEditingController _lNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _referCodeController = TextEditingController();
  String? _countryDialCode;
  GlobalKey<FormState>? _formKeySignUp;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _formKeySignUp = GlobalKey<FormState>();
    _countryDialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode;
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedField(Widget child, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Form(
          key: _formKeySignUp,
          child: Container(
            width: context.width > 700 ? 700 : context.width,
            decoration: context.width > 700 ? BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ) : null,
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? Dimensions.paddingSizeDefault : 0),
            child: GetBuilder<AuthController>(builder: (authController) {
              return Column(mainAxisSize: MainAxisSize.min, children: [

            isDesktop ? Align(
              alignment: Alignment.topRight,
              child: IconButton(onPressed: ()=> Get.back(), icon: const Icon(Icons.clear)),
            ) : const SizedBox(),

            Padding(
              padding: EdgeInsets.all(isDesktop ? Dimensions.paddingSizeExtraLarge : 0),
              child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [

                  isDesktop ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Image.asset(Images.logo, height: 80, width: 120),
                   
                      //Image.asset(Images.logoName, height: 50, width: 120),
                    ]),
                  ) : const SizedBox(),

                  isDesktop ? Align(
                    alignment: Alignment.topLeft,
                    child: Text('sign_up'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
                  ) : const SizedBox(),

                SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeSmall),

                  _buildAnimatedField(
                    Row(children: [
                      Expanded(
                        child: CustomTextFieldWidget(
                          hintText: 'first_name'.tr,
                          labelText: 'first_name'.tr,
                          showLabelText: true,
                          required: true,
                          controller: _fNameController,
                          focusNode: _fNameFocus,
                          nextFocus: _lNameFocus,
                          inputType: TextInputType.name,
                          capitalization: TextCapitalization.words,
                          prefixIcon: CupertinoIcons.person_alt_circle_fill,
                          validator: (value) => ValidateCheck.validateEmptyText(value, "please_enter_first_name".tr),
                        ),
                      ),
                      SizedBox(width: Dimensions.paddingSizeSmall),
                      Expanded(
                        child: CustomTextFieldWidget(
                          hintText: 'last_name'.tr,
                          labelText: 'last_name'.tr,
                          showLabelText: true,
                          required: true,
                          controller: _lNameController,
                          focusNode: _lNameFocus,
                          nextFocus: isDesktop ? _referCodeFocus : _phoneFocus,
                          inputType: TextInputType.name,
                          capitalization: TextCapitalization.words,
                          prefixIcon: CupertinoIcons.person_alt_circle_fill,
                          validator: (value) => ValidateCheck.validateEmptyText(value, "please_enter_last_name".tr),
                        ),
                      ),
                    ]),
                    0,
                  ),
                SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeLarge),

                  _buildAnimatedField(
                    Row(children: [
                      (Get.find<SplashController>().configModel!.refEarningStatus == 1 && isDesktop) ? Expanded(
                        child: CustomTextFieldWidget(
                          hintText: 'refer_code'.tr,
                          labelText: 'refer_code'.tr,
                          showLabelText: true,
                          controller: _referCodeController,
                          focusNode: _referCodeFocus,
                          nextFocus: isDesktop ? _emailFocus : _phoneFocus,
                          // inputAction: TextInputAction.done,
                          inputType: TextInputType.text,
                          capitalization: TextCapitalization.words,
                          prefixImage : Images.referCode,
                          divider: false,
                          prefixSize: 14,
                        ),
                      ) : const SizedBox(),
                      SizedBox(width: Get.find<SplashController>().configModel!.refEarningStatus == 1 && isDesktop ? Dimensions.paddingSizeSmall : 0),
                      
                      Expanded(
                        child: CustomTextFieldWidget(
                          hintText: 'xxx-xxx-xxxxx'.tr,
                          labelText: 'phone'.tr,
                          showLabelText: true,
                          required: true,
                          controller: _phoneController,
                          focusNode: _phoneFocus,
                          nextFocus: isDesktop ? _passwordFocus : _emailFocus,
                          inputType: TextInputType.phone,
                          isPhone: true,
                          onCountryChanged: (CountryCode countryCode) {
                            _countryDialCode = countryCode.dialCode;
                          },
                          countryDialCode: _countryDialCode != null ? CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code
                              : Get.find<LocalizationController>().locale.countryCode,
                          validator: (value) => ValidateCheck.validateEmptyText(value, "please_enter_phone_number".tr),
                        ),
                      ),
                    ]),
                    1,
                  ),
                SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeLarge),

                  _buildAnimatedField(
                    CustomTextFieldWidget(
                      hintText: 'enter_email'.tr,
                      labelText: 'email'.tr,
                      showLabelText: true,
                      required: true,
                      controller: _emailController,
                      focusNode: _emailFocus,
                      nextFocus: _passwordFocus,
                      inputType: TextInputType.emailAddress,
                      prefixIcon: CupertinoIcons.mail_solid,
                      validator: (value) => ValidateCheck.validateEmail(value),
                    ),
                    2,
                  ),
                  SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeLarge),

                  _buildAnimatedField(
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Column(children: [
                          CustomTextFieldWidget(
                            hintText: '8+characters'.tr,
                            labelText: 'password'.tr,
                            showLabelText: true,
                            required: true,
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            nextFocus: _confirmPasswordFocus,
                            inputType: TextInputType.visiblePassword,
                            prefixIcon: Icons.lock,
                            isPassword: true,
                            validator: (value) => ValidateCheck.validateEmptyText(value, "please_enter_password".tr),
                          ),
                        ]),
                      ),
                      SizedBox(width: isDesktop ? Dimensions.paddingSizeSmall : 0),

                      isDesktop ? Expanded(child: CustomTextFieldWidget(
                        hintText: '8+characters'.tr,
                        labelText: 'confirm_password'.tr,
                        showLabelText: true,
                        required: true,
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocus,
                        nextFocus: Get.find<SplashController>().configModel!.refEarningStatus == 1 ? _referCodeFocus : null,
                        inputAction: Get.find<SplashController>().configModel!.refEarningStatus == 1 ? TextInputAction.next : TextInputAction.done,
                        inputType: TextInputType.visiblePassword,
                        prefixIcon: Icons.lock,
                        isPassword: true,
                        onSubmit: (text) => (GetPlatform.isWeb) ? _register(authController, _countryDialCode!) : null,
                        validator: (value) => ValidateCheck.validateConfirmPassword(value, _passwordController.text),
                      )) : const SizedBox()

                    ]),
                    3,
                  ),
                SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeLarge),

                  !isDesktop ? _buildAnimatedField(
                    CustomTextFieldWidget(
                      hintText: '8+characters'.tr,
                      labelText: 'confirm_password'.tr,
                      showLabelText: true,
                      required: true,
                      controller: _confirmPasswordController,
                      focusNode: _confirmPasswordFocus,
                      nextFocus: Get.find<SplashController>().configModel!.refEarningStatus == 1 ? _referCodeFocus : null,
                      inputAction: Get.find<SplashController>().configModel!.refEarningStatus == 1 ? TextInputAction.next : TextInputAction.done,
                      inputType: TextInputType.visiblePassword,
                      prefixIcon: Icons.lock,
                      isPassword: true,
                      onSubmit: (text) => (GetPlatform.isWeb) ? _register(authController, _countryDialCode!) : null,
                      validator: (value) => ValidateCheck.validateConfirmPassword(value, _passwordController.text),
                    ),
                    4,
                  ) : const SizedBox(),
                  SizedBox(height: !isDesktop ? Dimensions.paddingSizeLarge : 0),


                  (Get.find<SplashController>().configModel!.refEarningStatus == 1 && !isDesktop) ? _buildAnimatedField(
                    CustomTextFieldWidget(
                      hintText: 'refer_code'.tr,
                      labelText: 'refer_code'.tr,
                      showLabelText: true,
                      controller: _referCodeController,
                      focusNode: _referCodeFocus,
                      inputAction: TextInputAction.done,
                      inputType: TextInputType.text,
                      capitalization: TextCapitalization.words,
                      prefixImage : Images.referCode,
                      divider: false,
                      prefixSize: 14,
                    ),
                    5,
                  ) : const SizedBox(),
                  SizedBox(height: (Get.find<SplashController>().configModel!.refEarningStatus == 1 && !isDesktop) ? Dimensions.paddingSizeLarge : 0),

                  _buildAnimatedField(
                    TramsConditionsCheckBoxWidget(authController: authController, fromSignUp : true, fromDialog: isDesktop ? true : false),
                    6,
                  ),
                  SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeDefault),

                  _buildAnimatedField(
                    CustomButtonWidget(
                      height: isDesktop ? 50 : null,
                      width:  isDesktop ? 250 : null,
                      radius: isDesktop ? Dimensions.radiusSmall : Dimensions.radiusDefault,
                      isBold: !isDesktop,
                      fontSize: isDesktop ? Dimensions.fontSizeSmall : null,
                      buttonText: 'sign_up'.tr,
                      isLoading: authController.isLoading,
                      onPressed: authController.acceptTerms ? () => _register(authController, _countryDialCode!) : null,
                    ),
                    7,
                  ),
                  SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeDefault),

                  !isDesktop ?  Padding(
                    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('already_have_account'.tr, style: robotoRegular.copyWith(color: Theme.of(context).hintColor)),

                      InkWell(
                        onTap: authController.isLoading ? null : () {
                          if(isDesktop){
                            Get.back();
                            Get.dialog(const SignInScreen(exitFromApp: false, backFromThis: false));
                          }else{
                            if(Get.currentRoute == RouteHelper.signUp) {
                            Get.back();
                            } else {
                              Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.signUp));
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                          child: Text('sign_in'.tr, style: robotoMedium.copyWith(color: Theme.of(context).primaryColor)),
                        ),
                      ),
                    ]),
                  ) : const SizedBox(),

                ]),
            ),
          ]);
        }),
          ),
        ),
      ),
    );
  }

  void _register(AuthController authController, String countryCode) async {

    SignUpBodyModel? signUpModel = await _prepareSignUpBody(countryCode);

    if(signUpModel == null) {
      return;
    } else {
      authController.registration(signUpModel).then((status) async {
        _handleResponse(status, countryCode);
      });
    }
  }

  void _handleResponse(ResponseModel status, String countryCode) {
    if (status.isSuccess) {
      if(ResponsiveHelper.isDesktop(context)) {
        Get.find<CartController>().getCartDataOnline();
      }
      // Skip all verification and proceed directly to main screen
      Get.find<ProfileController>().getUserInfo();
      Get.find<SplashController>().navigateToLocationScreen(RouteHelper.signUp);
      if(ResponsiveHelper.isDesktop(context)) {
        Get.back();
      }
    } else {
      showCustomSnackBar(status.message);
    }
  }

  Future<SignUpBodyModel?> _prepareSignUpBody(String countryCode) async {
    String fName = _fNameController.text.trim();
    String lName = _lNameController.text.trim();
    String email = _emailController.text.trim();
    String number = _phoneController.text.trim();
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();
    String referCode = _referCodeController.text.trim();
    // Hardcoded FSSAI number
    String fssaiNumber = '1234567';

    String numberWithCountryCode = countryCode + number;
    PhoneValid phoneValid = await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (_formKeySignUp!.currentState!.validate()) {
      if (fName.isEmpty) {
        showCustomSnackBar('please_enter_first_name'.tr);
      } else if (lName.isEmpty) {
        showCustomSnackBar('please_enter_last_name'.tr);
      } else if (email.isEmpty) {
        showCustomSnackBar('enter_email_address'.tr);
      } else if (!GetUtils.isEmail(email)) {
        showCustomSnackBar('enter_a_valid_email_address'.tr);
      } else if (number.isEmpty) {
        showCustomSnackBar('enter_phone_number'.tr);
      } else if (!phoneValid.isValid) {
        showCustomSnackBar('invalid_phone_number'.tr);
      } else if (password.isEmpty) {
        showCustomSnackBar('enter_password'.tr);
      } else if (password.length < 8) {
        showCustomSnackBar('password_should_be_8_characters'.tr);
      } else if (password != confirmPassword) {
        showCustomSnackBar('confirm_password_does_not_matched'.tr);
      } else if (referCode.isNotEmpty && referCode.length != 10) {
        showCustomSnackBar('invalid_refer_code'.tr);
      } else {
        SignUpBodyModel signUpBody = SignUpBodyModel(
          fName: fName,
          lName: lName,
          name: '$fName $lName',
          email: email,
          phone: numberWithCountryCode,
          password: password,
          refCode: referCode,
          fssaiNumber: fssaiNumber,
        );
        return signUpBody;
      }
    }
    return null;
  }
}








