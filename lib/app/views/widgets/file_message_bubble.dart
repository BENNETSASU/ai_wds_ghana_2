import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class FileMessageBubble extends StatefulWidget {
  final String fileUrl;
  final String fileName; // Or generate one from URL

  const FileMessageBubble({
    super.key, 
    required this.fileUrl, 
    this.fileName = "Document"
  });

  @override
  State<FileMessageBubble> createState() => _FileMessageBubbleState();
}

class _FileMessageBubbleState extends State<FileMessageBubble> {
  bool isDownloading = false;
  bool isFileExists = false;
  String? localPath;
  double progress = 0.0;

  @override
  void initState() {
    super.initState();
    _checkFileExists();
  }

  // 1. Check if we already downloaded it before
  Future<void> _checkFileExists() async {
    final dir = await getApplicationDocumentsDirectory();
    // Generate a unique filename from the URL or use provided name
    // We clean the URL to make a valid filename
    final name = widget.fileName.isNotEmpty && widget.fileName != "Document" 
        ? widget.fileName 
        : "file_${widget.fileUrl.hashCode}.pdf"; // Fallback name
    
    final path = "${dir.path}/$name";

    if (await File(path).exists()) {
      if (mounted) {
        setState(() {
          isFileExists = true;
          localPath = path;
        });
      }
    } else {
      setState(() => localPath = path);
    }
  }

  // 2. Download and Open
  Future<void> _downloadAndOpen() async {
    if (localPath == null) return;

    // A. If already exists, just open
    if (isFileExists) {
      _openFile(localPath!);
      return;
    }

    // B. If not, Download
    setState(() => isDownloading = true);

    try {
      await Dio().download(
        widget.fileUrl,
        localPath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              progress = received / total;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          isDownloading = false;
          isFileExists = true;
        });
        _openFile(localPath!);
      }
    } catch (e) {
      print("Download Error: $e");
      setState(() => isDownloading = false);
      Get.snackbar("Error", "Could not download file", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

 Future<void> _openFile(String path) async {
    final result = await OpenFilex.open(path);

    if (result.type != ResultType.done) {
      Get.snackbar(
        "Cannot Open File", 
        "You don't have an app installed to read this file type.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDownloading ? null : _downloadAndOpen,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            // ICON AREA (Shows PDF icon OR Loading Spinner)
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              child: isDownloading
                  ? CircularProgressIndicator(value: progress, strokeWidth: 3, color: Colors.red)
                  : Icon(
                      isFileExists ? Icons.description : Icons.download_rounded, 
                      color: Colors.red, 
                      size: 32
                    ),
            ),
            const SizedBox(width: 12),
            
            // TEXT AREA
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.fileName.isNotEmpty ? widget.fileName : "Document Attachment",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    isDownloading 
                        ? "Downloading... ${(progress * 100).toStringAsFixed(0)}%" 
                        : (isFileExists ? "Tap to open" : "Tap to download"),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}