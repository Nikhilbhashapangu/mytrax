import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mytrax/controllers/session_controller.dart';
import 'package:mytrax/main.dart';
import 'package:mytrax/models/session_model.dart';
import 'package:mytrax/unlock_button.dart';
import 'dart:math' as math;

class HomeScreen extends StatelessWidget {
  final controller = Get.find<SessionController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, 
      body: Stack(
        children: [
          AnimatedContainer(
            duration: Duration(seconds: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A0E27),
                  Color(0xFF1a1f3a),
                  Color(0xFF0A0E27),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Obx(() => CustomScrollView(
                  physics: BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: SizedBox(height: 20)),
                    _buildGreetingSection(),
                    SliverToBoxAdapter(child: SizedBox(height: 16)),
                    if (controller.suggestedSession.value != null &&
                        !controller.sessions.any((s) => s.isActive))
                      _buildSuggestedSession(),
                    if (controller.sessions.any((s) => s.isActive))
                      _buildActiveSessionSliver(),
                    _buildSessionsHeader(),
                    _buildSessionsGrid(),
                    SliverToBoxAdapter(
                        child:
                            SizedBox(height: 120)), 
                  ],
                )),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: controller.confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                particleDrag: 0.05,
                emissionFrequency: 0.05,
                numberOfParticles: 50,
                gravity: 0.1,
                shouldLoop: false,
                colors: [
                  Color(0xFF6C63FF),
                  Color(0xFF4ECDC4),
                  Color(0xFFFF6B6B),
                  Color(0xFFFFC107),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingSection() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: controller.fadeController,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Obx(() => Icon(
                            controller.getTimeSlotIcon(),
                            color: Color(0xFF4ECDC4),
                            size: 24,
                          )),
                      SizedBox(width: 8),
                      Text(
                        controller.getGreeting(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          foreground: Paint()
                            ..shader = LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                            ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Obx(() {
                    final totalToday = controller.sessions
                        .fold<int>(0, (sum, s) => sum + s.elapsedSeconds);
                    return Text(
                      totalToday > 0
                          ? '${controller.formatTime(totalToday)} tracked today'
                          : 'Ready to track your day?',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white60,
                      ),
                    );
                  }),
                ],
              ),
              const Spacer(),
              Obx(() => Container(
                    margin: EdgeInsets.only(top: 8),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFFFC107).withOpacity(0.4),
                          Color(0xFFFFB300).withOpacity(0.2)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      
                      
                      
                      
                      
                      
                      
                    ),
                    child: Row(
                      children: [
                        Text('🪙', style: TextStyle(fontSize: 16)),
                        SizedBox(width: 4),
                        Text(
                          '${controller.coins.value}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFFFFC107),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestedSession() {
    return SliverToBoxAdapter(
      child: Obx(() {
        final session = controller.suggestedSession.value;
        if (session == null) return SizedBox.shrink();

        return AnimatedBuilder(
          animation: controller.pulseController,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + (controller.pulseController.value * 0.02),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      session.color.withOpacity(0.2),
                      session.color.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: session.color.withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: session.color.withOpacity(0.3),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: session.color.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.stars, color: session.color, size: 16),
                              SizedBox(width: 4),
                              Text(
                                'SUGGESTED',
                                style: TextStyle(
                                  color: session.color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Spacer(),
                        if (session.streak > 0)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Color(0xFFFF6B6B).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.local_fire_department,
                                    color: Color(0xFFFF6B6B), size: 14),
                                SizedBox(width: 4),
                                Text(
                                  '${session.streak}',
                                  style: TextStyle(
                                    color: Color(0xFFFF6B6B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Text(
                      session.name,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined,
                            color: Colors.white70, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Target: ${session.targetMinutes} min',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(width: 16),
                        Icon(Icons.show_chart, color: Colors.white70, size: 16),
                        SizedBox(width: 4),
                        Text(
                          '${((session.elapsedSeconds / (session.targetMinutes * 60)) * 100).toStringAsFixed(0)}% done',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => controller.toggleSession(session.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: session.color,
                        foregroundColor: Colors.white,
                        padding:
                            EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 8,
                        shadowColor: session.color.withOpacity(0.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Start Now',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildActiveSessionSliver() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Active Now',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 12),
            _buildActiveSession(),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSession() {
    final activeSession = controller.sessions.firstWhere((s) => s.isActive);
    final progress =
        activeSession.elapsedSeconds / (activeSession.targetMinutes * 60);

    return AnimatedBuilder(
      animation: controller.pulseController,
      builder: (context, child) {
        return Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                activeSession.color.withOpacity(
                    0.1 + (controller.pulseController.value * 0.2)),
                activeSession.color.withOpacity(
                    0.3 + (controller.pulseController.value * 0.6)),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            
            
            
            
            
            
            
            
            border: Border.all(
              color: Colors.white70,
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: activeSession.color.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: activeSession.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'LIVE',
                                style: TextStyle(
                                  color: activeSession.color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          activeSession.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      strokeWidth: 14,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation(activeSession.color),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        controller.formatTimeLeft(
                          activeSession.elapsedSeconds,
                          activeSession.targetMinutes * 60,
                        ),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'remaining',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white54,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          controller.formatTime(activeSession.elapsedSeconds),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.refresh_rounded,
                    label: 'Reset',
                    color: Colors.white38,
                    onPressed: () => controller.resetSession(activeSession.id),
                  ),
                  _buildActionButton(
                    icon: Icons.pause_rounded,
                    label: 'Pause',
                    color: Colors.white24,
                    onPressed: () => controller.toggleSession(activeSession.id),
                    isPrimary: true,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isPrimary = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? color : color.withOpacity(0.2),
        foregroundColor: isPrimary ? Colors.white : color,
        padding: EdgeInsets.symmetric(
          horizontal: isPrimary ? 32 : 24,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: color.withOpacity(isPrimary ? 0 : 0.5),
            width: 2,
          ),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22),
          if (isPrimary) ...[
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSessionsHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Sessions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Obx(() => Text(
                      '${controller.sessions.where((s) => !s.isActive).length} sessions',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white54,
                      ),
                    )),
              ],
            ),
            _buildFAB(),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionsGrid() {
    return Obx(() {
      if (controller.sessions.isEmpty) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_task,
                    size: 64,
                    color: Color(0xFF6C63FF).withOpacity(0.5),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'No sessions yet',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap + to create your first session',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      final inactiveSessions =
          controller.sessions.where((s) => !s.isActive).toList();

      return SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.9,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return _buildSessionCard(inactiveSessions[index], index);
            },
            childCount: inactiveSessions.length,
          ),
        ),
      );
    });
  }

  Widget _buildSessionCard(Session session, int index) {
    final progress = session.elapsedSeconds / (session.targetMinutes * 60);

    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: GestureDetector(
              onLongPress: () => _showEditDialog(Get.context!, session),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1E2746),
                      Color(0xFF1a2139),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: session.color.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    
                    Text(
                      session.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    SizedBox(height: 10),

                    
                    Row(
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(progress * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 1),
                            Text(
                              controller.formatTime(session.elapsedSeconds),
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            strokeWidth: 5,
                            backgroundColor: Colors.white.withOpacity(0.08),
                            valueColor: AlwaysStoppedAnimation(session.color),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    
                    Row(
                      children: [
                        if (session.streak > 0) ...[
                          Icon(Icons.local_fire_department,
                              color: Color(0xFFFF6B6B), size: 12),
                          SizedBox(width: 3),
                          Text(
                            '${session.streak}',
                            style: TextStyle(
                              color: Color(0xFFFF6B6B),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Spacer(),
                        ] else
                          Spacer(),
                      ],
                    ),

                    const Spacer(),

                    
                    SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () => controller.toggleSession(session.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: session.color,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 4,
                        ),
                        child: Icon(Icons.play_arrow, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: () => _showAddSessionDialog(Get.context!),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
          ),
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF6C63FF).withOpacity(0.5),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Icon(
          Icons.add_rounded,
          size: 24,
          color: Colors.white,
        ),
      ),
    );
  }

  void _showAddSessionDialog(BuildContext context) {
    final nameController = TextEditingController();
    final targetController = TextEditingController(text: '45');
    Color selectedColor = Color(0xFF6C63FF);
    String? selectedTimeSlot;
    int selectedPriority = 3;

    final colors = [
      Color(0xFF6C63FF),
      Color(0xFF4ECDC4),
      Color(0xFFFF6B6B),
      Color(0xFFFFC107),
      Color(0xFF4CAF50),
      Color(0xFF9C27B0),
      Color(0xFFFF9800),
      Color(0xFF00BCD4),
    ];

    final timeSlots = [
      {'value': 'morning', 'label': 'Morning', 'icon': Icons.wb_sunny},
      {
        'value': 'afternoon',
        'label': 'Afternoon',
        'icon': Icons.wb_sunny_outlined
      },
      {'value': 'evening', 'label': 'Evening', 'icon': Icons.wb_twilight},
      {'value': 'night', 'label': 'Night', 'icon': Icons.nights_stay},
    ];

    Get.dialog(
      Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: Color(0xFF1E2746),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.95),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create New Session',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 24),
                TextField(
                  controller: nameController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Session Name',
                    labelStyle: TextStyle(color: Colors.white54),
                    hintText: 'e.g., Morning Workout',
                    hintStyle: TextStyle(color: Colors.white24),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xFF6C63FF), width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: targetController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Target Duration (minutes)',
                    labelStyle: TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xFF6C63FF), width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Priority Level',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                StatefulBuilder(
                  builder: (context, setState) => Row(
                    children: List.generate(5, (index) {
                      final priority = index + 1;
                      final isSelected = selectedPriority == priority;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => selectedPriority = priority),
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Color(0xFF6C63FF)
                                  : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Color(0xFF6C63FF)
                                    : Colors.white24,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              '$priority',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.white54,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Preferred Time',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                StatefulBuilder(
                  builder: (context, setState) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: timeSlots.map((slot) {
                      final isSelected = selectedTimeSlot == slot['value'];
                      return GestureDetector(
                        onTap: () => setState(
                            () => selectedTimeSlot = slot['value'] as String?),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(0xFF4ECDC4).withOpacity(0.2)
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? Color(0xFF4ECDC4)
                                  : Colors.white24,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                slot['icon'] as IconData,
                                color: isSelected
                                    ? Color(0xFF4ECDC4)
                                    : Colors.white54,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                slot['label'] as String,
                                style: TextStyle(
                                  color: isSelected
                                      ? Color(0xFF4ECDC4)
                                      : Colors.white70,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Color Theme',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                StatefulBuilder(
                  builder: (context, setState) => Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: colors.map((color) {
                      final isSelected = selectedColor == color;
                      return GestureDetector(
                        onTap: () => setState(() => selectedColor = color),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: Colors.white, width: 3)
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: color.withOpacity(0.6),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    )
                                  ]
                                : null,
                          ),
                          child: isSelected
                              ? Icon(Icons.check, color: Colors.white, size: 24)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          side: BorderSide(color: Colors.white24, width: 1.5),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF6C63FF).withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            if (nameController.text.isNotEmpty) {
                              controller.addSession(
                                nameController.text,
                                selectedColor,
                                int.tryParse(targetController.text) ?? 45,
                                timeSlot: selectedTimeSlot,
                                priority: selectedPriority,
                              );
                              Get.back();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Create Session',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, Session session) {
    Get.dialog(
      Dialog(
        backgroundColor: Color(0xFF1E2746),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                session.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 24),
              _buildMenuTile(
                icon: Icons.edit_rounded,
                title: 'Edit Session',
                color: Color(0xFF4ECDC4),
                onTap: () {
                  Get.back();
                  _showUpdateDialog(context, session);
                },
              ),
              _buildMenuTile(
                icon: Icons.bar_chart_rounded,
                title: 'View Statistics',
                color: Color(0xFF6C63FF),
                onTap: () {
                  Get.back();
                  _showSessionDetailStats(context, session);
                },
              ),
              _buildMenuTile(
                icon: Icons.refresh_rounded,
                title: 'Reset Progress',
                color: Color(0xFFFFC107),
                onTap: () {
                  controller.resetSession(session.id);
                  Get.back();
                },
              ),
              _buildMenuTile(
                icon: Icons.delete_rounded,
                title: 'Delete Session',
                color: Color(0xFFFF6B6B),
                onTap: () {
                  controller.deleteSession(session.id);
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUpdateDialog(BuildContext context, Session session) {
    final nameController = TextEditingController(text: session.name);
    final targetController =
        TextEditingController(text: session.targetMinutes.toString());
    Color selectedColor = session.color;
    String? selectedTimeSlot = session.preferredTimeSlot;
    int selectedPriority = session.priority;

    final colors = [
      Color(0xFF6C63FF),
      Color(0xFF4ECDC4),
      Color(0xFFFF6B6B),
      Color(0xFFFFC107),
      Color(0xFF4CAF50),
      Color(0xFF9C27B0),
      Color(0xFFFF9800),
      Color(0xFF00BCD4),
    ];

    final timeSlots = [
      {'value': 'morning', 'label': 'Morning', 'icon': Icons.wb_sunny},
      {
        'value': 'afternoon',
        'label': 'Afternoon',
        'icon': Icons.wb_sunny_outlined
      },
      {'value': 'evening', 'label': 'Evening', 'icon': Icons.wb_twilight},
      {'value': 'night', 'label': 'Night', 'icon': Icons.nights_stay},
    ];

    Get.dialog(
      Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: Color(0xFF1E2746),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.95),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Session',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 24),
                TextField(
                  controller: nameController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Session Name',
                    labelStyle: TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xFF6C63FF), width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: targetController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Target Duration (minutes)',
                    labelStyle: TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xFF6C63FF), width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Priority Level',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                StatefulBuilder(
                  builder: (context, setState) => Row(
                    children: List.generate(5, (index) {
                      final priority = index + 1;
                      final isSelected = selectedPriority == priority;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => selectedPriority = priority),
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Color(0xFF6C63FF)
                                  : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Color(0xFF6C63FF)
                                    : Colors.white24,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              '$priority',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.white54,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Preferred Time',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                StatefulBuilder(
                  builder: (context, setState) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: timeSlots.map((slot) {
                      final isSelected = selectedTimeSlot == slot['value'];
                      return GestureDetector(
                        onTap: () => setState(
                            () => selectedTimeSlot = slot['value'] as String?),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(0xFF4ECDC4).withOpacity(0.2)
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? Color(0xFF4ECDC4)
                                  : Colors.white24,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                slot['icon'] as IconData,
                                color: isSelected
                                    ? Color(0xFF4ECDC4)
                                    : Colors.white54,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                slot['label'] as String,
                                style: TextStyle(
                                  color: isSelected
                                      ? Color(0xFF4ECDC4)
                                      : Colors.white70,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Color Theme',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                StatefulBuilder(
                  builder: (context, setState) => Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: colors.map((color) {
                      final isSelected = selectedColor == color;
                      return GestureDetector(
                        onTap: () => setState(() => selectedColor = color),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: Colors.white, width: 3)
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: color.withOpacity(0.6),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    )
                                  ]
                                : null,
                          ),
                          child: isSelected
                              ? Icon(Icons.check, color: Colors.white, size: 24)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          side: BorderSide(color: Colors.white24, width: 1.5),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF6C63FF).withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            if (nameController.text.isNotEmpty) {
                              controller.updateSession(
                                session.id,
                                nameController.text,
                                selectedColor,
                                int.tryParse(targetController.text) ?? 45,
                                timeSlot: selectedTimeSlot,
                                priority: selectedPriority,
                              );
                              Get.back();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Update Session',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSessionDetailStats(BuildContext context, Session session) {
    final stats = _calculateSessionStats(session);
    final avgPerSession = (stats['timesCounted'] as int) > 0
        ? (stats['totalSeconds'] as int) ~/ (stats['timesCounted'] as int)
        : 0;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Color(0xFF1E2746),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: session.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      session.name,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
              _buildStatRow(
                  'Total Time',
                  controller.formatTime(stats['totalSeconds'] as int),
                  Color(0xFF00BCD4)),
              SizedBox(height: 12),
              _buildStatRow('Times Tracked', '${stats['timesCounted']} times',
                  Color(0xFF4CAF50)),
              SizedBox(height: 12),
              _buildStatRow('Days Active', '${stats['daysTracked']} days',
                  Color(0xFFFFC107)),
              SizedBox(height: 12),
              _buildStatRow('Average per Day',
                  controller.formatTime(avgPerSession), Color(0xFF9C27B0)),
              SizedBox(height: 12),
              _buildStatRow(
                  'Target', '${session.targetMinutes} min', Color(0xFFFF9800)),
              SizedBox(height: 12),
              _buildStatRow(
                  'Created',
                  DateFormat('MMM d, yyyy').format(session.createdDate),
                  Color(0xFF2196F3)),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF6C63FF),
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Center(
                  child: Text('Close', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.5), width: 1),
          ),
          child: Text(
            value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _calculateSessionStats(Session session) {
    int totalSeconds = 0;
    int timesCounted = 0;
    final daysSet = <String>{};

    for (var stat in controller.stats) {
      if (stat.sessionSeconds.containsKey(session.id)) {
        totalSeconds += stat.sessionSeconds[session.id]!;
        timesCounted++;
        daysSet.add(stat.date);
      }
    }

    return {
      'totalSeconds': totalSeconds,
      'timesCounted': timesCounted,
      'daysTracked': daysSet.length,
    };
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        margin: EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white38,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
