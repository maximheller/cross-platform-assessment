import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // This is for listening to changes of authentication status
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }


  Future<void> saveStudentId(String? studentId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User must be logged in.');
    }

    //remove whitespace at the beginning and end
    final trimmedId = studentId?.trim();

    //firestore is nosql
    //.doc() selects a document
    //user.uid is the unique id for the current user
    await _firestore.collection('users').doc(user.uid).set(
      {
        //store null if studentId is missing or empty 
        'studentId': trimmedId == null || trimmedId.isEmpty
            ? null
            : trimmedId,
      },
      //update provided fields but preserve existing fields
      SetOptions(merge: true),
    );
  }

  Future<String?> loadStudentId() async {
    final user = _auth.currentUser;

    if(user == null) {
      throw StateError('User must be logged in.');
    }

    final document = await _firestore.collection('users').doc(user.uid).get();

    //"as" checks datatype, it does not convert.
    //"as String" is theoretically not necessary here.
    //?['studentId'] returns null if studentId does not exist
    return document.data()?['studentId'] as String?;
  }

  //listens for document changes, which is good for automatically updating ProfileScreen
  Stream<String?> watchStudentId() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User must be logged in.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((document) => document.data()?['studentId'] as String?);
  }

}