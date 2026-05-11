import 'dart:convert';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:mytrax/models/day_stats_model.dart';
import 'package:mytrax/models/reward_model.dart';
import 'package:mytrax/models/session_model.dart';

class SessionController extends GetxController
    with GetTickerProviderStateMixin {
  final storage = GetStorage();
  final sessions = <Session>[].obs;
  final stats = <DayStats>[].obs;
  final rewards = <Reward>[].obs;
  final coins = 0.obs;
  final points = 0.obs; 
  final notificationPlugin = FlutterLocalNotificationsPlugin();
  static const platform = MethodChannel('com.example.mytrax/widget');
  DateTime? lastStatsSave;
  DateTime? lastNotificationUpdate;

  final currentTimeSlot = ''.obs;
  final suggestedSession = Rx<Session?>(null);

  late AnimationController fadeController;
  late AnimationController scaleController;
  late AnimationController pulseController;
  late ConfettiController confettiController;

  @override
  void onInit() {
    super.onInit();

    fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    scaleController = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );

    pulseController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    confettiController = ConfettiController(
      duration: Duration(seconds: 3),
    );

    loadSessions();
    loadStats();
    loadRewards();
    loadCoins();
    loadPoints(); 
    checkDayReset();
    startTimer();
    setupWidgetListener();
    updateWidget();
    updateTimeSlot();
    setupNotificationListener();
    fadeController.forward();
  }

  @override
  void onClose() {
    fadeController.dispose();
    scaleController.dispose();
    pulseController.dispose();
    confettiController.dispose();
    super.onClose();
  }

  void setupNotificationListener() {
    notificationChannel.setMethodCallHandler((call) async {
      print('Notification action received: ${call.method}');

      switch (call.method) {
        case 'toggleSession':
          final sessionId = call.arguments['sessionId'] as String?;
          if (sessionId != null) {
            toggleSession(sessionId);
          }
          break;
        case 'resetSession':
          final sessionId = call.arguments['sessionId'] as String?;
          if (sessionId != null) {
            resetSession(sessionId);
          }
          break;
      }
    });
  }

  void updateTimeSlot() {
    final hour = DateTime.now().hour;
    String slot;

    if (hour >= 5 && hour < 12) {
      slot = 'morning';
    } else if (hour >= 12 && hour < 17) {
      slot = 'afternoon';
    } else if (hour >= 17 && hour < 21) {
      slot = 'evening';
    } else {
      slot = 'night';
    }

    currentTimeSlot.value = slot;
    updateSuggestedSession();

    Future.delayed(Duration(minutes: 1), updateTimeSlot);
  }

  void updateSuggestedSession() {
    final inactiveSessions = sessions.where((s) => !s.isActive).toList();

    if (inactiveSessions.isEmpty) {
      suggestedSession.value = null;
      return;
    }

    final matchingSlot = inactiveSessions
        .where((s) => s.preferredTimeSlot == currentTimeSlot.value)
        .toList();

    final candidates =
        matchingSlot.isNotEmpty ? matchingSlot : inactiveSessions;

    candidates.sort((a, b) {
      final aPriority = a.priority * 100;
      final bPriority = b.priority * 100;

      final aCompletion = (a.elapsedSeconds / (a.targetMinutes * 60)) * 50;
      final bCompletion = (b.elapsedSeconds / (b.targetMinutes * 60)) * 50;

      final aScore = aPriority - aCompletion + (a.streak * 10);
      final bScore = bPriority - bCompletion + (b.streak * 10);

      return bScore.compareTo(aScore);
    });

    suggestedSession.value = candidates.first;
  }

  void setupWidgetListener() {
    platform.setMethodCallHandler((call) async {
      if (call.method == 'onWidgetAction') {
        final action = call.arguments['action'];
        final sessionId = call.arguments['session_id'];

        if (action == 'TOGGLE_SESSION') {
          toggleSession(sessionId);
        } else if (action == 'RESET_SESSION') {
          resetSession(sessionId);
        }
      }
    });
  }

  void loadSessions() {
    final data = storage.read('sessions');
    if (data != null) {
      final list = jsonDecode(data) as List;
      sessions.value = list.map((e) => Session.fromJson(e)).toList();
    }
  }

  void saveSessions() {
    storage.write(
        'sessions', jsonEncode(sessions.map((e) => e.toJson()).toList()));
  }

  void loadStats() {
    final data = storage.read('stats');
    if (data != null) {
      final list = jsonDecode(data) as List;
      stats.value = list.map((e) => DayStats.fromJson(e)).toList();
    }
  }

  void saveStats() {
    storage.write('stats', jsonEncode(stats.map((e) => e.toJson()).toList()));
  }

  void loadRewards() {
    final data = storage.read('rewards');
    if (data != null) {
      final list = jsonDecode(data) as List;
      rewards.value = list.map((e) => Reward.fromJson(e)).toList();
    }
  }

  void saveRewards() {
    storage.write(
        'rewards', jsonEncode(rewards.map((e) => e.toJson()).toList()));
    
    rewards.refresh();
  }

  void loadCoins() {
    coins.value = storage.read('coins') ?? 0;
  }

  void saveCoins() {
    storage.write('coins', coins.value);
  }

  
  void loadPoints() {
    points.value = storage.read('points') ?? 0;
  }

  void savePoints() {
    storage.write('points', points.value);
  }

  void addCoins(int amount) {
    coins.value += amount;
    saveCoins();
  }

  
  void addPoints(int amount) {
    points.value += amount;
    savePoints();
  }

  void checkDayReset() {
    final lastDate = storage.read('lastDate');
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (lastDate != today) {
      saveTodayStats();
      updateStreaks();

      for (var session in sessions) {
        session.elapsedSeconds = 0;
        session.coinsAwarded = 0; 
        session.isActive = false;
      }
      saveSessions();
      storage.write('lastDate', today);
    }
  }

  void updateStreaks() {
    final yesterday = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(Duration(days: 1)));
    final yesterdayStats = stats.firstWhereOrNull((s) => s.date == yesterday);

    for (var session in sessions) {
      if (yesterdayStats != null &&
          yesterdayStats.sessionSeconds.containsKey(session.id) &&
          yesterdayStats.sessionSeconds[session.id]! > 0) {
        session.streak++;
      } else {
        session.streak = 0;
      }
    }
  }

  void saveTodayStats() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final sessionSeconds = <String, int>{};
    int total = 0;

    for (var session in sessions) {
      sessionSeconds[session.id] = session.elapsedSeconds;
      total += session.elapsedSeconds;
    }

    final todayStats = DayStats(
      date: today,
      sessionSeconds: sessionSeconds,
      totalSeconds: total,
    );

    stats.removeWhere((s) => s.date == today);
    stats.insert(0, todayStats);

    if (stats.length > 90) {
      stats.value = stats.sublist(0, 90);
    }

    saveStats();
    updateWidget();
  }

  void addSession(String name, Color color, int targetMinutes,
      {String? timeSlot, int priority = 3, List<String> tags = const []}) {
    final session = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      color: color,
      targetMinutes: targetMinutes,
      lastUpdated: DateTime.now(),
      createdDate: DateTime.now(),
      preferredTimeSlot: timeSlot,
      priority: priority,
      tags: tags,
    );
    sessions.add(session);
    saveSessions();
    updateWidget();
    updateSuggestedSession();

    scaleController.forward(from: 0);
  }

  void updateSession(String id, String name, Color color, int targetMinutes,
      {String? timeSlot, int priority = 3, List<String> tags = const []}) {
    final index = sessions.indexWhere((s) => s.id == id);
    if (index != -1) {
      sessions[index].name = name;
      sessions[index].color = color;
      sessions[index].targetMinutes = targetMinutes;
      sessions[index].preferredTimeSlot = timeSlot;
      sessions[index].priority = priority;
      sessions[index].tags = tags;
      saveSessions();
      updateWidget();
      updateSuggestedSession();
    }
  }

  void deleteSession(String id) {
    sessions.removeWhere((s) => s.id == id);
    saveSessions();
    updateWidget();
    updateSuggestedSession();
  }

  void toggleSession(String id) {
    final session = sessions.firstWhere((s) => s.id == id);

    if (session.isActive) {
      session.isActive = false;
      session.lastUpdated = DateTime.now();
      updateNotification(session);
    } else {
      final activeSession = sessions.firstWhereOrNull((s) => s.isActive);
      if (activeSession != null) {
        activeSession.isActive = false;
        activeSession.lastUpdated = DateTime.now();
        updateNotification(activeSession);
      }

      session.isActive = true;
      session.lastUpdated = DateTime.now();
      showNotification(session);
    }

    saveSessions();
    updateWidget();
    updateSuggestedSession();
    sessions.refresh();
  }

  void resetSession(String id) {
    final session = sessions.firstWhere((s) => s.id == id);
    session.elapsedSeconds = 0;
    session.coinsAwarded =
        0; 
    session.isActive = false;
    session.lastUpdated = DateTime.now();
    cancelNotification();
    saveSessions();
    updateWidget();
    sessions.refresh();
  }

  void completeSession(String id) {
    final session = sessions.firstWhere((s) => s.id == id);
    if (session.elapsedSeconds >= session.targetMinutes * 60) {
      confettiController.play();
    }
  }

  void startTimer() {
    Future.delayed(Duration(seconds: 1), () {
      updateActiveSessions();
      startTimer();
    });
  }

  void updateActiveSessions() {
    bool hasActive = false;
    Session? activeSession;

    for (var session in sessions) {
      if (session.isActive) {
        session.elapsedSeconds++;
        hasActive = true;
        activeSession = session;

        
        final totalElapsedHours = session.elapsedSeconds ~/ 3600;

        
        if (totalElapsedHours > session.coinsAwarded) {
          final newCoinsAwarded = totalElapsedHours - session.coinsAwarded;
          final coinsToAward = newCoinsAwarded; 
          final pointsToAward = newCoinsAwarded * 10; 

          addCoins(coinsToAward);
          addPoints(pointsToAward);

          session.coinsAwarded = totalElapsedHours;

          Get.snackbar(
            '🎉 Rewards Earned!',
            'You earned $coinsToAward coin${coinsToAward > 1 ? 's' : ''} and $pointsToAward points for completing ${newCoinsAwarded} hour${newCoinsAwarded > 1 ? 's' : ''}!',
            backgroundColor: Color(0xFFFFC107).withOpacity(0.9),
            colorText: Colors.black,
            duration: Duration(seconds: 2),
            snackPosition: SnackPosition.TOP,
            margin: EdgeInsets.all(16),
            borderRadius: 12,
          );
        }

        if (session.elapsedSeconds == session.targetMinutes * 60) {
          completeSession(session.id);
        }
      }
    }

    if (hasActive) {
      saveSessions();
      sessions.refresh();

      final now = DateTime.now();
      if (lastNotificationUpdate == null ||
          now.difference(lastNotificationUpdate!).inSeconds >= 5) {
        lastNotificationUpdate = now;
        if (activeSession != null) {
          updateNotification(activeSession);
        }
      }

      if (lastStatsSave == null ||
          now.difference(lastStatsSave!).inSeconds >= 30) {
        lastStatsSave = now;
        saveTodayStats();
      }
    }
  }

  static const notificationChannel =
      MethodChannel('com.example.mytrax/notification');

  Future<void> showNotification(Session session) async {
    final elapsed = session.elapsedSeconds ~/ 60;
    final target = session.targetMinutes;
    final percentage =
        (session.elapsedSeconds / (session.targetMinutes * 60) * 100)
            .toStringAsFixed(0);

    try {
      await notificationChannel.invokeMethod('showNotification', {
        'sessionId': session.id,
        'sessionName': session.name,
        'elapsed': elapsed,
        'target': target,
        'percentage': int.parse(percentage),
        'isActive': session.isActive,
      });
    } catch (e) {
      print('Error showing notification: $e');
    }
  }

  Future<void> updateNotification(Session session) async {
    final elapsed = session.elapsedSeconds ~/ 60;
    final target = session.targetMinutes;
    final percentage =
        (session.elapsedSeconds / (session.targetMinutes * 60) * 100)
            .toStringAsFixed(0);

    try {
      await notificationChannel.invokeMethod('showNotification', {
        'sessionId': session.id,
        'sessionName': session.name,
        'elapsed': elapsed,
        'target': target,
        'percentage': int.parse(percentage),
        'isActive': session.isActive,
      });
    } catch (e) {
      print('Error updating notification: $e');
    }
  }

  Future<void> cancelNotification() async {
    try {
      await notificationChannel.invokeMethod('cancelNotification');
    } catch (e) {
      print('Error canceling notification: $e');
    }
  }

  Future<void> updateWidget() async {
    try {
      final data = sessions
          .map((s) => {
                'id': s.id,
                'name': s.name,
                'color': s.color.value,
                'elapsed': s.elapsedSeconds,
                'target': s.targetMinutes * 60,
                'isActive': s.isActive,
              })
          .toList();

      await HomeWidget.saveWidgetData('sessions', jsonEncode(data));
      await HomeWidget.updateWidget(
        name: 'HomeWidgetProvider',
        androidName: 'HomeWidgetProvider',
      );
    } catch (e) {}
  }

  void addReward(String title, String emoji, int coinCost, String type,
      {int? customLimit}) {
    final reward = Reward(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      emoji: emoji,
      coinCost: coinCost,
      type: type,
      customLimit: customLimit,
      createdDate: DateTime.now(),
    );
    rewards.add(reward);
    saveRewards();
  }

  void unlockReward(String id) {
    final reward = rewards.firstWhere((r) => r.id == id);

    if (coins.value >= reward.coinCost && reward.canUnlock) {
      coins.value -= reward.coinCost;
      reward.timesUnlocked++;
      reward.unlockHistory.add(DateTime.now());
      saveCoins();
      saveRewards(); 

      confettiController.play();

      Get.snackbar(
        '🎉 Reward Unlocked!',
        '${reward.emoji} ${reward.title}',
        backgroundColor: Color(0xFF4CAF50).withOpacity(0.9),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  void deleteReward(String id) {
    rewards.removeWhere((r) => r.id == id);
    saveRewards();
  }

  String formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m ${secs}s';
    }
  }

  String formatTimeLeft(int elapsed, int target) {
    final left = target - elapsed;
    if (left <= 0) return 'Complete!';

    final hours = left ~/ 3600;
    final minutes = (left % 3600) ~/ 60;

    if (hours > 0) {
      return '$hours hr ${minutes} min';
    } else {
      return '$minutes min';
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    if (hour < 21) return 'Good Evening';
    return 'Good Night';
  }

  IconData getTimeSlotIcon() {
    switch (currentTimeSlot.value) {
      case 'morning':
        return Icons.wb_sunny;
      case 'afternoon':
        return Icons.wb_sunny_outlined;
      case 'evening':
        return Icons.wb_twilight;
      case 'night':
        return Icons.nights_stay;
      default:
        return Icons.access_time;
    }
  }
}
