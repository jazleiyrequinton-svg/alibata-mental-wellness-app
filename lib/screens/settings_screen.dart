import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _dailyCheckIn = true;
  bool _crisisAlerts = true;
  bool _weeklySummary = false;
  bool _privateMode = false;
  String _checkInTime = 'Evening';
  bool _isLoading = true;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;
    setState(() {
      _dailyCheckIn = prefs.getBool('dailyCheckIn') ?? true;
      _crisisAlerts = prefs.getBool('crisisAlerts') ?? true;
      _weeklySummary = prefs.getBool('weeklySummary') ?? false;
      _privateMode = prefs.getBool('privateMode') ?? false;
      _checkInTime = prefs.getString('checkInTime') ?? 'Evening';
      _isLoading = false;
    });
  }

  Future<void> _setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    setState(() => _isLoggingOut = true);

    try {
      await AuthService.logout();

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to log out: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.deepPurple,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _SettingsSection(
                  title: 'Notifications',
                  icon: Icons.notifications,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.today),
                      title: const Text('Daily check-in'),
                      subtitle: const Text(
                        'Gentle reminders to log your mood.',
                      ),
                      value: _dailyCheckIn,
                      onChanged: (value) {
                        setState(() => _dailyCheckIn = value);
                        _setBool('dailyCheckIn', value);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.warning),
                      title: const Text('Crisis alerts'),
                      subtitle: const Text(
                        'Keep urgent wellness warnings enabled.',
                      ),
                      value: _crisisAlerts,
                      onChanged: (value) {
                        setState(() => _crisisAlerts = value);
                        _setBool('crisisAlerts', value);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.summarize),
                      title: const Text('Weekly summary'),
                      subtitle: const Text(
                        'Review patterns from the past week.',
                      ),
                      value: _weeklySummary,
                      onChanged: (value) {
                        setState(() => _weeklySummary = value);
                        _setBool('weeklySummary', value);
                      },
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _checkInTime,
                      decoration: const InputDecoration(
                        labelText: 'Preferred check-in time',
                        prefixIcon: Icon(Icons.schedule),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Morning',
                          child: Text('Morning'),
                        ),
                        DropdownMenuItem(
                          value: 'Afternoon',
                          child: Text('Afternoon'),
                        ),
                        DropdownMenuItem(
                          value: 'Evening',
                          child: Text('Evening'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _checkInTime = value);
                        _setString('checkInTime', value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: 'Privacy',
                  icon: Icons.lock,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.visibility_off),
                      title: const Text('Private mode'),
                      subtitle: const Text(
                        'Hide personal details on shared screens.',
                      ),
                      value: _privateMode,
                      onChanged: (value) {
                        setState(() => _privateMode = value);
                        _setBool('privateMode', value);
                      },
                    ),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.cloud_done),
                      title: Text('Data sync'),
                      subtitle: Text(
                        'Profile and reflections are saved securely.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: 'Account',
                  icon: Icons.manage_accounts,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text('Log out'),
                      subtitle: const Text('Return to the sign-in screen.'),
                      trailing: _isLoggingOut
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: _isLoggingOut ? null : _logout,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const _SettingsSection(
                  title: 'Help and Safety',
                  icon: Icons.help_outline,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.menu_book),
                      title: Text('User support'),
                      subtitle: Text(
                        'Use each module at your own pace. Start with the objective, complete the reflection prompt, then review your saved entries and reports.',
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.privacy_tip),
                      title: Text('Privacy reminder'),
                      subtitle: Text(
                        'Reflections are personal wellness records. Share them only with trusted adults or guidance professionals when support is needed.',
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.medical_services),
                      title: Text('AI counseling disclaimer'),
                      subtitle: Text(
                        'AI responses are for wellness support only and do not replace professional counseling, psychological services, or emergency intervention.',
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.devices),
                      title: Text('Compatibility'),
                      subtitle: Text(
                        'Designed for modern Android devices and web browsers with an internet connection for cloud sync and AI-supported features.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.deepPurple),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}
