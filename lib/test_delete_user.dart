import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> testUserDeletion() async {
  await Firebase.initializeApp();
  
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  
  print('🧪 Testing User Deletion Flow...\n');
  
  try {
    // 1. Login sebagai test user
    await auth.signInWithEmailAndPassword(
      email: 'test@student.univ.ac.id',
      password: '123456',
    );
    
    final userId = auth.currentUser!.uid;
    print('✅ Step 1: Login successful. User ID: $userId');
    
    // 2. Simulasikan admin delete user dari Firestore
    await firestore.collection('users').doc(userId).update({
      'deleted': true,
      'deleted_at': FieldValue.serverTimestamp(),
      'status': 'inactive',
    });
    
    print('✅ Step 2: User marked as deleted in Firestore');
    
    // 3. Coba akses data (harus auto logout)
    await Future.delayed(const Duration(seconds: 2));
    
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      print('✅ Step 3: User auto-logged out successfully');
    } else {
      print('❌ Step 3: User still logged in (bug!)');
    }
    
    // 4. Coba login kembali (harus gagal)
    try {
      await auth.signInWithEmailAndPassword(
        email: 'test@student.univ.ac.id',
        password: '123456',
      );
      print('❌ Step 4: User can still login (bug!)');
    } catch (e) {
      print('✅ Step 4: Login failed as expected: $e');
    }
    
  } catch (e) {
    print('❌ Test failed: $e');
  }
}