import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:ai_wds_ghana/app/services/auth_service.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  // ==============================================================================
  // 1. GROUPS (Fetch & Follow)
  // ==============================================================================

  Stream<List<Map<String, dynamic>>> getGroupsStream(String userRole) {
    String dbRole = userRole.toLowerCase();
    List<String> allowedTargets = [dbRole, 'general', 'public'];

    return _db
        .collection('groups')
        .where('target_role', whereIn: allowedTargets)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList());
  }

  Stream<List<String>> getUserFollowedGroups() {
    return _db
        .collection('users')
        .doc(_auth.userId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data()!.containsKey('followed_groups')) {
        return List<String>.from(snapshot.data()!['followed_groups']);
      }
      return [];
    });
  }

  Future<void> toggleGroupFollow(String groupId, bool isFollowing) async {
    final userRef = _db.collection('users').doc(_auth.userId);
    final groupRef = _db.collection('groups').doc(groupId);
    WriteBatch batch = _db.batch();

    if (isFollowing) {
      batch.update(userRef, {
        'followed_groups': FieldValue.arrayRemove([groupId])
      });
      batch.update(groupRef, {'subscribers': FieldValue.increment(-1)});
    } else {
      batch.set(userRef, {
        'followed_groups': FieldValue.arrayUnion([groupId])
      }, SetOptions(merge: true));
      batch.update(groupRef, {'subscribers': FieldValue.increment(1)});
    }
    await batch.commit();
  }

  // ==============================================================================
  // 2. MESSAGES (Pagination & Optimization)
  // ==============================================================================

  /// A. HISTORY: Fetches older messages one page at a time (Saves Reads!)
  Future<List<QueryDocumentSnapshot>> getChatHistory(String groupId,
      {DocumentSnapshot? lastDoc, int limit = 10}) async {
    Query query = _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .orderBy('timestamp', descending: true) // Newest first
        .limit(limit);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    QuerySnapshot snapshot = await query.get();
    return snapshot.docs;
  }

  /// B. LIVE STREAM: Listens ONLY for messages arriving NOW
  Stream<List<Map<String, dynamic>>> getNewMessagesStream(String groupId) {
    // Listen for messages created starting 1 second ago (to catch immediate sends)
    Timestamp startTime = Timestamp.fromMillisecondsSinceEpoch(
        DateTime.now().millisecondsSinceEpoch - 1000);

    return _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .where('timestamp', isGreaterThan: startTime)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return _formatMessageData(doc);
      }).toList();
    });
  }

  // Helper to format raw Firestore data
  Map<String, dynamic> _formatMessageData(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    data['id'] = doc.id;
    data['is_me'] = data['author_id'] == _auth.userId;

    if (data['timestamp'] != null) {
      Timestamp t = data['timestamp'];
      DateTime dt = t.toDate();
      data['timestamp_str'] = "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
    } else {
      data['timestamp_str'] = "Just now";
    }
    return data;
  }

  // ==============================================================================
  // 3. ACTIONS
  // ==============================================================================

  Future<void> sendMessage({
    required String groupId,
    required String content,
    String type = 'text',
    String? mediaUrl,
    required String userRole,
  }) async {
    final user = _auth.currentUser.value;
    if (user == null) return;

    await _db.collection('groups').doc(groupId).collection('messages').add({
      'content': content,
      'author_id': user.uid,
      'author_name': "Community Member",
      'author_role': userRole,
      'type': type,
      'media_url': mediaUrl,
      'timestamp': FieldValue.serverTimestamp(),
      'verified_count': 0,
      'disputed_count': 0,
      'comments_count': 0,
    });
  }

  Future<void> verifyPost(String groupId, String msgId, bool isAccurate) async {
    final msgRef =
        _db.collection('groups').doc(groupId).collection('messages').doc(msgId);
    final userRef = msgRef.collection('verifications').doc(_auth.userId);

    return _db.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);
      if (userSnapshot.exists) return;

      transaction.set(userRef, {
        'vote': isAccurate ? 'accurate' : 'inaccurate',
        'timestamp': FieldValue.serverTimestamp()
      });

      transaction.update(msgRef, {
        isAccurate ? 'verified_count' : 'disputed_count': FieldValue.increment(1)
      });
    });
  }

  Future<String?> uploadFile(String filePath, String folder) async {
    File file = File(filePath);
    try {
      String extension = filePath.split('.').last;
      String fileName =
          "${DateTime.now().millisecondsSinceEpoch}_${_auth.userId}.$extension";
      Reference ref = FirebaseStorage.instance.ref().child('$folder/$fileName');
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print("Upload Error: $e");
      return null;
    }
  }

  
  // Update the return type to Future<String>
  Future<String> votePost(String groupId, String msgId, String voteType) async {
    final msgRef = _db.collection('groups').doc(groupId).collection('messages').doc(msgId);
    final userRef = msgRef.collection('votes').doc(_auth.userId);

    // We act on the transaction result
    return _db.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);

      if (userSnapshot.exists) {
        // CHECK: If they voted the exact same thing, just tell them.
        if (userSnapshot.get('type') == voteType) {
           return "already_voted_same";
        }
        // OPTIONAL: If you want to allow switching votes, the logic is complex/expensive.
        // For now, we will block changing votes to keep it simple and cheap.
        return "already_voted"; 
      }

      // 1. Record User Vote
      transaction.set(userRef, {
        'type': voteType,
        'timestamp': FieldValue.serverTimestamp()
      });

      // 2. Increment Counter
      String fieldToIncrement = voteType == 'up' ? 'upvotes' : 'downvotes';
      transaction.update(msgRef, {
        fieldToIncrement: FieldValue.increment(1)
      });
      
      return "success";
    });
  }



