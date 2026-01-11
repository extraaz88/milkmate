import 'package:stackfood_multivendor/common/widgets/proxy_image_widget.dart';
import 'package:flutter/material.dart';

class CustomImageWidget extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final String placeholder;
  final Color? imageColor;
  final bool isRestaurant;
  final bool isFood;
  final bool isBanner;
  
  const CustomImageWidget({
    super.key, 
    required this.image, 
    this.height, 
    this.width, 
    this.fit = BoxFit.cover, 
    this.placeholder = '', 
    this.imageColor,
    this.isRestaurant = false, 
    this.isFood = false,
    this.isBanner = false
  });

  @override
  Widget build(BuildContext context) {
    return ProxyImageWidget(
      image: image,
      height: height,
      width: width,
      fit: fit,
      placeholder: placeholder,
      imageColor: imageColor,
      isRestaurant: isRestaurant,
      isFood: isFood,
      isBanner: isBanner,
    );
  }
}
