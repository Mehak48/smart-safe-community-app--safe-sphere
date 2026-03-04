import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'theme_controller.dart';

class ReportIncidentPage extends StatefulWidget {
  const ReportIncidentPage({super.key});

  @override
  State<ReportIncidentPage> createState() => _ReportIncidentPageState();
}

class _ReportIncidentPageState extends State<ReportIncidentPage> {
  final ImagePicker _picker = ImagePicker();

  String _category = "Assault";
  String _severity = "Medium";
  final TextEditingController _descriptionController = TextEditingController();

  LatLng? _pickedLocation;
  final List<File?> _photos = List.filled(4, null);

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  int _currentIndex = 3; // ✅ BottomNavigationBar index (Incident)

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _pickedLocation = LatLng(33.6844, 73.0479);
      });
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _pickedLocation = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      setState(() {
        _pickedLocation = LatLng(33.6844, 73.0479);
      });
    }
  }

  Future<String> _saveImageLocally(File image) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        "${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}";
    final localFile = File("${dir.path}/$fileName");
    await localFile.writeAsBytes(await image.readAsBytes());
    return localFile.path;
  }

  Future<void> _saveIncidentLocally() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/incidents.json");

    List<dynamic> existingReports = [];
    if (await file.exists()) {
      final content = await file.readAsString();
      if (content.isNotEmpty) {
        existingReports = json.decode(content);
      }
    }

    List<String> savedImagePaths = [];
    for (var photo in _photos) {
      if (photo != null) {
        final path = await _saveImageLocally(photo);
        savedImagePaths.add(path);
      }
    }

    final dateTime = _selectedDate != null && _selectedTime != null
        ? DateTime(_selectedDate!.year, _selectedDate!.month,
        _selectedDate!.day, _selectedTime!.hour, _selectedTime!.minute)
        : DateTime.now();

    final report = {
      "id": DateTime.now().millisecondsSinceEpoch.toString(),
      "category": _category,
      "severity": _severity,
      "description": _descriptionController.text,
      "dateTime": dateTime.toIso8601String(),
      "location": {
        "lat": _pickedLocation!.latitude,
        "lng": _pickedLocation!.longitude,
      },
      "images": savedImagePaths,
    };

    existingReports.add(report);
    await file.writeAsString(json.encode(existingReports));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    if (_pickedLocation == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text("Report Incident", style: TextStyle(color: theme.text)),
        iconTheme: IconThemeData(color: theme.accent),
      ),

      // ✅ BottomNavigationBar added (same as other page)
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
              Navigator.pop(context);
              break;
            case 1:
              Navigator.pop(context);
              break;
            case 2:
              Navigator.pop(context);
              break;
            case 3:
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          _sectionTitle("Incident Category", theme),
          _dropdown(theme,
              value: _category,
              items: const [
                "Assault",
                "Harassment",
                "Theft",
                "Robbery",
                "Suspicious Activity",
                "Other"
              ],
              onChanged: (v) => setState(() => _category = v!)),

          const SizedBox(height: 16),
          _sectionTitle("Severity Level", theme),
          _dropdown(theme,
              value: _severity,
              items: const ["Low", "Medium", "High"],
              onChanged: (v) => setState(() => _severity = v!)),

          const SizedBox(height: 16),
          _sectionTitle("Incident Date & Time", theme),
          Row(
            children: [
              Expanded(
                child: _dateTimeButton(
                  theme,
                  text: _selectedDate == null
                      ? "Select Date"
                      : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                  icon: Icons.calendar_today,
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _dateTimeButton(
                  theme,
                  text: _selectedTime == null
                      ? "Select Time"
                      : _selectedTime!.format(context),
                  icon: Icons.access_time,
                  onTap: _pickTime,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          _sectionTitle("Description", theme),
          TextField(
            controller: _descriptionController,
            maxLines: 4,
            style: TextStyle(color: theme.text),
            decoration: InputDecoration(
              hintText: "Describe what happened...",
              hintStyle: TextStyle(color: theme.mutedText),
              filled: true,
              fillColor: theme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 20),
          _sectionTitle("Upload Photos", theme),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 4,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _pickImage(index),
                onLongPress: () {
                  if (_photos[index] != null) setState(() => _photos[index] = null);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _photos[index] == null
                      ? Icon(Icons.add_a_photo, color: theme.accent)
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _photos[index]!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),
          _sectionTitle("Incident Location", theme),
          Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.accent.withOpacity(0.4)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FlutterMap(
                options: MapOptions(
                  center: _pickedLocation!,
                  zoom: 14,
                  onTap: (_, point) => setState(() => _pickedLocation = point),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                    userAgentPackageName: 'com.semester.safetyapp',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _pickedLocation!,
                        width: 40,
                        height: 40,
                        child: Icon(Icons.location_pin, color: theme.accent, size: 36),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.accent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _submitIncident,
              child: const Text("Submit Incident", style: TextStyle(fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }

  /// 📅 DATE PICKER
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  /// ⏰ TIME PICKER
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Widget _dateTimeButton(ThemeController theme,
      {required String text, required IconData icon, required VoidCallback onTap}) =>
      InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: theme.accent, size: 18),
              const SizedBox(width: 8),
              Text(text, style: TextStyle(color: theme.text)),
            ],
          ),
        ),
      );

  /// 📷 PICK IMAGE (Camera + Gallery)
  Future<void> _pickImage(int index) async {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: Theme.of(context).primaryColor),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final XFile? img = await _picker.pickImage(source: ImageSource.camera);
                if (img != null) setState(() => _photos[index] = File(img.path));
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: Theme.of(context).primaryColor),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final XFile? img = await _picker.pickImage(source: ImageSource.gallery);
                if (img != null) setState(() => _photos[index] = File(img.path));
              },
            ),
            ListTile(
              leading: Icon(Icons.cancel, color: Colors.red),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, ThemeController theme) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(title,
        style: TextStyle(color: theme.text, fontWeight: FontWeight.w600, fontSize: 15)),
  );

  Widget _dropdown(ThemeController theme,
      {required String value, required List<String> items, required ValueChanged<String?> onChanged}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: theme.surface,
            style: TextStyle(color: theme.text),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
          ),
        ),
      );

  /// SUBMIT INCIDENT
  Future<void> _submitIncident() async {
    if (_descriptionController.text.isEmpty ||
        _pickedLocation == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    try {
      await _saveIncidentLocally();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Incident saved locally")));

      // Clear all fields
      setState(() {
        _descriptionController.clear();
        _photos.fillRange(0, 4, null);
        _category = "Assault";
        _severity = "Medium";
        _selectedDate = null;
        _selectedTime = null;
      });

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save incident: $e")));
    }
  }
}
