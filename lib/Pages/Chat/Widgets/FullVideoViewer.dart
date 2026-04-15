import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class FullVideoViewer extends StatefulWidget {
  final String videoUrl;

  const FullVideoViewer({super.key, required this.videoUrl});

  @override
  State<FullVideoViewer> createState() => _FullVideoViewerState();
}

class _FullVideoViewerState extends State<FullVideoViewer> with WidgetsBindingObserver {
  late VideoPlayerController _videoController;
  bool _isInitialized = false;
  bool _showControls = true;

  final Color logoGreen = const Color(0xFF68B984);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
          ..initialize().then((_) {
            if (mounted) {
              setState(() {
                _isInitialized = true;
              });
              _videoController.play();
              _hideControlsAfterDelay();
            }
          });

        _videoController.addListener(() {
          if (mounted) {
            if (_videoController.value.isInitialized) {
              // Reset at the end
              if (_videoController.value.position >= _videoController.value.duration && _videoController.value.duration > Duration.zero) {
                if (_videoController.value.isPlaying) {
                  _videoController.pause();
                  _videoController.seekTo(Duration.zero);
                }
                if (!_showControls) {
                  _showControls = true;
                }
              }
            }
            // Trigger UI update for buffering spinner
            setState(() {});
          }
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (_isInitialized && _videoController.value.isPlaying) {
        _videoController.pause();
      }
    }
  }

  void _hideControlsAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isInitialized && _videoController.value.isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_isInitialized) {
      _videoController.dispose();
    }
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.toString().padLeft(2, '0');
    String seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, 
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: _showControls ? Colors.black.withOpacity(0.5) : Colors.transparent,
        elevation: 0,
        leading: _showControls
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                onPressed: () => Get.back(),
              )
            : const SizedBox.shrink(),
      ),
      body: GestureDetector(
        onTap: () {
          setState(() {
            _showControls = !_showControls;
          });
          if (_showControls && _isInitialized && _videoController.value.isPlaying) {
            _hideControlsAfterDelay();
          }
        },
        child: Center(
          child: _isInitialized
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: _videoController.value.aspectRatio,
                      child: VideoPlayer(_videoController),
                    ),
                    // 🔥 SENIOR DEV FIX: Smart Spinner if Buffering
                    if (_showControls || _videoController.value.isBuffering)
                      GestureDetector(
                        onTap: () {
                          // Prevent pausing if it's currently buffering
                          if (_videoController.value.isBuffering) return;
                          
                          setState(() {
                            _videoController.value.isPlaying
                                ? _videoController.pause()
                                : _videoController.play();
                          });
                          if (_videoController.value.isPlaying) {
                            _hideControlsAfterDelay();
                          }
                        },
                        child: AnimatedOpacity(
                          opacity: (_showControls || _videoController.value.isBuffering) ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: _videoController.value.isBuffering
                                ? const SizedBox(
                                    height: 50,
                                    width: 50,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Icon(
                                    _videoController.value.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 50,
                                  ),
                          ),
                        ),
                      ),
                    if (_showControls && !_videoController.value.isBuffering)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.8),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _formatDuration(_videoController.value.position),
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: VideoProgressIndicator(
                                  _videoController,
                                  allowScrubbing: true,
                                  colors: VideoProgressColors(
                                    playedColor: logoGreen,
                                    bufferedColor: Colors.white24,
                                    backgroundColor: Colors.white12,
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _formatDuration(_videoController.value.duration),
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                )
              : const CircularProgressIndicator(color: Color(0xFF68B984), strokeWidth: 3),
        ),
      ),
    );
  }
}