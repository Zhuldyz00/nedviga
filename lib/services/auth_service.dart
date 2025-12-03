import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => currentUser != null;
  String? get userEmail => currentUser?.email;
  String? get userId => currentUser?.uid;

  // Stream для отслеживания изменений состояния авторизации
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Получить данные пользователя из Firestore
  Future<Map<String, dynamic>?> getUserData() async {
    if (currentUser == null) return null;
    
    try {
      final doc = await _firestore.collection('users').doc(currentUser!.uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Получить имя пользователя из Firestore
  Future<String?> getUserName() async {
    final userData = await getUserData();
    if (userData != null) {
      final firstName = userData['firstName'] as String? ?? '';
      final lastName = userData['lastName'] as String? ?? '';
      if (firstName.isNotEmpty || lastName.isNotEmpty) {
        return '$firstName $lastName'.trim();
      }
    }
    return currentUser?.email?.split('@').first ?? null;
  }

  // Stream для отслеживания имени пользователя
  Stream<String?> get userNameStream async* {
    yield* authStateChanges.asyncMap((user) async {
      if (user == null) return null;
      return await getUserName();
    });
  }

  // Проверка, является ли пользователь администратором
  Future<bool> isAdmin() async {
    if (currentUser == null) return false;
    try {
      final userData = await getUserData();
      return userData?['isAdmin'] == true;
    } catch (e) {
      return false;
    }
  }

  // Регистрация с email и паролем
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      // Создаем пользователя в Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Сохраняем имя, фамилию и email в Firestore
      if (userCredential.user != null) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Вход с email и паролем
  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Выход
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Обработка ошибок авторизации
  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      debugPrint('Firebase Auth Error Code: ${error.code}');
      debugPrint('Firebase Auth Error Message: ${error.message}');
      
      switch (error.code) {
        case 'weak-password':
          return 'Құпия сөз тым әлсіз (кемінде 6 символ)';
        case 'email-already-in-use':
          return 'Бұл email қолданыста. Кіруге өтіңіз.';
        case 'user-not-found':
          return 'Пайдаланушы табылмады. Тіркелуге өтіңіз.';
        case 'wrong-password':
          return 'Қате құпия сөз';
        case 'invalid-email':
          return 'Жарамсыз email форматы';
        case 'user-disabled':
          return 'Пайдаланушы деактивацияланған';
        case 'operation-not-allowed':
          return 'Бұл әдіс рұқсат етілмеген. Firebase Console-да Email/Password Authentication қосыңыз.';
        case 'invalid-credential':
          return 'Email немесе құпия сөз дұрыс емес';
        case 'too-many-requests':
          return 'Тым көп сұрау. Кейінірек қайталаңыз.';
        default:
          return 'Қате орын алды: ${error.code} - ${error.message ?? "Белгісіз қате"}';
      }
    }
    return 'Белгісіз қате орын алды: $error';
  }
}
