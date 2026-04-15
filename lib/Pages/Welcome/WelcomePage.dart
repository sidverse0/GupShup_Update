import 'dart:ui'; 
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> with SingleTickerProviderStateMixin {
  // Colors based on your GupShup theme
  final Color primaryGreen = const Color(0xFF1E9E81);
  final Color darkText = const Color(0xFF111B21);
  final Color greyText = const Color(0xFF54656F);

  // Slider logic variables
  double _dragPosition = 0.0;
  bool _isUnlocked = false;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double sliderWidth = screenWidth - 60; // 30 padding on each side
    final double sliderHeight = 65.0;

    // ==========================================
    // 🔥 DYNAMIC ECG GAP CALCULATION (The Master Fix)
    // ==========================================
    final double stackWidth = screenWidth - 60; // Full width minus horizontal padding
    final double avatarTotalWidth = 144.0; // 65(radius)*2 + 4(padding)*2 + 3(border)*2
    double ecgWidth = stackWidth - (avatarTotalWidth * 2) - 20.0; // 20 is left:10 + right:10
    if (ecgWidth < 15) ecgWidth = 15; // Safety fallback for very small screens

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20), 
          child: Column(
            children: [
              
              const SizedBox(height: 20),

              // --- 1. HEADING (LOGO & NAME) ---
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Column(
                      children: [
                        // App Logo
                        Image.asset(
                          "assets/logo.png", // Apna correct path match kar lena
                          height: 80,
                          width: 80,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          "GupShup",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: primaryGreen,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const Spacer(flex: 2),

              // --- 2. BODY (AVATARS, ECG & DESCRIPTION) ---
              Column(
                children: [
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: SizedBox(
                          height: 160, 
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Boy Avatar with Premium Border
                              Positioned(
                                left: 10, 
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: primaryGreen.withOpacity(0.3), width: 3),
                                    boxShadow: [
                                      BoxShadow(color: primaryGreen.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))
                                    ]
                                  ),
                                  child: CircleAvatar(
                                    radius: 65,
                                    backgroundColor: const Color(0xFFFFE4E1).withOpacity(0.5), 
                                    child: Image.asset("assets/Images/boy_pic.png", fit: BoxFit.contain), 
                                  ),
                                ),
                              ),
                              
                              // Girl Avatar with Premium Border
                              Positioned(
                                right: 10, 
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.blueAccent.withOpacity(0.2), width: 3),
                                    boxShadow: [
                                      BoxShadow(color: Colors.blueAccent.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))
                                    ]
                                  ),
                                  child: CircleAvatar(
                                    radius: 65,
                                    backgroundColor: const Color(0xFFE8EAF6).withOpacity(0.5), 
                                    child: Image.asset("assets/Images/girl_pic.png", fit: BoxFit.contain), 
                                  ),
                                ),
                              ),

                              // ==========================================
                              // 🔥 NEW: PIXEL-PERFECT ECG GRAPH GAP
                              // ==========================================
                              Center(
                                child: SizedBox(
                                  width: ecgWidth, // 🔥 Calculated dynamically to touch borders ONLY
                                  height: 45, 
                                  child: const HeartbeatAnimation(), 
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Text Content
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: Column(
                            children: [
                              RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Endless\n",
                                      style: TextStyle(
                                        fontSize: 34,
                                        height: 1.2,
                                        fontWeight: FontWeight.w900,
                                        color: darkText,
                                      ),
                                    ),
                                    TextSpan(
                                      text: "Conversations",
                                      style: TextStyle(
                                        fontSize: 34,
                                        height: 1.2,
                                        fontWeight: FontWeight.w900,
                                        color: primaryGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 15),
                              Text(
                                "Jahan Baatein Kabhi Ruki Nahin\nIsliye Karo GupShup Har Roz!",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15, 
                                  fontWeight: FontWeight.w600,
                                  color: greyText,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const Spacer(flex: 3), 

              // --- 3. FOOTER (CUSTOM SLIDE TO START BUTTON) ---
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1400),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: Container(
                        width: sliderWidth,
                        height: sliderHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(40),
                          color: primaryGreen,
                          boxShadow: [
                            BoxShadow(
                              color: primaryGreen.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            )
                          ]
                        ),
                        child: Stack(
                          children: [
                            // Background Text
                            Center(
                              child: Text(
                                _isUnlocked ? "Let's Go! 🚀" : "Slide To Start Now",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            
                            // Draggable Button with Padding
                            Positioned(
                              left: _dragPosition + 8, 
                              top: 8,                  
                              bottom: 8,               
                              child: GestureDetector(
                                onHorizontalDragUpdate: (details) {
                                  if (!_isUnlocked) {
                                    setState(() {
                                      _dragPosition += details.delta.dx;
                                      if (_dragPosition < 0) _dragPosition = 0;
                                      if (_dragPosition > sliderWidth - sliderHeight) {
                                        _dragPosition = sliderWidth - sliderHeight;
                                      }
                                    });
                                  }
                                },
                                onHorizontalDragEnd: (details) {
                                  if (!_isUnlocked) {
                                    if (_dragPosition > (sliderWidth - sliderHeight) * 0.7) {
                                      setState(() {
                                        _dragPosition = sliderWidth - sliderHeight;
                                        _isUnlocked = true;
                                      });
                                      
                                      Future.delayed(const Duration(milliseconds: 300), () {
                                        Get.offAllNamed("/authPage"); 
                                      });
                                    } else {
                                      setState(() {
                                        _dragPosition = 0.0;
                                      });
                                    }
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: sliderHeight - 16, 
                                  height: sliderHeight - 16, 
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: Icon(
                                    _isUnlocked ? Icons.check_rounded : Icons.arrow_forward_ios_rounded,
                                    color: primaryGreen,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 10), 
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// 🔥 CUSTOM ECG HEARTBEAT WIDGET (Seamless Floating Line)
// =========================================================================

class HeartbeatAnimation extends StatefulWidget {
  const HeartbeatAnimation({super.key});

  @override
  State<HeartbeatAnimation> createState() => _HeartbeatAnimationState();
}

class _HeartbeatAnimationState extends State<HeartbeatAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(); // 🔥 Loops continuously 
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity, 
      child: CustomPaint(
        painter: ECGPainter(_controller),
      ),
    );
  }
}

// 🔥 PAINTER LOGIC FOR THE EXACT ECG SHAPE
class ECGPainter extends CustomPainter {
  final Animation<double> animation;

  ECGPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 3.0 
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final w = size.width;
    final h = size.height;
    final cy = h / 2;

    // Path directly connects left edge to right edge seamlessly
    path.moveTo(0, cy);
    path.lineTo(w * 0.15, cy);               // Flat start
    path.lineTo(w * 0.25, cy + h * 0.25);    // Small dip (Q)
    path.lineTo(w * 0.45, cy - h * 0.45);    // Very high peak (R)
    path.lineTo(w * 0.60, cy + h * 0.35);    // Deep dip (S)
    path.lineTo(w * 0.70, cy);               // Recover to center
    path.lineTo(w * 0.85, cy - h * 0.15);    // Small bump (T)
    path.lineTo(w, cy);                      // Flat end (Touches other avatar)

    // Compute metrics to animate the drawing of the line
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    final extractPath = metric.extractPath(0.0, metric.length * animation.value);

    // Draw the tracing line
    canvas.drawPath(extractPath, paint);

    // Draw glowing red dot at the head of the line
    final Tangent? tangent = metric.getTangentForOffset(metric.length * animation.value);
    if (tangent != null) {
      final dotPaint = Paint()
        ..color = Colors.redAccent
        ..style = PaintingStyle.fill;
      canvas.drawCircle(tangent.position, 3.5, dotPaint);
      
      final glowPaint = Paint()
        ..color = Colors.redAccent.withOpacity(0.5) 
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
      canvas.drawCircle(tangent.position, 8.0, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}