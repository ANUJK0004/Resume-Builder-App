import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final Function(bool)? onThemeChanged; // <-- add callback

  const SettingsScreen({super.key, this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('isDarkTheme') ?? false;
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
    });
  }

  void _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkTheme', value);

    setState(() {
      _darkMode = value;
    });

    widget.onThemeChanged?.call(value); // <-- trigger app rebuild

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_darkMode ? "Dark Mode Enabled" : "Dark Mode Disabled"),
        backgroundColor: _darkMode ? Colors.indigo : Colors.grey,
      ),
    );
  }

  void _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', value);

    setState(() {
      _notificationsEnabled = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_notificationsEnabled
            ? "Notifications Enabled"
            : "Notifications Disabled"),
        backgroundColor: _notificationsEnabled ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: Icon(Icons.dark_mode,
                color: Theme.of(context).colorScheme.primary),
            title: const Text("Dark Mode"),
            value: _darkMode,
            onChanged: _toggleDarkMode,
          ),
          SwitchListTile(
            secondary: Icon(Icons.notifications,
                color: Theme.of(context).colorScheme.secondary),
            title: const Text("Enable Notifications"),
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.info,
                color: Theme.of(context).colorScheme.primary),
            title: const Text("About"),
            subtitle: const Text("Resume Builder v1.0"),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "Resume Builder",
                applicationVersion: "1.0.0",
                applicationLegalese: "© 2025 Resume Builder Inc.",
              );
            },
          ),
        ],
      ),
    );
  }
}