import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> with WidgetsBindingObserver {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _hasScanned = false;
  bool _hasPermission = false;
  bool _isChecking = true;
  bool _isFlashOn = false;
  bool _isFrontCamera = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
  }

  Future<void> _checkPermission() async {
    final status = await Permission.camera.status;
    setState(() {
      _hasPermission = status.isGranted;
      _isChecking = false;
    });
    
    if (!_hasPermission) {
      _requestPermission();
    }
  }
  
  Future<void> _requestPermission() async {
    final status = await Permission.camera.request();
    setState(() {
      _hasPermission = status.isGranted;
    });
    
    if (!_hasPermission) {
      showCustomSnackBar('Camera permission is required to scan barcodes'.tr);
    }
  }

  @override
  void dispose() {
    _scannerController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('scan_barcode'.tr),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_hasPermission) 
            IconButton(
              icon: Icon(
                _isFlashOn ? Icons.flash_on : Icons.flash_off,
                color: Theme.of(context).primaryColor,
              ),
              onPressed: () {
                _scannerController.toggleTorch();
                setState(() => _isFlashOn = !_isFlashOn);
              },
            ),
          if (_hasPermission) 
            IconButton(
              icon: Icon(
                _isFrontCamera ? Icons.camera_front : Icons.camera_rear,
                color: Theme.of(context).primaryColor,
              ),
              onPressed: () {
                _scannerController.switchCamera();
                setState(() => _isFrontCamera = !_isFrontCamera);
              },
            ),
        ],
      ),
      body: _isChecking
          ? const Center(child: CircularProgressIndicator())
          : _hasPermission
              ? Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                      child: Text(
                        'point_camera_at_barcode'.tr,
                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: MobileScanner(
                        controller: _scannerController,
                        onDetect: (capture) {
                          final List<Barcode> barcodes = capture.barcodes;
                          for (final barcode in barcodes) {
                            if (!_hasScanned && barcode.rawValue != null) {
                              _hasScanned = true;
                              Navigator.pop(context, barcode.rawValue);
                              break;
                            }
                          }
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Theme.of(context).primaryColor,
                        ),
                        child: Text('cancel'.tr, style: robotoMedium.copyWith(color: Colors.white)),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.no_photography,
                        size: 80,
                        color: Theme.of(context).disabledColor,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),
                      Text(
                        'Camera permission is required to scan barcodes'.tr,
                        style: robotoMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      ElevatedButton(
                        onPressed: _requestPermission,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                        ),
                        child: Text('Grant Permission'.tr, style: robotoMedium.copyWith(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
    );
  }
} 