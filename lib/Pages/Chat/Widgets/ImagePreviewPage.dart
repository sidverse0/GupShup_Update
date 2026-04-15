import 'dart:io';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:get/get.dart';
import 'package:video_player/video_player.dart'; 

class ImagePreviewPage extends StatefulWidget {
  final String imagePath; 
  final Function(String caption) onSend;

  const ImagePreviewPage({
    super.key,
    required this.imagePath,
    required this.onSend,
  });

  @override
  State<ImagePreviewPage> createState() => _ImagePreviewPageState();
}

class _ImagePreviewPageState extends State<ImagePreviewPage> with WidgetsBindingObserver {
  final TextEditingController captionController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  
  RxBool showEmoji = false.obs;

  final Color sendButtonColor = const Color(0xFF3F51B5); 
  final Color scaffoldBg = const Color(0xFFF7F8FA);
  final Color greyTextColor = const Color(0xFF757575);

  bool isVideo = false;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); 
    
    // 🔥 SENIOR DEV FIX: Synchronous check prevents the "Red Crash Screen"
    String path = widget.imagePath.toLowerCase();
    isVideo = path.endsWith('.mp4') || path.endsWith('.mov') || path.endsWith('.mkv') || path.endsWith('.avi');

    if (isVideo) {
      // Delay initialization so Android has time to resume from gallery
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _initVideoPlayer();
      });
    }

    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        showEmoji.value = false;
      }
    });
  }

  void _initVideoPlayer() {
    _videoController = VideoPlayerController.file(File(widget.imagePath))
      ..initialize().then((_) {
        if (mounted) setState(() {});
      }).catchError((e) {
        if (foundation.kDebugMode) print("Video Init Error: $e");
      });

    // 🔥 SENIOR DEV FIX: Reset Play button when video ends
    _videoController?.addListener(() {
      if (mounted) {
        if (_videoController!.value.isInitialized) {
          if (_videoController!.value.position >= _videoController!.value.duration && _videoController!.value.duration > Duration.zero) {
            if (_videoController!.value.isPlaying) {
              _videoController!.pause();
              _videoController!.seekTo(Duration.zero);
            }
          }
        }
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (_videoController != null && _videoController!.value.isPlaying) {
        _videoController!.pause();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); 
    captionController.dispose();
    focusNode.dispose();
    _videoController?.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.black87),
          onPressed: () {
            Get.back();
          },
        ),
        title: Text(
          isVideo ? "Preview Video" : "Preview Image", 
          style: const TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (showEmoji.value) {
            showEmoji.value = false;
          } else {
            Get.back();
          }
        },
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: isVideo 
                      ? _buildVideoPlayer() 
                      : InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 3.0,
                          child: Image.file(
                            File(widget.imagePath),
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                  ),
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  )
                ],
              ),
              child: SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 52),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F2F5),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(width: 5),
                            IconButton(
                              onPressed: () {
                                if (!showEmoji.value) {
                                  focusNode.unfocus();
                                  Future.delayed(const Duration(milliseconds: 150)).then((value) {
                                    showEmoji.value = true;
                                  });
                                } else {
                                  focusNode.requestFocus();
                                  showEmoji.value = false;
                                }
                              },
                              icon: Obx(() => Icon(
                                showEmoji.value ? Icons.keyboard : Icons.emoji_emotions_outlined,
                                color: greyTextColor,
                                size: 26,
                              )),
                            ),
                            Expanded(
                              child: TextField(
                                controller: captionController,
                                focusNode: focusNode,
                                maxLines: 4,
                                minLines: 1,
                                style: const TextStyle(fontSize: 16, color: Colors.black87),
                                decoration: const InputDecoration(
                                  hintText: "Add a caption...",
                                  hintStyle: TextStyle(color: Color(0xFFA1AAB3), fontSize: 15),
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        widget.onSend(captionController.text.trim());
                        Get.back(); 
                      },
                      child: Container(
                        height: 52,
                        width: 52,
                        decoration: BoxDecoration(
                          color: sendButtonColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: sendButtonColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Obx(() => Offstage(
              offstage: !showEmoji.value,
              child: SizedBox(
                height: 250,
                child: EmojiPicker(
                  onEmojiSelected: (category, emoji) {
                    captionController.text = captionController.text + emoji.emoji;
                    captionController.selection = TextSelection.fromPosition(
                        TextPosition(offset: captionController.text.length));
                  },
                  config: Config(
                    height: 250,
                    checkPlatformCompatibility: true,
                    emojiViewConfig: EmojiViewConfig(
                      backgroundColor: scaffoldBg,
                      columns: 7,
                      emojiSizeMax: 28 * (foundation.defaultTargetPlatform == foundation.TargetPlatform.iOS ? 1.30 : 1.0),
                    ),
                    categoryViewConfig: const CategoryViewConfig(
                      backgroundColor: Colors.white,
                    ),
                    bottomActionBarConfig: const BottomActionBarConfig(enabled: false),
                  ),
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF3F51B5)));
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              _videoController!.value.isPlaying ? _videoController!.pause() : _videoController!.play();
            });
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _videoController!.value.isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ],
    );
  }
}