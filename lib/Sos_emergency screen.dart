import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'Emergency_contact_page.dart';
import 'theme_controller.dart';

class SosEmergencyPage extends StatefulWidget {
  const SosEmergencyPage({super.key});

  @override
  State<SosEmergencyPage> createState() => _SosEmergencyPageState();
}

class _SosEmergencyPageState extends State<SosEmergencyPage>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  bool _isSosActive = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // 🔊 Siren
  Future<void> _playSiren() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(
      AssetSource('sounds/police-operation-siren-144229.mp3'),
      volume: 1.0,
    );
  }

  // 🚨 SOS MASTER FUNCTION
  void _triggerSOS() async {
    setState(() => _isSosActive = !_isSosActive);

    if (_isSosActive) {
      _controller.repeat(reverse: true);
      await _playSiren();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("SOS ACTIVATED! Emergency services alerted."),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      _controller.stop();
      await _audioPlayer.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text(
          "Emergency SOS",
          style: TextStyle(
            color: theme.text,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: theme.text),
      ),


      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [

            GestureDetector(
              onTap: _triggerSOS,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) {
                  return Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isSosActive
                          ? Colors.red[900]
                          : Colors.redAccent,
                      boxShadow: [
                        BoxShadow(
                          color: theme.isDarkMode
                              ? Colors.redAccent.withOpacity(0.6)
                              : Colors.redAccent.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        "SOS",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            ElevatedButton.icon(
              icon: const Icon(Icons.people),
              label: const Text("Trusted Contacts"),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EmergencyContactsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
