import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // 1. Firebase Auth User (Login info)
  Rx<User?> currentUser = Rx<User?>(null);

  // 2. NEW: Store the User's Role here (e.g. "admin", "farmer")
  RxString currentRole = "".obs; 
// --- NEW: CHECK IF ANONYMOUS ---
  bool get isAnonymous => _auth.currentUser?.isAnonymous ?? true;
  String get userEmail => _auth.currentUser?.email ?? "No Email Linked";


  @override
  void onInit() {
    super.onInit();
    // Listen to login state
    currentUser.bindStream(_auth.authStateChanges());
    
    // Whenever the user changes (logs in/out), fetch their role
    ever(currentUser, _fetchRoleForUser);
    
    _signInSilently();
  }

  Future<void> _fetchRoleForUser(User? user) async {
    if (user == null) {
      currentRole.value = ""; // User logged out
      return;
    }

    try {
      DocumentSnapshot doc = await _db.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        // Update the observable variable
        currentRole.value = data['role'] ?? "user";
        print("👤 Loaded Role: ${currentRole.value}");
      }
    } catch (e) {
      print("Error fetching role: $e");
    }
  }

  Future<void> _signInSilently() async {
    if (_auth.currentUser == null) {
      try {
        await _auth.signInAnonymously();
      } catch (e) {
        print("Auth Error: $e");
      }
    }
  }

  String get userId => _auth.currentUser?.uid ?? "guest";

  // Keeps your existing helper just in case
  Future<String?> getUserRoleFromDb() async {
    if (currentRole.value.isNotEmpty) return currentRole.value;
    // Fallback manual fetch if needed
    if (_auth.currentUser == null) return null;
    await _fetchRoleForUser(_auth.currentUser);
    return currentRole.value.isEmpty ? null : currentRole.value;
  }


// --- NEW: CONVERT GUEST TO PERMANENT ---
  Future<String?> registerPermanentAccount(String email, String password) async {
    try {
      // 1. Create credentials
      AuthCredential credential = EmailAuthProvider.credential(email: email, password: password);
      
      // 2. Link to the CURRENT anonymous user
      // This keeps their User ID (uid) and Firestore data!
      final userCredential = await _auth.currentUser?.linkWithCredential(credential);
      
      // 3. Update the observable
      currentUser.value = userCredential?.user;
      
      return null; // Success (No error message)
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use') {
        return "This email is already registered. Please sign in instead.";
      } else if (e.code == 'email-already-in-use') {
         return "Email already linked to another account.";
      } else if (e.code == 'weak-password') {
        return "Password is too weak.";
      }
      return "Registration failed: ${e.message}";
    } catch (e) {
      return "An error occurred.";
    }
  }

  // --- LOGOUT ---
  Future<void> logout() async {
    await _auth.signOut();
    // Usually restart app or go to Onboarding
    Get.offAllNamed('/onboarding');
  }

}