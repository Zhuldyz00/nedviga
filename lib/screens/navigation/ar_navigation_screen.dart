import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../../models/property.dart';
import '../../theme/app_theme.dart';
import '../information/property_detail_screen.dart';

class ARNavigationScreen extends StatefulWidget {
  final List<Property> properties;

  const ARNavigationScreen({
    super.key,
    required this.properties,
  });

  @override
  State<ARNavigationScreen> createState() => _ARNavigationScreenState();
}

class _ARNavigationScreenState extends State<ARNavigationScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _hasPermissions = false;
  Position? _currentPosition;
  double? _compassHeading;
  StreamSubscription<CompassEvent>? _compassSubscription;
  List<ARPoint> _arPoints = [];
  bool _demoMode = false; // Режим демо для тестирования
  bool _showDebugInfo = true; // Показывать отладочную информацию

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _requestPermissions();
    _startCompass();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  Future<void> _requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final locationStatus = await Permission.location.request();

    if (cameraStatus.isGranted && locationStatus.isGranted) {
      setState(() {
        _hasPermissions = true;
      });
      _getCurrentLocation();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Камера және локация рұқсаттары қажет'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      if (_demoMode) {
        // Используем тестовые координаты (центр Мангистау)
        if (mounted) {
          setState(() {
            _currentPosition = Position(
              latitude: 43.65,
              longitude: 51.2,
              timestamp: DateTime.now(),
              accuracy: 10,
              altitude: 0,
              heading: 0,
              speed: 0,
              speedAccuracy: 0,
              altitudeAccuracy: 0,
              headingAccuracy: 0,
            );
          });
          _calculateARPoints();
        }
        return;
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('GPS қосылмаған. Демо режимін қолданыңыз.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
        _calculateARPoints();
      }
    } catch (e) {
      debugPrint('Location error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Локация алу қатесі: $e. Демо режимін қолданыңыз.'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Демо',
              onPressed: () {
                setState(() {
                  _demoMode = true;
                });
                _getCurrentLocation();
              },
            ),
          ),
        );
      }
    }
  }

  void _startCompass() {
    FlutterCompass.events?.listen((event) {
      if (mounted && event.heading != null) {
        setState(() {
          _compassHeading = event.heading;
        });
        _calculateARPoints();
      }
    }, onError: (error) {
      debugPrint('Compass error: $error');
      // Если компас не работает, используем значение по умолчанию
      if (mounted) {
        setState(() {
          _compassHeading = 0;
        });
        _calculateARPoints();
      }
    });
  }

  void _calculateARPoints() {
    if (_currentPosition == null) {
      debugPrint('⚠️ AR: Нет текущей позиции');
      return;
    }

    // Если компас не работает, используем 0
    final heading = _compassHeading ?? 0.0;
    if (_compassHeading == null) {
      debugPrint('⚠️ AR: Компас не работает, используем 0°');
    }

    final userLat = _currentPosition!.latitude;
    final userLng = _currentPosition!.longitude;

    debugPrint('📍 AR: Позиция - Lat: $userLat, Lng: $userLng');
    debugPrint('🧭 AR: Направление - $heading°');

    _arPoints = widget.properties.map((property) {
      final distance = Geolocator.distanceBetween(
        userLat,
        userLng,
        property.latitude,
        property.longitude,
      );

      final bearing = Geolocator.bearingBetween(
        userLat,
        userLng,
        property.latitude,
        property.longitude,
      );

      // Вычисляем угол относительно направления устройства
      double relativeAngle = bearing - heading;
      // Нормализуем угол от -180 до 180
      while (relativeAngle > 180) relativeAngle -= 360;
      while (relativeAngle < -180) relativeAngle += 360;

      return ARPoint(
        property: property,
        distance: distance,
        bearing: bearing,
        relativeAngle: relativeAngle,
      );
    }).where((point) {
      // В демо режиме показываем все точки, иначе только в радиусе 200км
      return _demoMode || point.distance <= 200000;
    }).toList();

    debugPrint('✅ AR: Найдено ${_arPoints.length} точек');

    // Сортируем по расстоянию
    _arPoints.sort((a, b) => a.distance.compareTo(b.distance));

    if (mounted) {
      setState(() {});
    }
  }

  String _formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.toInt()} м';
    } else {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)} км';
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _compassSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPermissions) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('AR Навигация'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Рұқсаттар қажет',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                'AR навигация үшін камера және локация рұқсаттары қажет',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _requestPermissions,
                child: const Text('Рұқсат беру'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isCameraInitialized) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('AR Навигация'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Навигация'),
        actions: [
          // Кнопка переключения демо режима
          IconButton(
            icon: Icon(_demoMode ? Icons.location_disabled : Icons.location_on),
            onPressed: () {
              setState(() {
                _demoMode = !_demoMode;
              });
              _getCurrentLocation();
            },
            tooltip: _demoMode ? 'Демо режим: Қосу' : 'Демо режим: Өшіру',
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _getCurrentLocation,
            tooltip: 'Орналасқан жерді жаңарту',
          ),
          // Кнопка отладки
          IconButton(
            icon: Icon(_showDebugInfo ? Icons.bug_report : Icons.bug_report_outlined),
            onPressed: () {
              setState(() {
                _showDebugInfo = !_showDebugInfo;
              });
            },
            tooltip: 'Отладочная информация',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Камера
          SizedBox.expand(
            child: CameraPreview(_cameraController!),
          ),
          
          // Компас
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: (_compassHeading ?? 0) * (math.pi / 180),
                    child: const Icon(
                      Icons.navigation,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(_compassHeading ?? 0).toInt()}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Отладочная информация
          if (_showDebugInfo && _currentPosition != null)
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Отладка:',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Позиция: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                    Text(
                      'Компас: ${(_compassHeading ?? 0).toStringAsFixed(1)}°',
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                    Text(
                      'Точек: ${_arPoints.length}',
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                    Text(
                      _demoMode ? 'Демо режим: ВКЛ' : 'Демо режим: ВЫКЛ',
                      style: TextStyle(
                        color: _demoMode ? Colors.green : Colors.red,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // AR точки интереса
          ..._arPoints.map((arPoint) {
            // В демо режиме показываем все точки, иначе только в поле зрения (±60 градусов для лучшей видимости)
            final maxAngle = _demoMode ? 180 : 60;
            if (arPoint.relativeAngle.abs() > maxAngle) return const SizedBox.shrink();

            // Вычисляем позицию на экране
            final screenWidth = MediaQuery.of(context).size.width;
            final screenHeight = MediaQuery.of(context).size.height;
            
            // Центр экрана
            final centerX = screenWidth / 2;
            final centerY = screenHeight / 2;
            
            // Смещение по горизонтали в зависимости от угла
            final offsetX = centerX + (arPoint.relativeAngle / maxAngle) * (screenWidth * 0.35);
            
            // Вертикальная позиция зависит от расстояния (ближе = ниже)
            final maxDistance = 50000.0;
            final normalizedDistance = (arPoint.distance / maxDistance).clamp(0.0, 1.0);
            final offsetY = centerY - 100 + (normalizedDistance * 200);

            return Positioned(
              left: offsetX - 60,
              top: offsetY,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PropertyDetailScreen(
                        property: arPoint.property,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 120,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryColor,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.place,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              arPoint.property.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.straighten,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDistance(arPoint.distance),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            arPoint.property.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),

          // Инструкция
          if (_arPoints.isEmpty && _currentPosition != null)
            Positioned(
              bottom: 100,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Жақын объектілер табылмады',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _demoMode
                          ? 'Демо режим координаттары: 51.129, 71.43'
                          : 'Көрсетілімге қолжетімді объектілер аймақта табылмады. Демо режимін қосып көріңіз.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (!_demoMode) ...[
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _demoMode = true;
                          });
                          _getCurrentLocation();
                        },
                        child: const Text('Демо режимін қосу'),
                      ),
                    ],
                  ],
                ),
              ),
            ),

          // Инструкция по использованию
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Камераны бағыттап, объектілерді AR форматында қараңыз',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ARPoint {
  final Property property;
  final double distance;
  final double bearing;
  final double relativeAngle;

  ARPoint({
    required this.property,
    required this.distance,
    required this.bearing,
    required this.relativeAngle,
  });
}

