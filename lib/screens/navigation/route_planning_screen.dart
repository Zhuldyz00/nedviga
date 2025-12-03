import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/property.dart';
import '../map/map_screen.dart';

class RoutePlanningScreen extends StatefulWidget {
  final List<Property> properties;

  const RoutePlanningScreen({
    super.key,
    required this.properties,
  });

  @override
  State<RoutePlanningScreen> createState() => _RoutePlanningScreenState();
}

class _RoutePlanningScreenState extends State<RoutePlanningScreen> {
  final MapController _mapController = MapController();
  Property? _startPoint;
  Property? _endPoint;
  final List<Property> _waypoints = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Маршрут құрастыру'),
        actions: [
          if (_startPoint != null && _endPoint != null)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MapScreen(
                      properties: [
                        if (_startPoint != null) _startPoint!,
                        ..._waypoints,
                        if (_endPoint != null) _endPoint!,
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(51.129, 71.43),
                initialZoom: 8.0,
                minZoom: 5.0,
                maxZoom: 18.0,
                onTap: (tapPosition, point) {
                  // Handle tap on map
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.nedviga.app',
                ),
                MarkerLayer(
                  markers: [
                    if (_startPoint != null)
                      Marker(
                        point: LatLng(_startPoint!.latitude, _startPoint!.longitude),
                        width: 50,
                        height: 50,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow, color: Colors.white),
                        ),
                      ),
                    ..._waypoints.map((waypoint) {
                      return Marker(
                        point: LatLng(waypoint.latitude, waypoint.longitude),
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.place, color: Colors.white, size: 20),
                        ),
                      );
                    }),
                    if (_endPoint != null)
                      Marker(
                        point: LatLng(_endPoint!.latitude, _endPoint!.longitude),
                        width: 50,
                        height: 50,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.flag, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPropertySelector(
                  'Бастапқы нүкте',
                  _startPoint,
                  (property) {
                    setState(() {
                      _startPoint = property;
                    });
                  },
                  Colors.green,
                ),
                const SizedBox(height: 12),
                _buildPropertySelector(
                  'Мақсат нүкте',
                  _endPoint,
                  (property) {
                    setState(() {
                      _endPoint = property;
                    });
                  },
                  Colors.red,
                ),
                if (_waypoints.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ..._waypoints.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Chip(
                              label: Text(entry.value.name),
                              avatar: const Icon(Icons.place, size: 18),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _waypoints.removeAt(entry.key);
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add_location),
                    label: const Text('Аралық нүкте қосу'),
                    onPressed: () {
                      _showWaypointSelector();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertySelector(
    String label,
    Property? selected,
    Function(Property) onSelect,
    Color color,
  ) {
    return InkWell(
      onTap: () => _showPropertySelector(label, selected, onSelect),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                selected == null ? Icons.add_location : Icons.place,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selected?.name ?? label,
                style: TextStyle(
                  color: selected == null ? Colors.grey[600] : Colors.black,
                  fontWeight: selected == null ? FontWeight.normal : FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  void _showPropertySelector(
    String label,
    Property? current,
    Function(Property) onSelect,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.properties.length,
                itemBuilder: (context, index) {
                  final property = widget.properties[index];
                  final isSelected = current?.id == property.id;
                  return ListTile(
                    leading: Icon(
                      Icons.place,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                    ),
                    title: Text(property.name),
                    subtitle: Text(
                      property.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      onSelect(property);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWaypointSelector() {
    _showPropertySelector(
      'Аралық нүкте',
      null,
      (property) {
        setState(() {
          if (!_waypoints.any((d) => d.id == property.id)) {
            _waypoints.add(property);
          }
        });
      },
    );
  }
}