// ==============================================================================
  // 4. COMMENTS (Threaded)
  // ==============================================================================

  // Stream all comments for a specific message
  Stream<List<Map<String, dynamic>>> getCommentsStream(String groupId, String msgId) {
    return _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc(msgId)
        .collection('comments')
        .orderBy('timestamp', descending: false) // Oldest first (chronological conversation)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        data['is_me'] = data['author_id'] == _auth.userId;
        
        // Format Time
        if (data['timestamp'] != null) {
          Timestamp t = data['timestamp'];
          DateTime dt = t.toDate();
          data['timestamp_str'] = "${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
        } else {
          data['timestamp_str'] = "Just now";
        }
        return data;
      }).toList();
    });
  }

  // Add a Comment (or Reply)
  Future<void> addComment({
    required String groupId,
    required String msgId,
    required String content,
    String? parentId, // If null, it's a root comment. If set, it's a reply.
    required String userRole,
  }) async {
    final user = _auth.currentUser.value;
    if (user == null) return;

    final commentsRef = _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc(msgId)
        .collection('comments');

    final msgRef = _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc(msgId);

    WriteBatch batch = _db.batch();

    // 1. Add Comment
    DocumentReference newCommentRef = commentsRef.doc();
    batch.set(newCommentRef, {
      'content': content,
      'author_id': user.uid,
      'author_name': "Community Member", // Or fetch real name
      'author_role': userRole,
      'parent_id': parentId, // <--- The Threading Link
      'timestamp': FieldValue.serverTimestamp(),
      'likes': 0,
    });

    // 2. Increment Comment Count on the Message (for the UI badge)
    batch.update(msgRef, {
      'comments_count': FieldValue.increment(1)
    });

    await batch.commit();
  }


// 1. DELETE MESSAGE
  Future<void> deleteMessage(String groupId, String msgId) async {
    await _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc(msgId)
        .delete();
  }

  // 2. BLOCK (BAN) USER
  // We add the user to a 'banned_users' sub-collection inside the group
  Future<void> banUser(String groupId, String userId, String userName) async {
    await _db
        .collection('groups')
        .doc(groupId)
        .collection('banned_users') // New Sub-collection
        .doc(userId)
        .set({
      'banned_at': FieldValue.serverTimestamp(),
      'banned_by': _auth.userId,
      'user_name': userName,
    });
  }

  // 3. CHECK IF BANNED (To prevent posting)
  Future<bool> isUserBanned(String groupId) async {
    final doc = await _db
        .collection('groups')
        .doc(groupId)
        .collection('banned_users')
        .doc(_auth.userId)
        .get();
    return doc.exists;
  }



}
 