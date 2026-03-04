import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart'; // ✅ Needed for ThemeController
import 'theme_controller.dart';
import 'package:untitled7/incident_details.dart';

class IncidentListPage extends StatefulWidget {
  const IncidentListPage({super.key});

  @override
  State<IncidentListPage> createState() => _IncidentListPageState();
}

class _IncidentListPageState extends State<IncidentListPage> {
  List<Map<String, dynamic>> _incidents = [];

  @override
  void initState() {
    super.initState();
    _loadIncidents();
  }

  Future<void> _loadIncidents() async {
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

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text("All Incidents", style: TextStyle(color: theme.text)),
        iconTheme: IconThemeData(color: theme.accent),
      ),
      body: _incidents.isEmpty
          ? Center(
          child: Text("No incidents reported yet",
              style: TextStyle(color: theme.text)))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _incidents.length,
        itemBuilder: (context, index) {
          final incident = _incidents[index];
          return Card(
            color: theme.surface,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              title: Text(
                incident['category'] ?? "No Category",
                style: TextStyle(
                    color: theme.text, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                incident['severity'] ?? "No Severity",
                style: TextStyle(color: theme.mutedText),
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => IncidentDetailPage(
                      incident: incident,
                      theme: theme,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}