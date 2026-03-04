import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled7/Aanalytics.dart';
import 'package:untitled7/Emergency_contact_page.dart';
import 'package:untitled7/Setting_page.dart';
import 'package:untitled7/incident_list.dart';
import 'package:untitled7/personal_info.dart';
import 'package:untitled7/verification.dart';
import 'theme_controller.dart';
import 'user_verification_model.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Color getStatusColor(bool isVerified) {
    return isVerified ? Colors.green : Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);
    final verification = Provider.of<UserVerificationModel>(context);

    final bool isDark = theme.isDarkMode;

    final Color backgroundColor =
    isDark ? theme.background : const Color(0xFFE0F7FA);
    final Color surfaceColor = isDark ? theme.surface : Colors.white;
    final Color accentColor = theme.accent;
    final Color textColor = theme.text;
    final Color mutedText = theme.mutedText;

    final String status = verification.isVerified ? "Verified" : "Unverified";

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        title: Text("Profile", style: TextStyle(color: textColor)),
        iconTheme: IconThemeData(color: accentColor),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16), // Increased padding for edges
        child: Column(
          children: [
            // Avatar + Badge
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 40, // Slightly larger
                  backgroundColor: accentColor,
                  backgroundImage: verification.isVerified &&
                      verification.profilePhoto != null
                      ? FileImage(verification.profilePhoto!)
                      : null,
                  child: !verification.isVerified
                      ? Icon(
                    Icons.person,
                    size: 44,
                    color: surfaceColor,
                  )
                      : null,
                ),
                if (verification.isVerified)
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.green,
                    child: Icon(
                      Icons.check,
                      size: 16,
                      color: surfaceColor,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // Name
            Text(
              verification.isVerified
                  ? verification.name ?? "No Name"
                  : "Not Registered",
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            // Address
            Text(
              verification.isVerified
                  ? verification.address ?? "No Address"
                  : "No Address Yet",
              style: TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 8),

            // Trust Level
            Text(
              "Trust Level: ${verification.isVerified ? "Verified Member" : "Basic Member"}",
              style: TextStyle(
                color: verification.isVerified ? Colors.greenAccent : mutedText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 16),

            // Grid of actions
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 14, // Slightly larger spacing
                crossAxisSpacing: 14,
                childAspectRatio: 1.8,
                children: [
                  buildBox(
                    context: context,
                    icon: Icons.person_outline,
                    title: "Personal",
                    subtitle: "Info",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PersonalInfoPage()),
                      );
                    },
                    surfaceColor: surfaceColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    mutedText: mutedText,
                  ),
                  buildBox(
                    context: context,
                    icon: Icons.verified_user,
                    title: "Verification",
                    subtitle: status,
                    subtitleColor: getStatusColor(verification.isVerified),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const VerificationPage()),
                      );
                    },
                    surfaceColor: surfaceColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    mutedText: mutedText,
                  ),
                  buildBox(
                    context: context,
                    icon: Icons.warning_amber_rounded,
                    title: "Incidents",
                    subtitle: verification.isVerified
                        ? "Full Access"
                        : "Limited Access",
                    surfaceColor: surfaceColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    mutedText: mutedText,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => IncidentListPage()),
                      );
                    },
                  ),
                  buildBox(
                    context: context,
                    icon: Icons.settings,
                    title: "Settings",
                    subtitle: "Account",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => SettingPage()),
                      );
                    },
                    surfaceColor: surfaceColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    mutedText: mutedText,
                  ),
                  buildBox(
                    context: context,
                    icon: Icons.analytics_outlined,
                    title: "Analytics",
                    subtitle: "Reported Crime Analysis",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AnalyticsPage()),
                      );
                    },
                    surfaceColor: surfaceColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    mutedText: mutedText,
                  ),
                  buildBox(
                    context: context,
                    icon: Icons.contacts,
                    title: "Trusted Contacts",
                    subtitle: "Emergency contacts",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => EmergencyContactsPage()),
                      );
                    },
                    surfaceColor: surfaceColor,
                    accentColor: accentColor,
                    textColor: textColor,
                    mutedText: mutedText,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBox({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    Color? subtitleColor,
    VoidCallback? onTap,
    required Color surfaceColor,
    required Color accentColor,
    required Color textColor,
    required Color mutedText,
  }) {
    return Material(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 26, color: accentColor),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: subtitleColor ?? mutedText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
