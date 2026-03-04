import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled7/verification.dart';
import 'theme_controller.dart';
import 'user_verification_model.dart';

class PersonalInfoPage extends StatelessWidget {
  const PersonalInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);
    final user = Provider.of<UserVerificationModel>(context);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text("Personal Info", style: TextStyle(color: theme.text)),
        iconTheme: IconThemeData(color: theme.accent),
      ),
      body: user.isVerified
          ? Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: FileImage(user.profilePhoto!),
            ),
            const SizedBox(height: 16),

            _infoTile(theme, "Name", user.name!),
            _infoTile(theme, "Father Name", user.fatherName!),
            _infoTile(theme, "Address", user.address!),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VerificationPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Colors.white,
              ),
              child: Text("Edit"),
            ),
            Chip(
              label: const Text("Verified"),
              backgroundColor: Colors.green,
            ),

          ],
        ),
      )
          : const Center(child: Text("User not verified"),
      ),
    );
  }

  Widget _infoTile(ThemeController theme, String title, String value) {
    return Card(
      color: theme.surface,
      child: ListTile(
        title: Text(title, style: TextStyle(color: theme.mutedText)),
        subtitle: Text(value,
            style: TextStyle(color: theme.text, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
