import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart'; 
import 'package:http/http.dart' as http; 

import 'package:sampark/Controller/ChatController.dart';
import 'package:sampark/Model/UserMode.dart';
import '../../../Config/Images.dart';
import '../../../Controller/ImagePicker.dart';
import '../../../Widget/ImagePickerBottomSeet.dart';
import 'ImagePreviewPage.dart'; 

class TypeMessage extends StatefulWidget {
  final UserModel userModel;
  final Map<String, dynamic>? replyingTo;
  final VoidCallback? onCancelReply;

  const TypeMessage({
    super.key, 
    required this.userModel,
    this.replyingTo,
    this.onCancelReply,
  });

  @override
  State<TypeMessage> createState() => _TypeMessageState();
}

class _TypeMessageState extends State<TypeMessage> with SingleTickerProviderStateMixin {
  final ChatController chatController = Get.put(ChatController());
  final ImagePickerController imagePickerController = Get.put(ImagePickerController());
  final TextEditingController messageController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  
  RxString message = "".obs;
  RxBool showEmoji = false.obs;
  Timer? _debounce;
  StreamSubscription? _imageSubscription;

  final Color logoGreen = const Color(0xFF68B984);
  final Color waIconGrey = const Color(0xFF8596A0);

  RxBool isRecording = false.obs;
  RxBool isUploading = false.obs; 
  RxInt recordDuration = 0.obs;
  Timer? _recordTimer;
  late AnimationController _pulseController;
  final AudioRecorder _audioRecorder = AudioRecorder(); 
  
  RxDouble slideOffset = 0.0.obs;

  bool _isVideoFile(String path) {
    final lowerPath = path.toLowerCase();
    return lowerPath.endsWith('.mp4') || 
           lowerPath.endsWith('.mov') || 
           lowerPath.endsWith('.avi') || 
           lowerPath.endsWith('.mkv');
  }

