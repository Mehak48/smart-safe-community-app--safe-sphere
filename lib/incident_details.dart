import 'dart:io';
import 'package:flutter/material.dart';
import 'theme_controller.dart';

class IncidentDetailPage extends StatelessWidget {
  final Map<String, dynamic> incident;
  final ThemeController theme;

  const IncidentDetailPage({
    super.key,
    required this.incident,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> images = incident['images'] ?? [];

    // Parse dateTime
    final dateTime = incident['dateTime'] != null
        ? DateTime.tryParse(incident['dateTime'])
        : null;

    final location = incident['location'];

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text("Incident Details", style: TextStyle(color: theme.text)),
        iconTheme: IconThemeData(color: theme.accent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _section("Category", incident['category']),
          _section("Severity", incident['severity']),
          _section("Date", dateTime != null ? "${dateTime.day}/${dateTime.month}/${dateTime.year}" : "Not set"),
          _section("Time", dateTime != null ? "${dateTime.hour.toString().padLeft(2,'0')}:${dateTime.minute.toString().padLeft(2,'0')}" : "Not set"),
          _section("Description", incident['description']),
          const SizedBox(height: 12),
          _section("Location", location != null ? "Lat: ${location['lat']}, Lng: ${location['lng']}" : "Not set"),
          const SizedBox(height: 12),
          Text("Photos", style: TextStyle(color: theme.text, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          images.isEmpty
              ? Text("No images uploaded", style: TextStyle(color: theme.mutedText))
              : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: images.map<Widget>((imgPath) {
                final file = File(imgPath);
                if (!file.existsSync()) return const SizedBox(); // skip if file not exists
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      file,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _section(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: theme.text, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 4),
        Text(value ?? "Not available", style: TextStyle(color: theme.mutedText, fontSize: 14)),
      ]),
    );
  }
}
