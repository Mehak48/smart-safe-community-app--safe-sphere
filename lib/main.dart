import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:untitled7/Emergency_contact_page.dart';
import 'package:untitled7/splash.dart';

import 'theme_controller.dart';
import 'profile_page.dart';
import 'report_incidents.dart';
import 'Sos_emergency screen.dart';
import 'Map.dart';
import 'login.dart';
import 'user_verification_model.dart';
import 'incident_details.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => UserVerificationModel()),
        ChangeNotifierProvider(create: (_) => TrustedContactsModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashPage(),
    );
  }
}

// ================= HOME PAGE =================

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Map<String, dynamic>> recentIncidents = [];
  int _currentIndex = 1;
  @override
  void initState() {
    super.initState();
    _loadRecentIncidents();
  }

  Future<void> _loadRecentIncidents() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/incidents.json");

    if (!await file.exists()) return;

    final content = await file.readAsString();
    if (content.isEmpty) return;

    final List<dynamic> data = json.decode(content);
    final incidents = data.cast<Map<String, dynamic>>();

    // 🔥 SORT BY LATEST
    incidents.sort((a, b) {
      final aTime = a['timestamp'] ?? a['createdAt'];
      final bTime = b['timestamp'] ?? b['createdAt'];
      return bTime.toString().compareTo(aTime.toString());
    });

    setState(() {
      recentIncidents = incidents.take(5).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);
    final verification = Provider.of<UserVerificationModel>(context);

    final bool isDark = theme.isDarkMode;
    final bool isVerified = verification.isVerified;

    final Color backgroundColor =
    isDark ? const Color(0xFF0C1825) : const Color(0xFFF4F6F8);
    final Color cardColor = isDark ? const Color(0xFF16273E) : Colors.white;
    final Color accentColor = const Color(0xFF48D1CC);
    final Color textColor =
    isDark ? Colors.white : const Color(0xFF1E293B);
    final Color mutedText =
    isDark ? Colors.white70 : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: cardColor,
        title: Row(
          children: [
            Image.asset("assets/images/logo.png", height: 40),
            const SizedBox(width: 8),
            Text(
              "Safe Sphere",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.account_circle_outlined,
                size: 34, color: accentColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.teal,
                    width: 4,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      "Verification Status",
                      style: TextStyle(color: mutedText),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isVerified ? "VERIFIED" : "NOT VERIFIED",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Icon(
                      isVerified ? Icons.check_circle : Icons.cancel,
                      size: 48,
                      color: isVerified ? Colors.greenAccent : Colors.redAccent,
                    ),
                  ],
                ),
              ),
            ),

            // ⚡ QUICK ACTIONS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _actionCard(
                    icon: Icons.assignment_late_outlined,
                    label: "Report",
                    cardColor: cardColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    onTap: () {
                      if (isVerified) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ReportIncidentPage()),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  "Only verified users can report incidents")),
                        );
                      }
                    },
                  ),
                  _actionCard(
                    icon: Icons.health_and_safety_outlined,
                    label: "SOS",
                    cardColor: cardColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => SosEmergencyPage()),
                      );
                    },
                  ),
                  _actionCard(
                    icon: Icons.location_on_outlined,
                    label: "Map",
                    cardColor: cardColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => SafetyMapPage()),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 🧾 RECENT INCIDENTS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Recent Incidents",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor),
                ),
              ),
            ),

            const SizedBox(height: 8),

            ...recentIncidents.map((incident) {
              return Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Card(
                  color: cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.warning_amber, color: accentColor),
                    title: Text(
                      incident['category'] ?? "No Category",
                      style: TextStyle(color: textColor),
                    ),
                    subtitle: Text(
                      incident['severity'] ?? "",
                      style: TextStyle(color: mutedText),
                    ),
                    trailing: Icon(Icons.chevron_right, color: accentColor),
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
                ),
              );
            }).toList(),

            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: cardColor,
        selectedItemColor: accentColor,
        unselectedItemColor: mutedText,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _currentIndex = index);

          switch (index) {
            case 0:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SafetyMapPage()),
              );
              break;

            case 1:
            // Home — do nothing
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


    );
  }
}


Widget _actionCard({
  required IconData icon,
  required String label,
  required Color cardColor,
  required Color accentColor,
  required Color textColor,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: accentColor, size: 30),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor)),
        ],
      ),
    ),
  );
}
