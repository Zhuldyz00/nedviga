import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../models/help_desk_message.dart';
import '../auth/auth_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ScrollController _scrollController = ScrollController();
  String? _userName;
  bool _isLoading = false;
  String? _lastError;
  String? _lastSuccess;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    if (_authService.isAuthenticated) {
      final name = await _authService.getUserName();
      if (mounted) {
        setState(() {
          _userName = name;
        });
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    debugPrint('🔵 ========== CHAT: НАЧАЛО ОТПРАВКИ ==========');
    
    if (_messageController.text.trim().isEmpty) {
      debugPrint('🔴 Сообщение пустое');
      return;
    }

    // Проверка авторизации
    if (!_authService.isAuthenticated) {
      debugPrint('🔴 Пользователь не авторизован');
      _showAuthRequiredDialog();
      return;
    }

    setState(() {
      _isLoading = true;
      _lastError = null;
    });

    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('Пользователь не авторизован');
      }

      debugPrint('🔵 Пользователь: ${user.uid}');
      debugPrint('🔵 Email: ${user.email}');

      final userName = await _authService.getUserName() ?? user.email?.split('@').first ?? 'Пайдаланушы';
      final userEmail = user.email ?? '';

      debugPrint('🔵 Имя пользователя: $userName');

      final message = HelpDeskMessage(
        id: '', // Будет создан автоматически Firestore
        userId: user.uid,
        userName: userName,
        userEmail: userEmail,
        message: _messageController.text.trim(),
        createdAt: DateTime.now(),
        isRead: false,
      );

      final messageData = message.toFirestore();
      debugPrint('🔵 Сохранение в Firestore...');
      debugPrint('🔵 Коллекция: help_desk_messages');
      debugPrint('🔵 Данные: $messageData');

      final docRef = await _firestore.collection('help_desk_messages').add(messageData);
      
      debugPrint('✅ Сообщение сохранено! ID: ${docRef.id}');

      if (mounted) {
        setState(() {
          _lastSuccess = 'Сообщение отправлено!';
          _lastError = null;
        });
        _messageController.clear();
        // Прокрутка вниз после отправки
        _scrollToBottom();
      }
    } catch (e, stackTrace) {
      debugPrint('❌ ========== ОШИБКА! ==========');
      debugPrint('❌ Ошибка: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      
      String errorMessage = 'Қате орын алды';
      
      if (e is FirebaseException) {
        debugPrint('Firebase Exception Code: ${e.code}');
        debugPrint('Firebase Exception Message: ${e.message}');
        
        switch (e.code) {
          case 'permission-denied':
            errorMessage = 'Доступ запрещен. Проверьте правила Firestore.';
            break;
          case 'unavailable':
            errorMessage = 'Firebase недоступен. Проверьте интернет.';
            break;
          case 'unauthenticated':
            errorMessage = 'Вы не авторизованы.';
            break;
          case 'failed-precondition':
            if (e.message?.contains('index') == true || e.message?.contains('building') == true) {
              errorMessage = 'Индекс создается. Подождите 1-2 минуты и перезапустите приложение.';
            } else {
              errorMessage = 'Firebase ошибка: ${e.message ?? e.code}';
            }
            break;
          default:
            errorMessage = 'Firebase ошибка: ${e.message ?? e.code}';
        }
      }
      
      if (mounted) {
        setState(() {
          _lastError = errorMessage;
          _lastSuccess = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showAuthRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Авторизация қажет'),
        content: const Text(
          'Хабарлама жіберу үшін тіркелу немесе кіру қажет. Авторизациялануыңызды сұраймыз.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Болдырмау'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AuthScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Кіру'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _authService.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Онлайн-чат'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (_authService.isAuthenticated)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  _userName ?? 'Пайдаланушы',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Визуальная индикация ошибок и успеха
          if (_lastError != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.red.shade50,
              child: Row(
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _lastError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          if (_lastSuccess != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.green.shade50,
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _lastSuccess!,
                      style: const TextStyle(color: Colors.green, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          // Список сообщений
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('help_desk_messages')
                  .where('userId', isEqualTo: currentUserId)
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('❌ Ошибка StreamBuilder: ${snapshot.error}');
                  
                  // Обработка ошибки создания индекса
                  final error = snapshot.error;
                  String errorMessage = 'Қате: $error';
                  
                  // Проверяем разные типы ошибок
                  if (error is FirebaseException) {
                    if (error.code == 'failed-precondition') {
                      final message = error.message ?? '';
                      if (message.contains('index') || 
                          message.contains('building') ||
                          message.contains('cannot be used yet')) {
                        errorMessage = 'Индекс создается...\n\nПодождите 1-2 минуты и нажмите "Обновить" или перезапустите приложение.';
                      }
                    }
                  } else if (error.toString().contains('index') || 
                             error.toString().contains('building') ||
                             error.toString().contains('cannot be used yet')) {
                    errorMessage = 'Индекс создается...\n\nПодождите 1-2 минуты и нажмите "Обновить" или перезапустите приложение.';
                  }
                  
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.hourglass_empty,
                            size: 64,
                            color: Colors.orange[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            errorMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {}); // Перезагрузка
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Обновить'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Хабарламалар жоқ',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Бірінші хабарламаңызды жіберіңіз',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final messages = snapshot.data!.docs
                    .map((doc) => HelpDeskMessage.fromFirestore(doc))
                    .toList();

                // Прокрутка вниз при загрузке
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return _buildMessageBubble(message);
                  },
                );
              },
            ),
          ),
          // Поле ввода
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 5,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: _authService.isAuthenticated 
                          ? 'Хабарлама жазу...' 
                          : 'Кіру қажет',
                      border: InputBorder.none,
                      enabled: !_isLoading && _authService.isAuthenticated,
                    ),
                    maxLines: null,
                    onSubmitted: _authService.isAuthenticated && !_isLoading
                        ? (_) => _sendMessage()
                        : null,
                  ),
                ),
                IconButton(
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  onPressed: _isLoading || !_authService.isAuthenticated
                      ? null
                      : _sendMessage,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
          if (!_authService.isAuthenticated)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.orange.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AuthScreen(),
                        ),
                      );
                    },
                    child: const Text('Хабарлама жіберу үшін кіру қажет'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(HelpDeskMessage message) {
    final hasAdminResponse = message.adminResponse != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Сообщение пользователя
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(16),
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.7,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.createdAt),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Ответ админа (если есть)
        if (hasAdminResponse)
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.admin_panel_settings, size: 16, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Text(
                        'Админ',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message.adminResponse!,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (message.respondedAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(message.respondedAt!),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
