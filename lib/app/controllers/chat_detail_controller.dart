import 'dart:io';
import 'package:ai_wds_ghana/app/controllers/community_controller.dart';
import 'package:ai_wds_ghana/app/controllers/home_controller.dart';
import 'package:ai_wds_ghana/app/services/database_service.dart';
import 'package:ai_wds_ghana/app/services/auth_service.dart';
import 'package:ai_wds_ghana/app/views/widgets/comment_sheet.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart'; 
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

class ChatDetailController extends GetxController {
  final String groupId;
  final String groupType;

  ChatDetailController({required this.groupId, required this.groupType});

  final DatabaseService _dbService = DatabaseService();
  final ImagePicker _picker = ImagePicker();
  final CommunityController _communityController = Get.find<CommunityController>();
  late final AudioRecorder _audioRecorder;

  // --- 1. PAGINATION STATE ---
  RxList<Map<String, dynamic>> messages = <Map<String, dynamic>>[].obs;
  DocumentSnapshot? _lastFetchedDoc;
  var isLoading = true.obs;      // Initial Page Load
  var isLoadingMore = false.obs; // Scrolling Up Load
  var hasMoreMessages = true.obs;
  static const int _limit = 20;  // Batch size

  // --- 2. GENERAL STATE ---
  var isSending = false.obs;
  var subscriberCount = "Loading...".obs;
  var isMember = false.obs;

  // --- 3. INPUT STATE ---
  var selectedImage = Rx<File?>(null);
  var selectedFile = Rx<File?>(null); 
  var selectedFileName = "".obs; 
  
  var isTyping = false.obs;
  var isRecording = false.obs;
  var isPaused = false.obs;
  var recordDuration = 0.obs;

  // --- 4. EMOJI & KEYBOARD STATE ---
  var isEmojiVisible = false.obs;
  final FocusNode focusNode = FocusNode(); 

  final textController = TextEditingController();
  final scrollController = ScrollController();

// --- COMMENT STATE ---
  final commentController = TextEditingController();
  var isPostingComment = false.obs;
  var replyToCommentId = Rx<String?>(null); // Track which comment we are replying to
  var replyToAuthorName = "".obs;           // To show "Replying to X..."


// Add variable
var isBanned = false.obs;

  // --- HELPERS ---
  String get _userRole {
    // Read directly from AuthService (No need for HomeController)
    return Get.find<AuthService>().currentRole.value;
  }

  bool get isAdmin {
    // 1. Get the role string from AuthService
    final String role = Get.find<AuthService>().currentRole.value.toLowerCase();

    // 2. Check for keywords
    return role.contains('admin') || role.contains('manager') || role.contains('official');
  }

  

  @override
  void onInit() {
    super.onInit();
    _checkBanStatus(); //  
    _audioRecorder = AudioRecorder();
    // A. Load Initial History (Pagination)
    _loadInitialMessages();

    // B. Listen for NEW messages only (Real-time Stream)
    // We insert new messages at index 0 (Bottom of the reversed list)
    _dbService.getNewMessagesStream(groupId).listen((newMsgs) {
      if (newMsgs.isNotEmpty) {
        for (var msg in newMsgs) {
          // Prevent duplicates (Update if exists, Insert if new)
          int index = messages.indexWhere((m) => m['id'] == msg['id']);
          if (index == -1) {
            messages.insert(0, msg); 
          } else {
             messages[index] = msg; 
          }
        }
      }
    });

    // C. Scroll Listener (Infinite Scroll)
    scrollController.addListener(() {
      if (scrollController.hasClients && 
          scrollController.position.pixels >= scrollController.position.maxScrollExtent - 50) {
        loadMoreHistory(); 
      }
    });
    
    // D. Bind Subscriber Count
    _bindSubscriberCount();

    // E. Sync Membership & UI Listeners
    isMember.value = _communityController.followedGroupIds.contains(groupId);
    ever(_communityController.followedGroupIds, (ids) {
      isMember.value = ids.contains(groupId);
    });

    textController.addListener(() {
      isTyping.value = textController.text.trim().isNotEmpty;
    });

    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        isEmojiVisible.value = false;
      }
    });
  }

  @override
  void onClose() {
    focusNode.dispose(); 
    commentController.dispose();
    _audioRecorder.dispose();
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }




// check if user is banned to join a group

