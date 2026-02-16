import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';          
import 'package:path_provider/path_provider.dart'; 
import 'package:dio/dio.dart'; 

class FullScreenImageView extends StatelessWidget {
  final String imageUrl;
  const FullScreenImageView({super.key, required this.imageUrl});

   // ... inside FullScreenImageView class ...

  Future<void> _saveImage() async {
    try {
      Get.snackbar("Downloading...", "Please wait", 
          backgroundColor: Colors.grey[800], colorText: Colors.white);

      // 1. Check/Request Permission
      bool hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        hasAccess = await Gal.requestAccess();
        if (!hasAccess) {
           throw Exception("Permission Denied by User");
        }
      }

      // 2. Download
      final tempDir = await getTemporaryDirectory();
      final String fileName = "IMG_${DateTime.now().millisecondsSinceEpoch}.jpg";
      final String path = '${tempDir.path}/$fileName';
      
      await Dio().download(imageUrl, path);

      // 3. Save to Gallery
      await Gal.putImage(path);

      Get.snackbar("Success", "Image saved to Gallery!", 
          backgroundColor: Colors.green, colorText: Colors.white);
          
    } catch (e) {
      // PRINT THE REAL ERROR TO CONSOLE
      print("SAVE ERROR: $e"); 
      
      // SHOW REAL ERROR IN APP
      Get.snackbar("Error", "Failed: $e", 
          backgroundColor: Colors.red, colorText: Colors.white, duration: const Duration(seconds: 5));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _saveImage, // <--- Call the new function
          )
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true,
          minScale: 0.5,
          maxScale: 4,
          child: Hero(
            tag: imageUrl,
            child: Image.network(imageUrl),
          ),
        ),
      ),
    );
  }
}