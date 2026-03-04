import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:untitled7/Sos_emergency%20screen.dart';
import 'package:untitled7/report_incidents.dart';
import 'theme_controller.dart';

class SafetyMapPage extends StatefulWidget {
  const SafetyMapPage({super.key});

  @override
  State<SafetyMapPage> createState() => _SafetyMapPageState();
}

class _SafetyMapPageState extends State<SafetyMapPage> {
  LatLng? _currentLocation;
  double _radiusKm = 2.0;
  List<Map<String, dynamic>> _incidents = [];

  int _currentIndex = 0; //  added for BottomNavigationBar

  @override
  void initState() {
    super.initState();
    _getUserLocation();
    _loadIncidentsFromFile();
  }

  Future<void> _getUserLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _currentLocation = LatLng(33.6844, 73.0479);
      });
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
      });
    } catch (_) {
      setState(() {
        _currentLocation = LatLng(33.6844, 73.0479);
      });
    }
  }

  Future<void> _loadIncidentsFromFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/incidents.json");

    if (await file.exists()) {
      final content = await file.readAsString();
      if (content.isNotEmpty) {
        final List<dynamic> data = json.decode(content);
        setState(() {
          _incidents = data.cast<Map<String, dynamic>>();
        });
      }
    }
  }

  bool _isInsideRadius(LatLng point) {
    if (_currentLocation == null) return false;
    final distance = const Distance()
        .as(LengthUnit.Kilometer, _currentLocation!, point);
    return distance <= _radiusKm;
  }

  int _incidentCountInsideRadius() {
    return _incidents.where((incident) {
      final location = incident['location'];
      if (location == null) return false;

      final lat = location['lat'];
      final lng = location['lng'];
      if (lat == null || lng == null) return false;

      return _isInsideRadius(LatLng(lat, lng));
    }).length;
  }

  Color _getRadiusColor() {
    final count = _incidentCountInsideRadius();

    if (count == 0) {
      return Colors.green.withOpacity(0.3);
    } else if (count <= 5) {
      return Colors.yellow.withOpacity(0.3);
    } else {
      return Colors.red.withOpacity(0.3);
    }
  }

  Color _getMarkerColor(String? severity) {
    switch (severity?.toLowerCase()) {
      case "high":
        return Colors.red;
      case "medium":
        return Colors.yellow.shade800;
      case "low":
        return Colors.green;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    if (_currentLocation == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text("Safety Map", style: TextStyle(color: theme.text)),
        iconTheme: IconThemeData(color: theme.accent),
      ),

      // ✅ FIXED BottomNavigationBar (correct place)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: theme.surface,
        selectedItemColor: theme.accent,
        unselectedItemColor: theme.mutedText,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _currentIndex = index);

          switch (index) {
            case 0:
              break;

            case 1:
              Navigator.pop(context);
              break;

            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SosEmergencyPage()),
              );
              break;

            case 3:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReportIncidentPage()),
              );
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            label: "Map",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.health_and_safety_outlined),
            label: "SOS",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            label: "Incident",
          ),
        ],
      ),

      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              center: _currentLocation!,
              zoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate:
                'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.safetyapp',
              ),

              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _currentLocation!,
                    radius: _radiusKm * 1000,
                    useRadiusInMeter: true,
                    color: _getRadiusColor(),
                    borderStrokeWidth: 2,
                    borderColor: _getRadiusColor().withOpacity(0.8),
                  ),
                ],
              ),

              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentLocation!,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.my_location,
                        color: Colors.blue, size: 30),
                  ),
                ],
              ),

              MarkerLayer(
                markers: _incidents.where((incident) {
                  final location = incident['location'];
                  if (location == null) return false;
                  return _isInsideRadius(
                      LatLng(location['lat'], location['lng']));
                }).map((incident) {
                  final location = incident['location'];
                  return Marker(
                    point: LatLng(location['lat'], location['lng']),
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.warning,
                      color: _getMarkerColor(incident['severity']),
                      size: 26,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.surface.withOpacity(0.95),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Safety Radius: ${_radiusKm.toStringAsFixed(1)} km",
                    style: TextStyle(
                        color: theme.text, fontWeight: FontWeight.w600),
                  ),
                  Slider(
                    min: 0.5,
                    max: 10,
                    divisions: 19,
                    value: _radiusKm,
                    activeColor: theme.accent,
                    onChanged: (value) {
                      setState(() => _radiusKm = value);
                    },
                  ),
                  Text(
                    "Green = Safe • Yellow = Moderate • Red = Danger",
                    style: TextStyle(color: theme.mutedText, fontSize: 12),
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