void _checkBanStatus() async {
  isBanned.value = await _dbService.isUserBanned(groupId);
}

  // ========================================================================
  // PAGINATION LOGIC
  // ========================================================================

  Future<void> _loadInitialMessages() async {
    isLoading.value = true;
    try {
      var docs = await _dbService.getChatHistory(groupId, limit: _limit);
      if (docs.isNotEmpty) {
        _lastFetchedDoc = docs.last;
        messages.value = docs.map((doc) => _mapDocToMsg(doc)).toList();
      } else {
        hasMoreMessages.value = false;
      }
    } catch (e) {
      print("History Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreHistory() async {
    if (isLoadingMore.value || !hasMoreMessages.value) return;

    isLoadingMore.value = true;
    try {
      await Future.delayed(const Duration(milliseconds: 500)); // UI smoothness
      var docs = await _dbService.getChatHistory(groupId, lastDoc: _lastFetchedDoc, limit: _limit);

      if (docs.isNotEmpty) {
        _lastFetchedDoc = docs.last;
        var olderMessages = docs.map((doc) => _mapDocToMsg(doc)).toList();
        messages.addAll(olderMessages); // Add to end (Top of UI)
      } else {
        hasMoreMessages.value = false;
      }
    } catch (e) {
      print("Error loading more: $e");
    } finally {
      isLoadingMore.value = false;
    }
  }

  Map<String, dynamic> _mapDocToMsg(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    data['id'] = doc.id;
    
    // Check 'is_me'
    String currentUserId = Get.find<AuthService>().userId; 
    data['is_me'] = data['author_id'] == currentUserId;

    // Format Timestamp
    if (data['timestamp'] != null) {
      Timestamp t = data['timestamp'];
      DateTime dt = t.toDate();
      data['timestamp_str'] = "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
    } else {
      data['timestamp_str'] = "Just now";
    }
    
    // Ensure counts exist for UI safety
    data['upvotes'] = data['upvotes'] ?? 0;
    data['downvotes'] = data['downvotes'] ?? 0;
    data['comments_count'] = data['comments_count'] ?? 0;

    return data;
  }

  void _bindSubscriberCount() {
    FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data();
        int count = data?['subscribers'] ?? 0;
        subscriberCount.value = _formatCount(count);
      }
    });
  }

  String _formatCount(int count) {
    if (count >= 1000) return "${(count / 1000).toStringAsFixed(1)}k";
    return "$count";
  }

  // ========================================================================
  // VOTING & COMMENTS (NEW)
  // ========================================================================

 void votePost(String msgId, String type) async {
    if (!isMember.value) {
       Get.snackbar("Join Group", "You must join to vote.", backgroundColor: Colors.orange, colorText: Colors.white);
       return;
    }

    // 1. Send to Database
    String result = await _dbService.votePost(groupId, msgId, type);

    // 2. UPDATE UI INSTANTLY (Optimistic Update)
    if (result == "success") {
      int index = messages.indexWhere((m) => m['id'] == msgId);
      if (index != -1) {
        // Create a copy of the message data
        var updatedMsg = Map<String, dynamic>.from(messages[index]);
        
        // A. Update Counters
        if (type == 'up') {
          updatedMsg['upvotes'] = (updatedMsg['upvotes'] ?? 0) + 1;
        } else {
          updatedMsg['downvotes'] = (updatedMsg['downvotes'] ?? 0) + 1;
        }

        // B. Update Color State (So it turns Blue/Red immediately)
        updatedMsg['user_vote_type'] = type; 
        
        // Refresh List
        messages[index] = updatedMsg;
      }
    } else if (result == "already_voted" || result == "already_voted_same") {
      // Optional: If they already voted, you might want to fetch *what* they voted previously
      // But for simplicity, we just show the alert.
      Get.snackbar("Vote Recorded", "You have already voted.", backgroundColor: Colors.blueGrey, colorText: Colors.white);
    }
  }

  // --- COMMENT ACTIONS ---

  void openComments(String msgId) {
    if (!isMember.value) {
       Get.snackbar("Join Group", "You must join to comment.", backgroundColor: Colors.orange, colorText: Colors.white);
       return;
    }
    
    // Reset State
    replyToCommentId.value = null;
    replyToAuthorName.value = "";
    commentController.clear();

    // Open the Sheet
    Get.bottomSheet(
      CommentSheet(groupId: groupId, messageId: msgId),
      isScrollControlled: true, // Allows sheet to go full height
      backgroundColor: Colors.transparent,
    );
  }

  void setReplyTo(String commentId, String authorName) {
    replyToCommentId.value = commentId;
    replyToAuthorName.value = authorName;
    // Focus keyboard logic handled in UI usually, or use a FocusNode here
  }

  void cancelReply() {
    replyToCommentId.value = null;
    replyToAuthorName.value = "";
  }

  Future<void> sendComment(String msgId) async {
    String content = commentController.text.trim();
    if (content.isEmpty) return;

    isPostingComment.value = true;
    try {
      await _dbService.addComment(
        groupId: groupId,
        msgId: msgId,
        content: content,
        parentId: replyToCommentId.value, // <--- Threads it if not null
        userRole: _userRole,
      );
      
      // Cleanup
      commentController.clear();
      cancelReply(); // Reset reply state
      
    } catch (e) {
      Get.snackbar("Error", "Could not post comment");
    } finally {
      isPostingComment.value = false;
    }
  }

  // ========================================================================
  // MEDIA ACTIONS
  // ========================================================================

  void joinGroup() => _communityController.toggleFollow(groupId);

  Future<void> pickImage() async {
    clearSelectedFile(); 
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) selectedImage.value = File(image.path);
  }

  Future<void> pickFile() async {
    clearSelectedImage();
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        int sizeInBytes = await file.length();
        if ((sizeInBytes / (1024 * 1024)) > 50) {
          Get.snackbar("File too large", "Maximum file size is 50MB", backgroundColor: Colors.red, colorText: Colors.white);
          return;
        }
        selectedFile.value = file;
        selectedFileName.value = result.files.single.name;
      }
    } catch (e) {
      print("File Pick Error: $e");
    }
  }

  void clearSelectedImage() => selectedImage.value = null;
  void clearSelectedFile() {
    selectedFile.value = null;
    selectedFileName.value = "";
  } 

  void showAdminOptions(Map<String, dynamic> message) {
  // Only Admins can see this menu
  if (!isAdmin) return;

  Get.bottomSheet(
    Container(
      color: Colors.white,
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete Message', style: TextStyle(color: Colors.red)),
            onTap: () {
              Get.back(); // Close sheet
              _confirmDelete(message['id']);
            },
          ),
          // Don't allow banning yourself or other admins (optional logic)
          if (message['author_id'] != Get.find<AuthService>().userId)
            ListTile(
              leading: const Icon(Icons.block, color: Colors.orange),
              title: Text('Ban ${message['author_name']}', style: const TextStyle(color: Colors.orange)),
              subtitle: const Text("User will effectively be removed from chat"),
              onTap: () {
                Get.back();
                _confirmBan(message['author_id'], message['author_name']);
              },
            ),
          ListTile(
            leading: const Icon(Icons.cancel),
            title: const Text('Cancel'),
            onTap: () => Get.back(),
          ),
        ],
      ),
    ),
  );
}

