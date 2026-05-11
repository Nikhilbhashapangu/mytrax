class Reward {
  String id;
  String title;
  String emoji;
  int coinCost;
  String type; 
  int? customLimit;
  int timesUnlocked;
  DateTime createdDate;
  List<DateTime> unlockHistory; 

  Reward({
    required this.id,
    required this.title,
    required this.emoji,
    required this.coinCost,
    required this.type,
    this.customLimit,
    this.timesUnlocked = 0,
    required this.createdDate,
    this.unlockHistory = const [], 
  });

  bool get canUnlock {
    if (type == 'once') return timesUnlocked == 0;
    if (type == 'recurring') return true;
    if (type == 'custom' && customLimit != null) {
      return timesUnlocked < customLimit!;
    }
    return false;
  }

  
  int get remainingUnlocks {
    if (type == 'custom' && customLimit != null) {
      return customLimit! - timesUnlocked;
    }
    return 0;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'emoji': emoji,
        'coinCost': coinCost,
        'type': type,
        'customLimit': customLimit,
        'timesUnlocked': timesUnlocked,
        'createdDate': createdDate.toIso8601String(),
        'unlockHistory':
            unlockHistory.map((d) => d.toIso8601String()).toList(), 
      };

  factory Reward.fromJson(Map<String, dynamic> json) => Reward(
        id: json['id'],
        title: json['title'],
        emoji: json['emoji'],
        coinCost: json['coinCost'],
        type: json['type'],
        customLimit: json['customLimit'],
        timesUnlocked: json['timesUnlocked'] ?? 0,
        createdDate: DateTime.parse(json['createdDate']),
        unlockHistory: (json['unlockHistory'] as List<dynamic>?) 
                ?.map((d) => DateTime.parse(d as String))
                .toList() ??
            [],
      );
}
