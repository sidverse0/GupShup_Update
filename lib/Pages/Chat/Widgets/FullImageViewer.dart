import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FullImageViewer extends StatelessWidget {
  final String imageUrl;
  final String heroTag;

  const FullImageViewer({
    super.key,
    required this.imageUrl,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // WhatsApp style pure dark mode
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Center(
        child: InteractiveViewer( // 🔥 Adds Pinch-to-Zoom capability
          panEnabled: true, 
          boundaryMargin: const EdgeInsets.all(20),
          minScale: 1,
          maxScale: 4,
          child: Hero(
            tag: heroTag,
            child: imageUrl.startsWith('http') || imageUrl.startsWith('https')
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain, // Fits exactly in screen without cutting
                    placeholder: (context, url) => const CircularProgressIndicator(color: Colors.white),
                    errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.grey, size: 80),
                  )
                : Image.file(
                    File(imageUrl),
                    fit: BoxFit.contain, // Fits exactly in screen without cutting
                  ),
          ),
        ),
      ),
    );
  }
}