  @override
  void initState() {
    super.initState();
    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        showEmoji.value = false;
      }
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _imageSubscription = chatController.selectedImagePath.listen((String path) {
      if (path.isNotEmpty) {
         Get.to(() => ImagePreviewPage(
            imagePath: path,
            onSend: (String caption) {
                bool isVideo = _isVideoFile(path);
                
                if (isVideo) {
                  chatController.sendMessage(
                    widget.userModel.id!, 
                    caption, 
                    widget.userModel,
                    replyingTo: widget.replyingTo, 
                  );
                } else {
                  chatController.sendMessage(
                    widget.userModel.id!, 
                    caption, 
                    widget.userModel,
                    replyingTo: widget.replyingTo, 
                  );
                }
                
                if(widget.onCancelReply != null) {
                  widget.onCancelReply!();
                }
            },
         ))?.then((value) {
            chatController.selectedImagePath.value = "";
         });
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _recordTimer?.cancel();
    _pulseController.dispose();
    _audioRecorder.dispose(); 
    _imageSubscription?.cancel(); 
    messageController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    message.value = query;
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    if (query.isNotEmpty) {
      chatController.setTypingStatus(widget.userModel.id!, true);
      _debounce = Timer(const Duration(seconds: 2), () {
        chatController.setTypingStatus(widget.userModel.id!, false);
      });
    } else {
      chatController.setTypingStatus(widget.userModel.id!, false);
    }
  }

  Future<void> _startRecording() async {
    if (message.value.isNotEmpty || isUploading.value) return; 

    try {
      if (await _audioRecorder.hasPermission()) {
        focusNode.unfocus();
        isRecording.value = true;
        slideOffset.value = 0.0; 
        recordDuration.value = 0;
        
        final Directory dir = await getApplicationDocumentsDirectory();
        final String filePath = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: filePath);
        
        _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          recordDuration.value++;
        });
      } else {
        Get.snackbar("Permission Denied", "Please enable microphone access.", backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      if (foundation.kDebugMode) print("Recording Error: $e");
    }
  }

  Future<void> _stopRecording({bool cancel = false}) async {
    if (!isRecording.value) return;
    
    _recordTimer?.cancel();
    isRecording.value = false;
    slideOffset.value = 0.0;
    
    final String? path = await _audioRecorder.stop();
    
    if (cancel) return;
    
    if (recordDuration.value < 1) {
      Get.snackbar("Too Short", "Hold the mic longer to record.", backgroundColor: Colors.black54, colorText: Colors.white, snackPosition: SnackPosition.TOP);
      return;
    }

    if (path != null) {
      isUploading.value = true;
      
      String tempMessageId = await chatController.sendAudioPlaceholder(widget.userModel.id!, widget.userModel, replyingTo: widget.replyingTo);

      String? uploadedUrl = await _uploadToCloudinary(path);
      
      isUploading.value = false; 

      if (uploadedUrl != null && tempMessageId.isNotEmpty) {
        chatController.updateMessageContent(widget.userModel.id!, tempMessageId, "[AUDIO] $uploadedUrl", widget.userModel);
      } else {
        if (tempMessageId.isNotEmpty) {
           // 🔥 SENIOR DEV FIX: Send "audio" as string instead of false
           chatController.deleteMessageForEveryone(widget.userModel.id!, tempMessageId, "audio");
        }
        Get.snackbar("Failed", "Could not upload voice note.", backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    }
  }

  Future<String?> _uploadToCloudinary(String filePath) async {
    try {
      String cloudName = "dhx4btio3"; 
      String uploadPreset = "GUPSHUP"; 

      var uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/video/upload'); 
      var request = http.MultipartRequest('POST', uri);
      
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseData);

      if (response.statusCode == 200) {
        return jsonResponse['secure_url']; 
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  String _formatDuration(int seconds) {
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return "${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  Widget _buildReplyPreview() {
    if (widget.replyingTo == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 68, bottom: 0),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          border: Border(
            top: BorderSide(color: logoGreen.withOpacity(0.4), width: 1.2),
            left: BorderSide(color: logoGreen.withOpacity(0.4), width: 1.2),
            right: BorderSide(color: logoGreen.withOpacity(0.4), width: 1.2),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: const Border(left: BorderSide(color: Colors.green, width: 4)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.replyingTo!['sender'] ?? "Reply to",
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.replyingTo!['text'] ?? "Message",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: widget.onCancelReply,
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(Icons.close, size: 18, color: Colors.grey),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !showEmoji.value,
      onPopInvokedWithResult: (didPop, result) { if (showEmoji.value) showEmoji.value = false; },
      child: SafeArea(
        bottom: true,
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReplyPreview(),

            Container(
              margin: const EdgeInsets.only(left: 10, right: 10, bottom: 10, top: 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white, 
                        borderRadius: widget.replyingTo != null 
                          ? const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))
                          : BorderRadius.circular(30),
                        border: Border.all(color: logoGreen.withOpacity(0.4), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05), 
                            blurRadius: 5, 
                            offset: const Offset(0, 2)
                          )
                        ],
                      ),
                      child: Obx(() => isRecording.value 
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(width: 15),
                                FadeTransition(
                                  opacity: _pulseController,
                                  child: const Icon(Icons.mic, color: Colors.redAccent, size: 22),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _formatDuration(recordDuration.value),
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Color(0xFF111B21)),
                                ),
                                const Spacer(),
                                Opacity(
                                  opacity: (1 - (-slideOffset.value / 100)).clamp(0.0, 1.0),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Text("Slide to cancel", style: TextStyle(color: Colors.grey, fontSize: 14)),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_back_ios_new_rounded, color: Colors.grey, size: 14),
                                      SizedBox(width: 15),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              IconButton(
                                padding: const EdgeInsets.only(bottom: 8, left: 10), 
                                constraints: const BoxConstraints(), 
                                icon: Obx(() => Icon(
                                  showEmoji.value ? Icons.keyboard_rounded : Icons.emoji_emotions_rounded, 
                                  color: showEmoji.value ? waIconGrey : Colors.amber.shade400, 
                                  size: 26
                                )), 
                                onPressed: () async {
                                  if (!showEmoji.value) { 
                                    focusNode.unfocus(); 
                                    await Future.delayed(const Duration(milliseconds: 100)); 
                                  } else { 
                                    focusNode.requestFocus(); 
                                  }
                                  showEmoji.value = !showEmoji.value;
                                }),
                              
                              Expanded(
                                child: TextField(
                                  controller: messageController, 
                                  focusNode: focusNode, 
                                  onChanged: _onSearchChanged, 
                                  minLines: 1, 
                                  maxLines: 5, 
                                  cursorColor: logoGreen,
                                  style: const TextStyle(fontSize: 16),
                                  decoration: const InputDecoration(
                                    hintText: "Message", 
                                    hintStyle: TextStyle(color: Colors.grey),
                                    filled: true,
                                    fillColor: Colors.transparent, 
                                    hoverColor: Colors.transparent,
                                    border: InputBorder.none, 
                                    focusedBorder: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.only(top: 14, bottom: 14, left: 4, right: 4)
                                  )
                                )
                              ),
                              
                              Obx(() => chatController.selectedImagePath.value == "" 
                                ? IconButton(
                                    padding: const EdgeInsets.only(bottom: 8, right: 10), 
                                    constraints: const BoxConstraints(), 
                                    icon: Transform.rotate(
                                      angle: -0.785, 
                                      child: const Icon(
                                        Icons.attach_file_rounded, 
                                        color: Color(0xFF3D85C6), 
                                        size: 26 
                                      ),
                                    ), 
                                    onPressed: () => ImagePickerBottomSheet(context, chatController.selectedImagePath, imagePickerController)
                                  ) 
                                : const SizedBox(width: 10)),
                            ],
                          )
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 8),

                  Obx(() => Transform.translate(
                    offset: Offset(slideOffset.value, 0),
                    child: GestureDetector(
                      onLongPressStart: (_) => isUploading.value ? null : _startRecording(),
                      onLongPressMoveUpdate: (details) {
                        if (isRecording.value) {
                          double newOffset = slideOffset.value + details.localOffsetFromOrigin.dx * 0.1;
                          if (newOffset < 0 && newOffset > -100) {
                            slideOffset.value = newOffset;
                          }
                        }
                      },
                      onLongPressEnd: (_) {
                        if (isUploading.value) return;
                        if (isRecording.value) {
                          if (slideOffset.value < -50) {
                            _stopRecording(cancel: true);
                            Get.snackbar("Cancelled", "Voice note discarded", snackPosition: SnackPosition.TOP, backgroundColor: Colors.black54, colorText: Colors.white, duration: const Duration(seconds: 1));
                          } else {
                            _stopRecording(cancel: false);
                          }
                        }
                      },
                      onTap: () {
                        if (isUploading.value) return; 

                        if (message.value.isNotEmpty) {
                          chatController.sendMessage(
                            widget.userModel.id!, 
                            messageController.text, 
                            widget.userModel, 
                            replyingTo: widget.replyingTo
                          );
                          messageController.clear();
                          message.value = "";
                          chatController.setTypingStatus(widget.userModel.id!, false);
                          if(widget.onCancelReply != null) widget.onCancelReply!();
                        } else {
                          Get.snackbar("Tip", "Hold the mic to record audio. Slide left to cancel.", backgroundColor: Colors.black54, colorText: Colors.white, snackPosition: SnackPosition.TOP);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: isRecording.value ? 60 : 50, 
                        height: isRecording.value ? 60 : 50, 
                        decoration: BoxDecoration(
                          shape: BoxShape.circle, 
                          color: slideOffset.value < -50 ? Colors.redAccent : logoGreen, 
                          boxShadow: [
                            BoxShadow(
                              color: logoGreen.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        ), 
                        child: Center(
                          child: SvgPicture.asset(
                            message.value.isNotEmpty ? AssetsImage.chatSendSvg : AssetsImage.chatMicSvg, 
                            width: isRecording.value ? 28 : 22, 
                            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                          ),
                        ),
                      ),
                    ),
                  )),
                ],
              ),
            ),
            
            Obx(() => Offstage(
              offstage: !showEmoji.value, 
              child: SizedBox(
                height: 280, 
                child: EmojiPicker(
                  textEditingController: messageController, 
                  onEmojiSelected: (category, emoji) => message.value = messageController.text,
                  config: Config(
                    height: 256,
                    checkPlatformCompatibility: true,
                    emojiViewConfig: EmojiViewConfig(
                      backgroundColor: const Color(0xFFF0F2F5),
                      columns: 7,
                      emojiSizeMax: 32 * (foundation.defaultTargetPlatform == foundation.TargetPlatform.iOS ? 1.30 : 1.0),
                    ),
                    categoryViewConfig: const CategoryViewConfig(
                      backgroundColor: Color(0xFFF0F2F5),
                      dividerColor: Colors.transparent,
                    ),
                  ),
                )
              )
            )),
          ],
        ),
      ),
    );
  }
}