import 'package:flutter/material.dart';
import '../../widgets/navigation_option_card.dart';
import '../../data/featured_properties.dart';
import '../map/map_screen.dart';
import 'route_planning_screen.dart';
import 'ar_navigation_screen.dart';

class NavigationScreen extends StatelessWidget {
  const NavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final properties = FeaturedProperties.getProperties();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Маршрут және навигация'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NavigationOptionCard(
            title: 'Көрсетілім маршруты',
            description: 'Бірнеше объектіге бару ретін жоспарлау',
            icon: Icons.route,
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RoutePlanningScreen(
                    properties: properties,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          NavigationOptionCard(
            title: 'Карта және инфрақұрылым',
            description: 'Орналасқан жерді картадан көру',
            icon: Icons.map,
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MapScreen(
                    properties: properties,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          NavigationOptionCard(
            title: 'AR алдын ала қарау',
            description: 'Камера арқылы квартал масштабын көру',
            icon: Icons.camera_alt,
            color: Colors.purple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ARNavigationScreen(
                    properties: properties,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          NavigationOptionCard(
            title: 'Көлік және бағыттау',
            description: 'Қоғамдық көлік және қолжетімділік',
            icon: Icons.directions_transit,
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MapScreen(
                    properties: properties,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

