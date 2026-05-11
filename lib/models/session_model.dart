import 'dart:ui';

class Session {
  String id;
  String name;
  Color color;
  int targetMinutes;
  int elapsedSeconds;
  bool isActive;
  DateTime lastUpdated;
  DateTime createdDate;
  String? preferredTimeSlot;
  int priority;
  List<String> tags;
  int streak;
  int coinsAwarded; 

  Session({
    required this.id,
    required this.name,
    required this.color,
    required this.targetMinutes,
    this.elapsedSeconds = 0,
    this.isActive = false,
    required this.lastUpdated,
    required this.createdDate,
    this.preferredTimeSlot,
    this.priority = 3,
    this.tags = const [],
    this.streak = 0,
    this.coinsAwarded = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color.value,
        'targetMinutes': targetMinutes,
        'elapsedSeconds': elapsedSeconds,
        'isActive': isActive,
        'lastUpdated': lastUpdated.toIso8601String(),
        'createdDate': createdDate.toIso8601String(),
        'preferredTimeSlot': preferredTimeSlot,
        'priority': priority,
        'tags': tags,
        'streak': streak,
        'coinsAwarded': coinsAwarded,
      };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: json['id'],
        name: json['name'],
        color: Color(json['color']),
        targetMinutes: json['targetMinutes'],
        elapsedSeconds: json['elapsedSeconds'] ?? 0,
        isActive: json['isActive'] ?? false,
        lastUpdated: DateTime.parse(json['lastUpdated']),
        createdDate: DateTime.parse(json['createdDate']),
        preferredTimeSlot: json['preferredTimeSlot'],
        priority: json['priority'] ?? 3,
        tags: List<String>.from(json['tags'] ?? []),
        streak: json['streak'] ?? 0,
        coinsAwarded: json['coinsAwarded'] ?? 0,
      );
}
