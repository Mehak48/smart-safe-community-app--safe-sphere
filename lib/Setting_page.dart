import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled7/login.dart';
import 'package:untitled7/user_verification_model.dart';
import 'theme_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';


class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text(
          "Settings",
          style: TextStyle(color: theme.text),
        ),
        iconTheme: IconThemeData(color: theme.accent),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Card(
              color: theme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SwitchListTile(
                title: Text(
                  "Dark Mode",
                  style: TextStyle(color: theme.text),
                ),
                activeColor: theme.accent,
                value: theme.isDarkMode,
                onChanged: theme.toggleTheme,
              ),
            ),

            const SizedBox(height: 16),

            Card(
              color: theme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.red.withOpacity(0.15),
                  child: const Icon(Icons.logout, color: Colors.red),
                ),
                title: Text(
                  "Logout",
                  style: TextStyle(
                    color: theme.text,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () async {
                  Provider.of<UserVerificationModel>(context, listen: false).clearData();

                  await FirebaseAuth.instance.signOut();

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                        (route) => false,
                  );
                },

              ),
            ),
          ],
        ),
      ),
    );
  }
}
