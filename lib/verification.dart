import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'theme_controller.dart';
import 'user_verification_model.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _fatherController = TextEditingController();
  final _addressController = TextEditingController();

  File? _profilePhoto;
  File? _idPhoto; // CNIC photo

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    // 🔁 Load previous verification data (if exists)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final verification =
      Provider.of<UserVerificationModel>(context, listen: false);

      if (verification.isVerified) {
        _nameController.text = verification.name ?? '';
        _fatherController.text = verification.fatherName ?? '';
        _addressController.text = verification.address ?? '';
        _profilePhoto = verification.profilePhoto;
        _idPhoto = verification.cnicPhoto; // ✅ load CNIC photo
        setState(() {});
      }
    });
  }

  Future<void> _pickImage(bool isProfile) async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        if (isProfile) {
          _profilePhoto = File(picked.path);
        } else {
          _idPhoto = File(picked.path);
        }
      });
    }
  }

  void _submitVerification() {
    if (!_formKey.currentState!.validate() ||
        _profilePhoto == null ||
        _idPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    Provider.of<UserVerificationModel>(context, listen: false).verifyUser(
      userName: _nameController.text,
      father: _fatherController.text,
      userAddress: _addressController.text,
      photo: _profilePhoto!,
      cnicPhoto: _idPhoto!, // ✅ pass CNIC photo
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Verification Successful"),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text("User Verification", style: TextStyle(color: theme.text)),
        iconTheme: IconThemeData(color: theme.accent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _imageTile(theme, "Profile Photo", _profilePhoto, true),
              _imageTile(theme, "ID Card Photo", _idPhoto, false),

              const SizedBox(height: 16),

              _field(theme, _nameController, "Full Name"),
              _field(theme, _fatherController, "Father Name"),
              _field(theme, _addressController, "Address", maxLines: 2),

              const SizedBox(height: 24),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accent,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _submitVerification,
                child: const Text("Submit Verification"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
      ThemeController theme,
      TextEditingController c,
      String label, {
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        validator: (v) => v!.isEmpty ? "Required" : null,
        style: TextStyle(color: theme.text),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: theme.surface,
          labelStyle: TextStyle(color: theme.mutedText),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _imageTile(
      ThemeController theme,
      String title,
      File? file,
      bool isProfile,
      ) {
    return Card(
      color: theme.surface,
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: file != null ? FileImage(file) : null,
          child: file == null ? const Icon(Icons.camera_alt) : null,
        ),
        title: Text(title, style: TextStyle(color: theme.text)),
        trailing: IconButton(
          icon: Icon(Icons.upload, color: theme.accent),
          onPressed: () => _pickImage(isProfile),
        ),
      ),
    );
  }
}
