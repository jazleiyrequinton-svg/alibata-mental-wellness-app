import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final messenger = ScaffoldMessenger.of(context);
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please enter your display name.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await FirestoreService.updateCurrentUserProfile(displayName: name);

      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Unable to update profile: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirestoreService.streamCurrentUserProfile(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data();
          final displayName =
              data?['displayName'] as String? ??
              user?.displayName ??
              user?.email?.split('@').first ??
              'ALIBATA User';
          final role = data?['role'] as String? ?? 'student';
          final createdAt = data?['createdAt'];

          if (!_nameController.selection.isValid &&
              _nameController.text.isEmpty) {
            _nameController.text = displayName;
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ProfileHeader(
                displayName: displayName,
                email: user?.email ?? 'No email connected',
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Account Details',
                icon: Icons.badge,
                children: [
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Role',
                      prefixIcon: Icon(Icons.school),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(_formatRole(role)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Roles are assigned by admins after verification.',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveProfile,
                      icon: _isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(_isSaving ? 'Saving...' : 'Save Profile'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Account Security',
                icon: Icons.shield,
                children: [
                  _InfoTile(
                    icon: Icons.email,
                    label: 'Email verified',
                    value: user?.emailVerified == true
                        ? 'Verified'
                        : 'Not verified',
                    color: user?.emailVerified == true
                        ? Colors.green
                        : Colors.red,
                  ),
                  _InfoTile(
                    icon: Icons.calendar_month,
                    label: 'Member since',
                    value: _formatDate(createdAt),
                    color: Colors.deepPurple,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const _SectionCard(
                title: 'Wellness Snapshot',
                icon: Icons.emoji_emotions,
                children: [
                  _InfoTile(
                    icon: Icons.favorite,
                    label: 'Emotional status',
                    value: 'Stable',
                    color: Colors.green,
                  ),
                  _InfoTile(
                    icon: Icons.self_improvement,
                    label: 'Recommended focus',
                    value: 'Daily check-in',
                    color: Colors.orange,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  static String _formatRole(String role) {
    return role[0].toUpperCase() + role.substring(1);
  }

  static String _formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.month}/${date.day}/${date.year}';
    }

    return 'Recently';
  }
}

class _ProfileHeader extends StatelessWidget {
  final String displayName;
  final String email;

  const _ProfileHeader({required this.displayName, required this.email});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: Colors.white,
            child: Text(
              displayName.isNotEmpty ? displayName[0].toUpperCase() : 'A',
              style: const TextStyle(
                color: Colors.deepPurple,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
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
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withAlpha((0.12 * 255).round()),
        child: Icon(icon, color: color),
      ),
      title: Text(label),
      trailing: Text(
        value,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
