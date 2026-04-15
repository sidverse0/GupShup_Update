import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Pages/NoConnection/NoConnectionPage.dart'; // Apne folder ka path daalna

class NetworkController extends GetxController {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription _connectivitySubscription;
  RxBool isConnected = true.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    // Jaise hi app khulegi, ye continuous listener chalu ho jayega
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(dynamic result) {
    // Handling different versions of connectivity_plus (List vs Single value)
    bool hasConnection = false;
    if (result is List) {
      hasConnection = result.contains(ConnectivityResult.mobile) || result.contains(ConnectivityResult.wifi);
    } else {
      hasConnection = result == ConnectivityResult.mobile || result == ConnectivityResult.wifi;
    }

    if (!hasConnection) {
      // 🔴 Net Gaya! Wait for 3 seconds (The Buffer Logic)
      _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 3), () {
        if (isConnected.value) {
          isConnected.value = false;
          // Seedha No Connection page pe bhej do
          Get.to(() => const NoConnectionPage(), transition: Transition.cupertinoDialog);
        }
      });
    } else {
      // 🟢 Net Aa Gaya!
      _debounce?.cancel();
      if (!isConnected.value) {
        isConnected.value = true;
        // No connection page automatically band kar do
        Get.back();
        
        Get.snackbar(
          "Restored", 
          "Internet connection is back online!", 
          backgroundColor: const Color(0xFF68B984), 
          colorText: Colors.white, 
          snackPosition: SnackPosition.TOP,
          icon: const Icon(Icons.wifi_rounded, color: Colors.white),
        );
      }
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    _debounce?.cancel();
    super.onClose();
  }
}