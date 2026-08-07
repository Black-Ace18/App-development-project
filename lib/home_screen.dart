import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';
import 'upload_project_screen.dart';
import 'project_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String userName = "User";
  String userId = "";

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final data = await _firebaseService.getUserInfo(user.uid);
      setState(() {
        userName = data?['name'] ?? "User";
        userId = data?['idNumber'] ?? "";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple, Colors.pinkAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --------------------
                  // Welcome Header
                  // --------------------
                  Text(
                    "Welcome, $userName!",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "ID: $userId",
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --------------------
                  // SPEEDOMETER DASHBOARD
                  // --------------------
                  StreamBuilder<Map<String, int>>(
                    stream: _firebaseService.getCaseStatusCounts(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      final data = snapshot.data!;
                      final int ideating = data["Ideating"] ?? 0;
                      final int processing = data["Processing"] ?? 0;
                      final int done = data["Done"] ?? 0;

                      return Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: const [
                            BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Case Status Overview",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // 3 Gauges Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: _GaugeCard(
                                    title: "Ideating",
                                    count: ideating,
                                    color: Colors.blue,
                                    max: max(ideating, 10),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _GaugeCard(
                                    title: "Processing",
                                    count: processing,
                                    color: Colors.orange,
                                    max: max(processing, 10),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _GaugeCard(
                                    title: "Done",
                                    count: done,
                                    color: Colors.green,
                                    max: max(done, 10),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // --------------------
                  // ACTION BUTTONS
                  // --------------------
                  GridView.count(
                    crossAxisCount: 1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 3.8,
                    mainAxisSpacing: 14,
                    children: [
                      _buildActionCard(
                        title: "Submit Case",
                        icon: Icons.upload_file,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const UploadProjectScreen()),
                        ),
                      ),
                      _buildActionCard(
                        title: "View All Cases",
                        icon: Icons.list_alt,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProjectListScreen()),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // --------------------
                  // LOGOUT
                  // --------------------
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.pushNamedAndRemoveUntil(
                            context, '/', (_) => false);
                      },
                      icon: const Icon(Icons.logout, color: Colors.blue),
                      label: const Text(
                        "Logout",
                        style: TextStyle(color: Colors.blue),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------
  // Beautiful Home Buttons
  // --------------------------------------------------------
  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient:
              const LinearGradient(colors: [Colors.white, Colors.white70]),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Colors.purple),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------
// GAUGE CARD WIDGET
// --------------------------------------------------------
class _GaugeCard extends StatelessWidget {
  final String title;
  final int count;
  final int max;
  final Color color;

  const _GaugeCard({
    required this.title,
    required this.count,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final double gaugeSize = min(MediaQuery.of(context).size.width / 5, 110);

    return Column(
      children: [
        SizedBox(
          height: gaugeSize,
          width: gaugeSize,
          child: CustomPaint(
            painter: _CircularGaugePainter(
              value: count,
              maxValue: max,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "$title\n$count",
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------
// CUSTOM CIRCULAR GAUGE PAINTER
// --------------------------------------------------------
class _CircularGaugePainter extends CustomPainter {
  final int value;
  final int maxValue;
  final Color color;

  _CircularGaugePainter({
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = max(4, size.width * 0.10).toDouble();

    // Background arc
    final backgroundPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - stroke,
    );

    canvas.drawArc(arcRect, pi, pi, false, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = pi * (value / max(1, maxValue));
    canvas.drawArc(arcRect, pi, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
