import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'theme_controller.dart';

class TrustedContactsModel extends ChangeNotifier {
  List<Map<String, dynamic>> _contacts = [];

  List<Map<String, dynamic>> get contacts => _contacts;

  TrustedContactsModel() {
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('trusted_contacts');
    if (jsonString != null && jsonString.isNotEmpty) {
      _contacts =
      List<Map<String, dynamic>>.from(json.decode(jsonString) as List);
      notifyListeners();
    }
  }

  Future<void> addContact(String name, String number) async {
    _contacts.add({
      "title": name,
      "number": number,
      "icon": Icons.person,
    });
    await _saveContacts();
    notifyListeners();
  }

  Future<void> _saveContacts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('trusted_contacts', json.encode(_contacts));
  }

  Future<void> removeContact(int index) async {
    _contacts.removeAt(index);
    await _saveContacts();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _contacts.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('trusted_contacts');
    notifyListeners();
  }
}

class EmergencyContactsPage extends StatelessWidget {
  const EmergencyContactsPage({super.key});

  Widget _buildContactItem(
      Map<String, dynamic> contact,
      ThemeController theme,
      VoidCallback? onDelete,
      BuildContext context,
      ) {
    return Card(
      color: theme.surface,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(contact['icon'], color: Colors.redAccent),
        title: Text(
          contact['title'] ?? '',
          style: TextStyle(
            color: theme.text,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          contact['number'] ?? '',
          style: TextStyle(color: theme.mutedText),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.phone, color: Colors.green),
              onPressed: () async {
                final number = contact['number'];
                final Uri url = Uri.parse('tel:$number');

                try {
                  await launchUrl(
                    url,
                    mode: LaunchMode.externalApplication,
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Cannot open dialer")),
                  );
                }
              },
            ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }

  void _showAddContactDialog(BuildContext context) {
    final theme = Provider.of<ThemeController>(context, listen: false);
    final nameController = TextEditingController();
    final numberController = TextEditingController();
    final contactsProvider =
    Provider.of<TrustedContactsModel>(context, listen: false);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title:
        Text("Add Trusted Contact", style: TextStyle(color: theme.text)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: TextStyle(color: theme.text),
              decoration: InputDecoration(
                hintText: "Contact Name",
                hintStyle: TextStyle(color: theme.mutedText),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: numberController,
              style: TextStyle(color: theme.text),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "Phone Number",
                hintStyle: TextStyle(color: theme.mutedText),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: theme.accent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  numberController.text.isNotEmpty) {
                contactsProvider.addContact(
                  nameController.text,
                  numberController.text,
                );
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    return Consumer<TrustedContactsModel>(
      builder: (context, contactsProvider, _) => Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: theme.surface,
          title: Text(
            "Emergency Contacts",
            style: TextStyle(
              color: theme.text,
              fontWeight: FontWeight.bold,
            ),
          ),
          iconTheme: IconThemeData(color: theme.text),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              ...[
                {
                  "title": "Police Emergency",
                  "number": "15",
                  "icon": Icons.local_police
                },
                {
                  "title": "Ambulance",
                  "number": "1122",
                  "icon": Icons.medical_services
                },
                {
                  "title": "Fire Department",
                  "number": "16",
                  "icon": Icons.fire_truck
                },
                {
                  "title": "Women Helpline",
                  "number": "1098",
                  "icon": Icons.woman
                },
                {
                  "title": "Child Helpline",
                  "number": "1121",
                  "icon": Icons.child_care
                },
                {
                  "title": "Suicide Prevention",
                  "number": "0311-7786264",
                  "icon": Icons.health_and_safety
                },
              ].map((c) => _buildContactItem(c, theme, null, context)),
              const SizedBox(height: 12),
              if (contactsProvider.contacts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    "Trusted Contacts",
                    style: TextStyle(
                      color: theme.text,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ...contactsProvider.contacts.asMap().entries.map((entry) {
                final index = entry.key;
                final contact = entry.value;
                return _buildContactItem(
                  contact,
                  theme,
                      () => contactsProvider.removeContact(index),
                  context,
                );
              }),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: theme.accent,
          child: const Icon(Icons.add),
          onPressed: () => _showAddContactDialog(context),
        ),
      ),
    );
  }
}