void _confirmDelete(String msgId) {
  Get.defaultDialog(
    title: "Delete Message?",
    middleText: "This action cannot be undone.",
    textConfirm: "Delete",
    textCancel: "Cancel",
    confirmTextColor: Colors.white,
    buttonColor: Colors.red,
    onConfirm: () async {
      await _dbService.deleteMessage(groupId, msgId);

      // Optimistic UI Update (Remove from local list instantly)
      messages.removeWhere((m) => m['id'] == msgId);

      Get.back(); // Close Dialog
      Get.snackbar("Deleted", "Message removed.");
    },
  );
}

void _confirmBan(String userId, String userName) {
  Get.defaultDialog(
    title: "Ban User?",
    middleText: "Are you sure you want to block $userName from this group?",
    textConfirm: "Ban User",
    textCancel: "Cancel",
    confirmTextColor: Colors.white,
    buttonColor: Colors.orange,
    onConfirm: () async {
      await _dbService.banUser(groupId, userId, userName);
      Get.back();
      Get.snackbar("Banned", "$userName has been blocked.");
    },
  );
}

  // ========================================================================
  // SEND LOGIC
  // ========================================================================

  Future<void> sendData() async {
    if (isBanned.value) {
    Get.snackbar("Banned", "You have been restricted from posting in this group.", backgroundColor: Colors.red, colorText: Colors.white);
    return;
  }
    if (!isMember.value && !isAdmin) return; // Allow admin to post in official groups
    
    String content = textController.text.trim();
    if (content.isEmpty && selectedImage.value == null && selectedFile.value == null) return;

    isSending.value = true;
    try {
      String? mediaUrl;
      String type = 'text';

      if (selectedImage.value != null) {
        mediaUrl = await _dbService.uploadFile(selectedImage.value!.path, "chat_images");
        type = 'image';
      } else if (selectedFile.value != null) {
        mediaUrl = await _dbService.uploadFile(selectedFile.value!.path, "chat_documents");
        type = 'file';
        if (content.isEmpty) content = selectedFileName.value;
      }

      await _dbService.sendMessage(
        groupId: groupId,
        content: content,
        type: type,
        mediaUrl: mediaUrl,
        userRole: _userRole,
      );

      textController.clear();
      selectedImage.value = null;
      selectedFile.value = null; 
      selectedFileName.value = "";
      isTyping.value = false;
      // Note: No need to scroll manually, the stream listener inserts the new msg at index 0
      
    } catch (e) {
      Get.snackbar("Error", "Failed to send");
    } finally {
      isSending.value = false;
    }
  }

  // ========================================================================
  // AUDIO RECORDING
  // ========================================================================

  Future<void> startRecording() async {
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      Get.snackbar("Permission Denied", "Microphone access is required.");
      return;
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      String path = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

      if (await _audioRecorder.hasPermission()) {
        await _audioRecorder.start(const RecordConfig(), path: path);
        isRecording.value = true;
        isPaused.value = false;
        recordDuration.value = 0;
        _startTimer();
      }
    } catch (e) {
      print("Recording Error: $e");
    }
  }

  Future<void> pauseRecording() async {
    try { await _audioRecorder.pause(); isPaused.value = true; } catch (e) { print("Pause Error: $e"); }
  }

  Future<void> resumeRecording() async {
    try { await _audioRecorder.resume(); isPaused.value = false; } catch (e) { print("Resume Error: $e"); }
  }

  Future<void> stopRecordingAndSend() async {
    if (!isRecording.value) return;

    try {
      final path = await _audioRecorder.stop();
      isRecording.value = false;
      isPaused.value = false;

      if (path != null) {
        isSending.value = true;
        String? audioUrl = await _dbService.uploadFile(path, "chat_audio"); 

        if (audioUrl != null) {
          await _dbService.sendMessage(
            groupId: groupId, content: "Voice Message", type: 'audio', mediaUrl: audioUrl, userRole: _userRole,
          );
        }
      }
    } catch (e) {
      print("Stop Error: $e");
    } finally {
      isSending.value = false;
    }
  }

  void cancelRecording() async {
    if (isRecording.value) {
      await _audioRecorder.stop();
      isRecording.value = false;
      isPaused.value = false;
      recordDuration.value = 0;
    }
  }

  void _startTimer() async {
    while (isRecording.value) {
      await Future.delayed(const Duration(seconds: 1));
      if (isRecording.value && !isPaused.value) {
        recordDuration.value++;
      }
    }
  }

  // ========================================================================
  // EMOJI LOGIC
  // ========================================================================

  void toggleEmojiPicker() async {
    if (isEmojiVisible.value) {
      focusNode.requestFocus();
      isEmojiVisible.value = false;
    } else {
      focusNode.unfocus();
      await Future.delayed(const Duration(milliseconds: 50)); 
      isEmojiVisible.value = true;
    }
  }

  void onEmojiSelected(Category? category, Emoji emoji) {
    final text = textController.text;
    final selection = textController.selection;
    
    // Insert emoji at cursor position, not just at end
    if (selection.baseOffset >= 0) {
      final newText = text.replaceRange(selection.start, selection.end, emoji.emoji);
      textController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.baseOffset + emoji.emoji.length),
      );
    } else {
      textController.text += emoji.emoji;
    }
    isTyping.value = true;
  }
  
  void onBackspacePressed() {
    textController
      ..text = textController.text.characters.skipLast(1).toString()
      ..selection = TextSelection.fromPosition(TextPosition(offset: textController.text.length));
    
    if (textController.text.isEmpty) isTyping.value = false;
  }


  
}
