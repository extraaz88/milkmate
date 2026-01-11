import 'package:cached_network_image/cached_network_image.dart';
import 'package:stackfood_multivendor/common/widgets/custom_asset_image_widget.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

class ProxyImageWidget extends StatefulWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final String placeholder;
  final Color? imageColor;
  final bool isRestaurant;
  final bool isFood;
  final bool isBanner;
  
  const ProxyImageWidget({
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
  State<ProxyImageWidget> createState() => _ProxyImageWidgetState();
}

class _ProxyImageWidgetState extends State<ProxyImageWidget> {
  bool _isHovered = false;
  late String _proxyImageUrl;

  @override
  void initState() {
    super.initState();
    _updateProxyUrl();
  }

  @override
  void didUpdateWidget(ProxyImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      _updateProxyUrl();
    }
  }

  void _updateProxyUrl() {
    // Parse the original URL to extract the filename or relevant part
    String imageUrl = widget.image;
    
    // If the image URL is empty or null, use a placeholder
    if (imageUrl.isEmpty) {
      String placeholderPath = widget.isRestaurant ? 'restaurant/placeholder.png' : 
                              widget.isFood ? 'product/placeholder.png' : 
                              widget.isBanner ? 'banner/placeholder.png' :
                              'placeholder.png';
      _proxyImageUrl = 'https://live.milkmate.co/storage/app/public/serve-image.php?path=$placeholderPath';
      return;
    }
    
    // Check if the image already contains the full proxy URL
    if (imageUrl.contains('serve-image.php')) {
      _proxyImageUrl = imageUrl;
      return;
    }
    
    // If it's a full URL with http or https
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      // For external URLs, we'll just use them directly
      if (!imageUrl.contains('shreeagencypune.extraaaz.com')) {
        _proxyImageUrl = imageUrl;
      } else {
        // Extract the path from the URL
        Uri uri = Uri.parse(imageUrl);
        List<String> segments = uri.path.split('/');
        int publicIndex = segments.indexOf('public');
        
        if (publicIndex != -1 && publicIndex < segments.length - 1) {
          String relativePath = segments.sublist(publicIndex + 1).join('/');
          _proxyImageUrl = 'https://live.milkmate.co/storage/app/public/serve-image.php?path=$relativePath';
        } else {
          // Fallback to using the original URL
          _proxyImageUrl = imageUrl;
        }
      }
    } 
    // If it appears to be a relative path
    else {
      String folder = widget.isRestaurant ? 'restaurant/' : 
                     widget.isFood ? 'product/' : 
                     widget.isBanner ? 'banner/' :
                     'category/';
      
      // If the imageUrl already contains a folder structure, use it as is
      if (imageUrl.contains('/')) {
        _proxyImageUrl = 'https://live.milkmate.co/storage/app/public/serve-image.php?path=$imageUrl';
      } else {
        // Otherwise, prepend the appropriate folder
        _proxyImageUrl = 'https://live.milkmate.co/storage/app/public/serve-image.php?path=$folder$imageUrl';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      child: AnimatedScale(
        scale: _isHovered ? 1.2 : 1.0,  // Scale to 1.2 when hovered
        duration: const Duration(milliseconds: 300), // Animation duration
        curve: Curves.easeInOut,  // Smooth curve
        child: CachedNetworkImage(
          imageUrl: _proxyImageUrl,
          height: widget.height,
          width: widget.width,
          fit: widget.fit,
          placeholder: (context, url) => CustomAssetImageWidget(
            widget.placeholder.isNotEmpty ? widget.placeholder : 
            widget.isRestaurant ? Images.restaurantPlaceholder : 
            widget.isFood ? Images.foodPlaceholder : Images.placeholderPng,
            height: widget.height,
            width: widget.width,
            fit: widget.fit,
            color: widget.imageColor
          ),
          errorWidget: (context, url, error) {
            return CustomAssetImageWidget(
              widget.placeholder.isNotEmpty ? widget.placeholder : 
              widget.isRestaurant ? Images.restaurantPlaceholder : 
              widget.isFood ? Images.foodPlaceholder : Images.placeholderPng,
              height: widget.height,
              width: widget.width,
              fit: widget.fit,
              color: widget.imageColor
            );
          },
        ),
      ),
    );
  }
} 