import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart'; 
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Pages/Chat/Widgets/FullImageViewer.dart';
import 'package:sampark/Pages/Chat/Widgets/FullVideoViewer.dart'; 

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isComming; 
  final String time;
  final String status;
  final String imageUrl;
  final String messageId; 
  
  final String? replyToSender; 
  final String? replyToText;    
  final String? reaction; 

  final VoidCallback onReactionTap; 
  final VoidCallback onReplyDoubleTap; 
  // 🔥 SENIOR DEV FIX: Change bool to String type for smart deletion
  final Function(String mid, String type) onDeleteLongPress; 

  const ChatBubble({
    super.key,
    required this.message,
    required this.isComming,
    required this.time,
    required this.status,
    required this.imageUrl,
    required this.messageId,
    required this.onReactionTap,
    required this.onReplyDoubleTap,
    required this.onDeleteLongPress,
    this.replyToSender,
    this.replyToText,
    this.reaction,
  });

  // 🔥 SENIOR DEV FIX: Accept msgType to pass exact media type
  void _showDeleteDialog(BuildContext context, String msgType) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 40),
            SizedBox(height: 10),
            Text("Delete Message?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Text(
          "Are you sure you want to delete this message forever for everyone?",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              onDeleteLongPress(messageId, msgType);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandSenderBg = Color(0xFFE3F5EB); 
    const Color waReceiverBg = Colors.white;    
    const Color logoBlue = Color(0xFF3D85C6); 
    const Color logoGreen = Color(0xFF68B984);
    const Color waDarkText = Color(0xFF111B21); 

    bool isDeleted = message.contains("🚫");
    String heroTag = "image_${imageUrl}_$time";

    // --- AUDIO LOGIC ---
    bool isUploadingAudio = message.startsWith("[AUDIO_UPLOADING]");
    bool isAudioMessage = message.startsWith("[AUDIO]") && !isUploadingAudio;
    // 🔥 SENIOR DEV FIX: Bulletproof Audio Extract (Re-applied properly)
    String audioUrl = isAudioMessage ? (imageUrl.isNotEmpty ? imageUrl : message.replaceAll("[AUDIO]", "").trim()) : "";

    // --- VIDEO LOGIC ---
    bool isUploadingVideo = message.startsWith("[VIDEO_UPLOADING]");
    bool isVideoMessage = message.startsWith("[VIDEO]") && !isUploadingVideo;
    String videoUrl = isVideoMessage ? imageUrl : "";
    
    // Cloudinary Thumbnail trick (.mp4 -> .jpg)
    String videoThumbnailUrl = "";
    if (videoUrl.isNotEmpty) {
      int lastDotIndex = videoUrl.lastIndexOf('.');
      if (lastDotIndex != -1) {
        videoThumbnailUrl = "${videoUrl.substring(0, lastDotIndex)}.jpg";
      } else {
        videoThumbnailUrl = "$videoUrl.jpg";
      }
    }

    // --- CAPTION LOGIC ---
    String cleanMessage = message;
    if (isUploadingVideo) {
      cleanMessage = message.replaceAll("[VIDEO_UPLOADING]", "").trim();
    } else if (isVideoMessage) {
      cleanMessage = message.replaceAll("[VIDEO]", "").trim();
    } else if (isAudioMessage) {
      cleanMessage = message.replaceAll("[AUDIO]", "").trim();
    }

    bool isLocalFile = imageUrl.isNotEmpty && !imageUrl.startsWith('http') && !imageUrl.startsWith('https');
    File? localImageFile = isLocalFile ? File(imageUrl) : null;
    bool localFileExists = isLocalFile && localImageFile != null && localImageFile.existsSync();

    bool isRenderableImage = imageUrl.isNotEmpty && !isDeleted && !isUploadingVideo && !isVideoMessage && !isAudioMessage;

    // 🔥 SENIOR DEV FIX: Determine exactly what type of message this is for deletion
    String currentMessageType = "text";
    if (isAudioMessage || isUploadingAudio) {
      currentMessageType = "audio";
    } else if (isVideoMessage || isUploadingVideo) {
      currentMessageType = "video";
    } else if (isRenderableImage) {
      currentMessageType = "image";
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: reaction != null && reaction!.isNotEmpty ? 16 : 8, 
        left: 10, 
        right: 10
      ),
      child: Row(
        mainAxisAlignment: isComming ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque, 
              onTap: isDeleted ? null : onReactionTap, 
              onDoubleTap: isDeleted ? null : onReplyDoubleTap, 
              // 🔥 SENIOR DEV FIX: Pass the type to the dialog
              onLongPress: (isDeleted || isComming) ? null : () => _showDeleteDialog(context, currentMessageType), 
              
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    margin: isComming 
                        ? const EdgeInsets.only(right: 40) 
                        : const EdgeInsets.only(left: 40),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75, 
                    ),
                    padding: const EdgeInsets.all(5), 
                    decoration: BoxDecoration(
                      color: isComming ? waReceiverBg : brandSenderBg, 
                      boxShadow: [
                         BoxShadow(
                           color: Colors.black.withOpacity(0.06),
                           blurRadius: 2,
                           offset: const Offset(0, 1), 
                         )
                      ],
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(isComming ? 0 : 15),
                        topRight: Radius.circular(isComming ? 15 : 0),
                        bottomLeft: const Radius.circular(15), 
                        bottomRight: const Radius.circular(15),
                      )
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min, 
                      children: [
                        if (replyToSender != null && replyToSender!.isNotEmpty && !isDeleted)
                          Container(
                            margin: const EdgeInsets.only(bottom: 4, left: 2, right: 2, top: 2),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(10),
                              border: Border(
                                left: BorderSide(color: isComming ? logoBlue : logoGreen, width: 4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min, 
                              children: [
                                Text(
                                  replyToSender == "You" ? "You" : replyToSender!,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isComming ? logoBlue : logoGreen),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  replyToText != null && replyToText!.startsWith("[AUDIO]") ? "🎙️ Voice Message" 
                                  : replyToText != null && replyToText!.startsWith("[VIDEO]") ? "🎥 Video"
                                  : replyToText ?? "",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                                )
                              ],
                            ),
                          ),

                        // --- 🖼️ IMAGE CONTENT UI ---
                        if (isRenderableImage)
                          Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: GestureDetector(
                              onTap: () {
                                Get.to(() => FullImageViewer(imageUrl: imageUrl, heroTag: heroTag));
                              },
                              child: Hero(
                                tag: heroTag, 
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxHeight: 280),
                                    child: isLocalFile 
                                        ? (localFileExists 
                                            ? Image.file(
                                                localImageFile!,
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                                gaplessPlayback: true, 
                                              )
                                            : Container(
                                                height: 200, width: double.infinity,
                                                color: Colors.grey.shade300,
                                                child: const Center(child: CircularProgressIndicator()),
                                              ))
                                        : CachedNetworkImage(
                                            imageUrl: imageUrl,
                                            fit: BoxFit.cover, 
                                            width: double.infinity,
                                            cacheKey: imageUrl, 
                                            fadeInDuration: Duration.zero, 
                                            fadeOutDuration: Duration.zero, 
                                            placeholder: (context, url) => Container(
                                              height: 200, width: double.infinity,
                                              color: const Color(0xFFE8E8E8),
                                              child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: logoGreen)),
                                            ),
                                            errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // --- ⏳ UPLOADING VIDEO UI ---
                        if (isUploadingVideo && !isDeleted)
                          Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 250,
                                width: double.infinity, 
                                color: Colors.grey.shade800,
                                child: const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(color: logoGreen, strokeWidth: 3),
                                      SizedBox(height: 15),
                                      Text("Uploading Video...", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // --- 🎥 REAL VIDEO UI ---
                        if (isVideoMessage && !isDeleted)
                          Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: GestureDetector(
                              onTap: () {
                                Get.to(() => FullVideoViewer(videoUrl: videoUrl));
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(maxHeight: 280),
                                      child: CachedNetworkImage(
                                        imageUrl: videoThumbnailUrl, 
                                        fit: BoxFit.cover, 
                                        width: double.infinity,
                                        fadeInDuration: Duration.zero, 
                                        fadeOutDuration: Duration.zero, 
                                        placeholder: (context, url) => Container(
                                          height: 200, width: double.infinity,
                                          color: const Color(0xFFE8E8E8),
                                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: logoGreen)),
                                        ),
                                        errorWidget: (context, url, error) => Container(
                                          height: 200, width: double.infinity,
                                          color: Colors.black87,
                                          child: const Icon(Icons.videocam_off_rounded, color: Colors.white54, size: 40)
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.5),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        // --- 🎙️ AUDIO / UPLOADING / 📝 TEXT CONTENT ---
                        Padding(
                          padding: const EdgeInsets.only(left: 6, right: 6, top: 4, bottom: 2),
                          child: isUploadingAudio && !isDeleted
                              ? GestureDetector(
                                  onTap: () {}, 
                                  child: Column(
                                    crossAxisAlignment: isComming ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        width: 200, 
                                        padding: const EdgeInsets.symmetric(vertical: 2),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 40,
                                              height: 40,
                                              child: Padding(
                                                padding: const EdgeInsets.all(10.0),
                                                child: CircularProgressIndicator(
                                                  color: isComming ? logoGreen : logoBlue, 
                                                  strokeWidth: 2.5
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  SliderTheme(
                                                    data: SliderTheme.of(context).copyWith(
                                                      trackHeight: 3.0,
                                                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 0.0), 
                                                      activeTrackColor: Colors.grey.shade400,
                                                      inactiveTrackColor: Colors.grey.shade300,
                                                      trackShape: const RectangularSliderTrackShape(), 
                                                    ),
                                                    child: SizedBox(
                                                      height: 24, 
                                                      child: Slider(min: 0, max: 1, value: 0, onChanged: (v){}),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.only(left: 8.0),
                                                    child: Text(
                                                      "00:00",
                                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            time,
                                            style: TextStyle(color: Colors.grey.shade500, fontSize: 10, fontWeight: FontWeight.w500),
                                          ),
                                          if (!isComming && !isDeleted) ...[
                                            const SizedBox(width: 4),
                                            Icon(Icons.access_time, color: Colors.grey.shade400, size: 12),
                                          ]
                                        ],
                                      ),
                                    ],
                                  ),
                                )
                              : isAudioMessage && !isDeleted 
                                  ? GestureDetector(
                                      onTap: () {}, 
                                      child: Column(
                                        crossAxisAlignment: isComming ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                                        children: [
                                          AudioPlayerWidget(audioUrl: audioUrl, isComming: isComming),
                                          const SizedBox(height: 2),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                time,
                                                style: TextStyle(color: Colors.grey.shade500, fontSize: 10, fontWeight: FontWeight.w500),
                                              ),
                                              if (!isComming && !isDeleted) ...[
                                                const SizedBox(width: 4),
                                                SvgPicture.asset(
                                                  AssetsImage.chatStatusSvg,
                                                  colorFilter: ColorFilter.mode(
                                                    status == "read" ? logoBlue : Colors.grey.shade400, 
                                                    BlendMode.srcIn,
                                                  ),
                                                  width: 14,
                                                ),
                                              ]
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                                  // 📝 TEXT & CAPTION
                                  : Wrap(
                                      alignment: WrapAlignment.end,
                                      crossAxisAlignment: WrapCrossAlignment.end,
                                      spacing: 10,
                                      runSpacing: 4,
                                      children: [
                                        if (cleanMessage.isNotEmpty)
                                          Text(
                                            cleanMessage, // 🔥 Clean text without tag!
                                            style: TextStyle(
                                              fontSize: 15, 
                                              color: isDeleted ? Colors.grey : waDarkText,
                                              fontStyle: isDeleted ? FontStyle.italic : FontStyle.normal,
                                            ),
                                          ),
                                        
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              time,
                                              style: TextStyle(color: Colors.grey.shade500, fontSize: 10, fontWeight: FontWeight.w500),
                                            ),
                                            if (!isComming && !isDeleted) ...[
                                              const SizedBox(width: 4),
                                              SvgPicture.asset(
                                                AssetsImage.chatStatusSvg,
                                                colorFilter: ColorFilter.mode(
                                                  status == "read" ? logoBlue : Colors.grey.shade400, 
                                                  BlendMode.srcIn,
                                                ),
                                                width: 14,
                                              ),
                                            ]
                                          ],
                                        ),
                                      ],
                                    ),
                        ),
                      ],
                    ),
                  ),
                  
                  if (reaction != null && reaction!.isNotEmpty && !isDeleted)
                    Positioned(
                      bottom: -10, 
                      right: isComming ? 10 : null, 
                      left: !isComming ? 10 : null, 
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4, offset: const Offset(0, 2))],
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(reaction!, style: const TextStyle(fontSize: 13)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 🔥 SENIOR DEV: NATIVE AUDIO PLAYER WIDGET
// ==========================================
class AudioPlayerWidget extends StatefulWidget {
  final String audioUrl;
  final bool isComming;

  const AudioPlayerWidget({super.key, required this.audioUrl, required this.isComming});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  Duration duration = Duration.zero;
  Duration position = Duration.zero;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  void _initAudio() async {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if(mounted) setState(() => isPlaying = state == PlayerState.playing);
    });

    _audioPlayer.onDurationChanged.listen((newDuration) {
      if(mounted) setState(() {
        duration = newDuration;
        isLoading = false; 
      });
    });

    _audioPlayer.onPositionChanged.listen((newPosition) {
      if(mounted) setState(() => position = newPosition);
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      if(mounted) setState(() {
        isPlaying = false;
        position = Duration.zero;
      });
    });

    if (widget.audioUrl.isNotEmpty && widget.audioUrl.startsWith("http")) {
      try {
        await _audioPlayer.setSourceUrl(widget.audioUrl);
      } catch (e) {
        if(mounted) setState(() => isLoading = false);
      }
    } else {
      if(mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.toString().padLeft(2, '0');
    String seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    Color activeColor = widget.isComming ? const Color(0xFF68B984) : const Color(0xFF3D85C6);
    
    return Container(
      width: 200, 
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: isLoading 
              ? Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: CircularProgressIndicator(color: activeColor, strokeWidth: 2.5),
                )
              : IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 34,
                  color: activeColor,
                  icon: Icon(isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded),
                  onPressed: () async {
                    if (isPlaying) {
                      await _audioPlayer.pause();
                    } else {
                      await _audioPlayer.resume();
                    }
                  },
                ),
          ),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3.0,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.5), 
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
                    activeTrackColor: activeColor,
                    inactiveTrackColor: Colors.grey.shade300,
                    thumbColor: activeColor,
                    trackShape: const RectangularSliderTrackShape(), 
                  ),
                  child: SizedBox(
                    height: 24, 
                    child: Slider(
                      min: 0,
                      max: duration.inSeconds.toDouble() > 0 ? duration.inSeconds.toDouble() : 1.0,
                      value: position.inSeconds.toDouble() <= duration.inSeconds.toDouble() 
                             ? position.inSeconds.toDouble() 
                             : 0.0,
                      onChanged: (value) async {
                        final pos = Duration(seconds: value.toInt());
                        await _audioPlayer.seek(pos);
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    duration == Duration.zero ? "00:00" : _formatDuration(position.inSeconds > 0 ? position : duration),
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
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