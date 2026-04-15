import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:lottie/lottie.dart';
import 'package:sampark/Widget/PrimaryButton.dart';
import 'package:package_info_plus/package_info_plus.dart'; 

class UpdatePage extends StatefulWidget {
  const UpdatePage({super.key});

  @override
  State<UpdatePage> createState() => _UpdatePageState();
}

class _UpdatePageState extends State<UpdatePage> {
  // Logic Variables
  double downloadProgress = 0;
  bool isDownloading = false;
  
  // 🔥 DYNAMIC VARIABLES FROM CONTROLLER
  String updateUrl = "https://google.com";
  String releaseNotes = "• Performance improvements\n• Bug fixes";
  String latestVersion = "Update";
  
  // Local installed version
  String localVersion = "Loading...";

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _extractArguments();
    _fetchLocalVersion();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // 🔥 GET.ARGUMENTS SE DATA NIKALNA
  void _extractArguments() {
    if (Get.arguments is Map) {
      updateUrl = Get.arguments['updateUrl'] ?? updateUrl;
      latestVersion = Get.arguments['latestVersion'] ?? latestVersion;
      
      // 🔥 THE MAGIC FIX FOR \n FROM FIREBASE
      if (Get.arguments['releaseNotes'] != null) {
        releaseNotes = Get.arguments['releaseNotes'].toString().replaceAll(r'\n', '\n');
      }
    } else if (Get.arguments is String) {
      updateUrl = Get.arguments; 
    }
  }

  // 🔥 CURRENT APP VERSION NIKALNA
  Future<void> _fetchLocalVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      localVersion = packageInfo.version; 
    });
  }

  // 🔥 NATIVE DOWNLOADING & INSTALLATION LOGIC
  Future<void> startUpdate() async {
    try {
      setState(() {
        isDownloading = true;
      });

      Directory? tempDir = await getExternalStorageDirectory();
      String savePath = "${tempDir!.path}/GupShup_Update.apk";

      await Dio().download(
        updateUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              downloadProgress = (received / total);
            });
          }
        },
      );

      setState(() {
        isDownloading = false;
        downloadProgress = 0;
      });

      await OpenFilex.open(savePath);

    } catch (e) {
      print("Download Error: $e");
      Get.snackbar(
        "Update Failed", 
        "Internet check karein ya thodi der baad try karein.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      setState(() {
        isDownloading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color logoBlue = Color(0xFF3D85C6);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🎨 BG WATERMARK
          Positioned(
            top: -50, right: -50,
            child: Opacity(
              opacity: 0.05,
              child: Image.asset("assets/logo.png", width: 250),
            ),
          ),

          SafeArea(
            // ==========================================
            // 🔥 BULLETPROOF LAYOUT
            // ==========================================
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false, 
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),

                        // 🚀 LOTTIE ANIMATION
                        TweenAnimationBuilder(
                          tween: Tween<double>(begin: 0.8, end: 1.0),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Opacity(
                                opacity: ((value - 0.8) * 5).clamp(0.0, 1.0), 
                                child: Center(
                                  child: SizedBox(
                                    height: 180,
                                    width: 180,
                                    child: Lottie.asset(
                                      "assets/Lottie/update.json",
                                      fit: BoxFit.contain,
                                      repeat: true,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 35),

                        // --- Title ---
                        const Text(
                          "Update Required!",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF111B21),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Shows Local vs Latest Version
                        Text(
                          "v$localVersion ➔ v$latestVersion",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: logoBlue,
                          ),
                        ),

                        const SizedBox(height: 25),

                        // ==========================================
                        // 🔥 DYNAMIC RELEASE NOTES (CLEAN UI)
                        // ==========================================
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade200, width: 1.5),
                          ),
                          constraints: const BoxConstraints(maxHeight: 180), 
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "What's New:",
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black87),
                              ),
                              const SizedBox(height: 10),
                              // 🔥 REMOVED THE UGLY SCROLLBAR LINE, KEPT SMOOTH SCROLLING
                              Expanded(
                                child: SingleChildScrollView(
                                  controller: _scrollController,
                                  physics: const BouncingScrollPhysics(),
                                  child: Text(
                                    releaseNotes, 
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 14,
                                      height: 1.6,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // --- Dynamic Button or Progress Bar ---
                        isDownloading
                            ? Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: downloadProgress,
                                      minHeight: 12,
                                      backgroundColor: Colors.grey.shade200,
                                      color: logoBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 15),
                                  Text(
                                    "Downloading: ${(downloadProgress * 100).toInt()}%",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: logoBlue,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              )
                            : PrimaryButton(
                                btnName: "Update Now", // 🔥 FIXED: Reverted to "Update Now"
                                icon: Icons.system_update_alt_rounded,
                                ontap: () => startUpdate(),
                              ),

                        const SizedBox(height: 30),

                        // --- Footer Credits ---
                        Opacity(
                          opacity: 0.4,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset("assets/logo.png", width: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    "v$localVersion Stable Build", 
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text("🇮🇳 Made for India | Crafted by Sid", style: TextStyle(fontSize: 10)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}