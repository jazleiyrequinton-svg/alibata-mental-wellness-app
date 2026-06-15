import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/focus_banner.dart';
import 'monitoring_dashboard_screen.dart';
import 'affective_awareness_screen.dart';
import 'life_stress_regulation_screen.dart';
import 'inner_integrity_screen.dart';
import 'belonging_screen.dart';
import 'altruism_screen.dart';
import 'trust_screen.dart';
import 'adaptive_resilience_screen.dart';
import 'ai_counselor_screen.dart';
import 'emotion_analytics_screen.dart';
import 'emotional_timeline_screen.dart';
import 'crisis_alert_screen.dart';
import 'pdf_report_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final Future<String> _roleFuture = FirestoreService.getCurrentUserRole()
      .catchError((_) => 'student');

  Widget buildPillarCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget screen,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },

      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.15 * 255).round()),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(icon, size: 42, color: Colors.white),

              const SizedBox(height: 12),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ALIBATA"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService.logout();
            },
          ),
        ],
      ),
      body: FutureBuilder<String>(
        future: _roleFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load access rights: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final role = snapshot.data ?? 'student';
          final canMonitor = [
            'teacher',
            'counselor',
            'parent',
            'admin',
          ].contains(role);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const FocusBanner(
                  label: "Today's focus",
                  text:
                      'Name what you feel, choose one helpful step, and notice your wellness pattern over time.',
                  color: Colors.deepPurple,
                  icon: Icons.explore,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1,
                    children: [
                      buildPillarCard(
                        context,
                        "Affective Awareness",
                        Icons.psychology,
                        Colors.deepPurple,
                        const AffectiveAwarenessScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Life-Stress Regulation",
                        Icons.self_improvement,
                        Colors.blue,
                        const LifeStressRegulationScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Inner Integrity",
                        Icons.favorite,
                        Colors.red,
                        const InnerIntegrityScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Belonging",
                        Icons.groups,
                        Colors.orange,
                        const BelongingScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Altruism",
                        Icons.volunteer_activism,
                        Colors.green,
                        const AltruismScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Trust",
                        Icons.handshake,
                        Colors.teal,
                        const TrustScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Adaptive Resilience",
                        Icons.shield,
                        Colors.indigo,
                        const AdaptiveResilienceScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "AI Counselor",
                        Icons.smart_toy,
                        Colors.purple,
                        const AICounselorScreen(),
                      ),
                      if (canMonitor)
                        buildPillarCard(
                          context,
                          "Monitoring",
                          Icons.remove_red_eye,
                          Colors.deepOrange,
                          const MonitoringDashboardScreen(),
                        ),
                      buildPillarCard(
                        context,
                        "Emotion Analytics",
                        Icons.analytics,
                        Colors.deepPurpleAccent,
                        const EmotionAnalyticsScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Emotional Timeline",
                        Icons.show_chart,
                        Colors.pink,
                        const EmotionalTimelineScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Crisis Detection",
                        Icons.warning,
                        Colors.red,
                        const CrisisAlertScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "PDF Reports",
                        Icons.picture_as_pdf,
                        Colors.brown,
                        const PDFReportScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Profile",
                        Icons.person,
                        Colors.blueGrey,
                        const ProfileScreen(),
                      ),
                      buildPillarCard(
                        context,
                        "Settings",
                        Icons.settings,
                        Colors.grey,
                        const SettingsScreen(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
