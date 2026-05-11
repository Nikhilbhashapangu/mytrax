class DayStats {
  String date;
  Map<String, int> sessionSeconds;
  int totalSeconds;

  DayStats({
    required this.date,
    required this.sessionSeconds,
    required this.totalSeconds,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'sessionSeconds': sessionSeconds,
        'totalSeconds': totalSeconds,
      };

  factory DayStats.fromJson(Map<String, dynamic> json) => DayStats(
        date: json['date'],
        sessionSeconds: Map<String, int>.from(json['sessionSeconds']),
        totalSeconds: json['totalSeconds'],
      );
}
