



import 'package:confetti/confetti.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mytrax/controllers/session_controller.dart';
import 'package:mytrax/main.dart';
import 'package:mytrax/unlock_button.dart';
import 'dart:math' as math;

class StatsScreen extends StatefulWidget {
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<SessionController>();
  DateTime selectedDate = DateTime.now();
  bool showingOverall = false;
  late AnimationController _animController;
  final ScrollController _dateScrollController = ScrollController();
  String selectedTimeRange = '7d'; 

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _dateScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: Obx(
                  () => controller.stats.isEmpty
                      ? _buildEmptyState()
                      : showingOverall
                          ? _buildOverallStats()
                          : _buildDayStats(),
                ),
              ),
              _buildBottomDateBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.bar_chart_rounded,
              size: 80,
              color: Color(0xFF6C63FF).withOpacity(0.5),
            ),
          ),
          SizedBox(height: 32),
          Text(
            'No Statistics Yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Start tracking sessions\nto see your progress',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.white38,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Statistics',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: Colors.white,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                showingOverall = !showingOverall;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: showingOverall
                    ? LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                      )
                    : null,
                color: showingOverall ? null : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: showingOverall
                      ? Color(0xFF6C63FF).withOpacity(0.5)
                      : Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    showingOverall ? Icons.pie_chart : Icons.assessment,
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Overall',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  
  
  Widget _buildOverallStats() {
    final allStats = controller.stats;
    int totalTime = 0;
    int daysTracked = 0;
    int totalRewards = 0;

    for (var stat in allStats) {
      totalTime += stat.totalSeconds;
      daysTracked++;
    }

    for (var reward in controller.rewards) {
      totalRewards += reward.timesUnlocked;
    }

    final avgDaily = daysTracked > 0 ? totalTime ~/ daysTracked : 0;

    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          _buildOverallSummaryCards(
              totalTime, avgDaily, daysTracked, totalRewards),
          SizedBox(height: 24),

          
          _buildTimeRangeFilter(),
          SizedBox(height: 24),

          
          _buildMultiSessionLineChart(),
          SizedBox(height: 24),

          
          _buildDailyTotalChart(),
          SizedBox(height: 24),

          
          if (totalRewards > 0) ...[
            _buildRewardsAnalytics(),
            SizedBox(height: 24),
          ],

          
          _buildSessionInsights(),
          SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildTimeRangeFilter() {
    return Container(
      padding: EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Color(0xFF1E2746),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          _buildTimeRangeButton('7d', 'Last 7 Days'),
          SizedBox(width: 6),
          _buildTimeRangeButton('30d', 'Last 30 Days'),
          SizedBox(width: 6),
          _buildTimeRangeButton('all', 'All Time'),
        ],
      ),
    );
  }

  Widget _buildTimeRangeButton(String value, String label) {
    final isSelected = selectedTimeRange == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTimeRange = value),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white54,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredStats() {
    final now = DateTime.now();
    int daysToShow;

    switch (selectedTimeRange) {
      case '7d':
        daysToShow = 7;
        break;
      case '30d':
        daysToShow = 30;
        break;
      case 'all':
        daysToShow = controller.stats.length;
        break;
      default:
        daysToShow = 7;
    }

    return controller.stats.take(daysToShow).toList().reversed.map((stat) {
      return {
        'date': DateTime.parse(stat.date),
        'stat': stat,
      };
    }).toList();
  }

  Widget _buildMultiSessionLineChart() {
    final filteredData = _getFilteredStats();
    if (filteredData.isEmpty) return SizedBox.shrink();

    
    final sessions = controller.sessions.where((s) {
      return filteredData.any((data) {
        final stat = data['stat'];
        return stat.sessionSeconds.containsKey(s.id) &&
            stat.sessionSeconds[s.id]! > 0;
      });
    }).toList();

    if (sessions.isEmpty) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(24),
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
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, color: Color(0xFF6C63FF), size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Session Trends',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Time spent per session over time',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),
          SizedBox(height: 24),

          
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: sessions.map((session) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: session.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    session.name,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          SizedBox(height: 20),

          
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1800, 
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.white.withOpacity(0.05),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) {
                        final hours = (value / 3600).floor();
                        final mins = ((value % 3600) / 60).floor();
                        if (hours > 0) {
                          return Text(
                            '${hours}h',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 10,
                            ),
                          );
                        } else if (mins > 0) {
                          return Text(
                            '${mins}m',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 10,
                            ),
                          );
                        }
                        return SizedBox();
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= filteredData.length) {
                          return SizedBox.shrink();
                        }
                        final date =
                            filteredData[value.toInt()]['date'] as DateTime;
                        return Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            DateFormat('MMM d').format(date),
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 9,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: sessions.map((session) {
                  return LineChartBarData(
                    spots: filteredData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      final stat = data['stat'];
                      final seconds = stat.sessionSeconds[session.id] ?? 0;
                      return FlSpot(index.toDouble(), seconds.toDouble());
                    }).toList(),
                    isCurved: true,
                    color: session.color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: session.color,
                          strokeWidth: 2,
                          strokeColor: Color(0xFF1E2746),
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: session.color.withOpacity(0.1),
                    ),
                  );
                }).toList(),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final session = sessions[touchedSpots.indexOf(spot)];
                        return LineTooltipItem(
                          '${session.name}\n${controller.formatTime(spot.y.toInt())}',
                          TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTotalChart() {
    final filteredData = _getFilteredStats();
    if (filteredData.isEmpty) return SizedBox.shrink();

    final maxTime = filteredData
        .map((d) => d['stat'].totalSeconds)
        .reduce((a, b) => a > b ? a : b);

    
    final displayMaxTime =
        maxTime > 0 ? maxTime : 3600; 

    return Container(
      padding: EdgeInsets.all(24),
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
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart, color: Color(0xFFFFC107), size: 20),
              SizedBox(width: 8),
              Text(
                'Daily Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Total time tracked each day',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),
          SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: displayMaxTime.toDouble() * 1.2,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        controller.formatTime(rod.toY.toInt()),
                        TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= filteredData.length) {
                          return SizedBox.shrink();
                        }
                        final date =
                            filteredData[value.toInt()]['date'] as DateTime;
                        return Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            DateFormat('MMM d').format(date),
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 9,
                            ),
                          ),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (displayMaxTime / 5).toDouble(),
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.white.withOpacity(0.05),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(
                  filteredData.length,
                  (index) => BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY:
                            filteredData[index]['stat'].totalSeconds.toDouble(),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                        ),
                        width: 16,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsAnalytics() {
    final filteredData = _getFilteredStats();

    
    final rewardsByDate = <String, int>{};

    for (var reward in controller.rewards) {
      for (var unlockDate in reward.unlockHistory) {
        final dateStr = DateFormat('yyyy-MM-dd').format(unlockDate);
        rewardsByDate[dateStr] = (rewardsByDate[dateStr] ?? 0) + 1;
      }
    }

    if (rewardsByDate.isEmpty) return SizedBox.shrink();

    final maxRewards = rewardsByDate.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: EdgeInsets.all(24),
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
          color: Color(0xFFFFC107).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events, color: Color(0xFFFFC107), size: 20),
              SizedBox(width: 8),
              Text(
                'Rewards Timeline',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Rewards unlocked over time',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),
          SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxRewards + 1).toDouble(),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final count = rod.toY.toInt();
                      return BarTooltipItem(
                        '$count reward${count == 1 ? '' : 's'}',
                        TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= filteredData.length) {
                          return SizedBox.shrink();
                        }
                        final date =
                            filteredData[value.toInt()]['date'] as DateTime;
                        return Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            DateFormat('MMM d').format(date),
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 9,
                            ),
                          ),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.white.withOpacity(0.05),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(
                  filteredData.length,
                  (index) {
                    final date = filteredData[index]['date'] as DateTime;
                    final dateStr = DateFormat('yyyy-MM-dd').format(date);
                    final count = rewardsByDate[dateStr] ?? 0;

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          color: Color(0xFFFFC107),
                          width: 12,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionInsights() {
    final filteredData = _getFilteredStats();
    if (filteredData.isEmpty) return SizedBox.shrink();

    
    final sessionTotals = <String, int>{};
    for (var data in filteredData) {
      final stat = data['stat'];
      stat.sessionSeconds.forEach((sessionId, seconds) {
        sessionTotals[sessionId] =
            ((sessionTotals[sessionId] ?? 0) + seconds).toInt();
      });
    }

    
    final sortedSessions = sessionTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topSessions = sortedSessions.take(3).toList();

    return Container(
      padding: EdgeInsets.all(24),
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
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Color(0xFF4ECDC4), size: 20),
              SizedBox(width: 8),
              Text(
                'Top Sessions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Most tracked in selected period',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),
          SizedBox(height: 20),
          ...topSessions.asMap().entries.map((entry) {
            final index = entry.key;
            final sessionId = entry.value.key;
            final totalSeconds = entry.value.value;
            final session = controller.sessions.firstWhereOrNull(
              (s) => s.id == sessionId,
            );

            if (session == null) return SizedBox.shrink();

            final medals = ['🥇', '🥈', '🥉'];

            return Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Text(
                    medals[index],
                    style: TextStyle(fontSize: 28),
                  ),
                  SizedBox(width: 16),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: session.color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: session.color.withOpacity(0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      session.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    controller.formatTime(totalSeconds),
                    style: TextStyle(
                      color: session.color,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildOverallSummaryCards(
      int totalTime, int avgDaily, int daysTracked, int totalRewards) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Total Time',
                value: controller.formatTime(totalTime),
                icon: Icons.timer_outlined,
                color: Color(0xFF6C63FF),
                gradient: [Color(0xFF6C63FF), Color(0xFF5B54E8)],
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                label: 'Daily Avg',
                value: controller.formatTime(avgDaily),
                icon: Icons.trending_up_rounded,
                color: Color(0xFFFFC107),
                gradient: [Color(0xFFFFC107), Color(0xFFFFB300)],
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Days Tracked',
                value: daysTracked.toString(),
                icon: Icons.calendar_today_rounded,
                color: Color(0xFF4ECDC4),
                gradient: [Color(0xFF4ECDC4), Color(0xFF3EBDB3)],
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                label: 'Total Rewards',
                value: totalRewards.toString(),
                icon: Icons.emoji_events,
                color: Color(0xFF4CAF50),
                gradient: [Color(0xFF4CAF50), Color(0xFF45A049)],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required List<Color> gradient,
  }) {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E2746),
            Color(0xFF1a2139),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  
  
  
  Widget _buildDayStats() {
    final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
    final dayStat = controller.stats.firstWhereOrNull((s) => s.date == dateStr);

    final rewardsUnlockedToday = controller.rewards.where((reward) {
      return reward.unlockHistory.any((unlockDate) {
        final unlockDateStr = DateFormat('yyyy-MM-dd').format(unlockDate);
        return unlockDateStr == dateStr;
      });
    }).toList();

    if (dayStat == null && rewardsUnlockedToday.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 64,
              color: Colors.white38,
            ),
            SizedBox(height: 16),
            Text(
              'No data for this day',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 8),
            Text(
              DateFormat('MMMM d, yyyy').format(selectedDate),
              style: TextStyle(
                fontSize: 14,
                color: Colors.white38,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          if (dayStat != null) ...[
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E2746), Color(0xFF1a2139)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timer, color: Color(0xFF6C63FF), size: 32),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Time',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            controller.formatTime(dayStat.totalSeconds),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Sessions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16),
                  ...dayStat.sessionSeconds.entries.map((entry) {
                    final session = controller.sessions
                        .firstWhereOrNull((s) => s.id == entry.key);
                    if (session == null) return SizedBox.shrink();

                    
                    final percentage = dayStat.totalSeconds > 0
                        ? (entry.value / dayStat.totalSeconds * 100)
                            .toStringAsFixed(0)
                        : '0';

                    return Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: session.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    session.name,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                controller.formatTime(entry.value),
                                style: TextStyle(
                                  color: session.color,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: dayStat.totalSeconds > 0
                                  ? (entry.value / dayStat.totalSeconds)
                                      .clamp(0.0, 1.0)
                                  : 0.0,
                              minHeight: 8,
                              backgroundColor: Colors.white.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation(session.color),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '$percentage% of total',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ],

          
          if (rewardsUnlockedToday.isNotEmpty) ...[
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1E2746),
                    Color(0xFF1a2139),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Color(0xFFFFC107).withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFFFC107).withOpacity(0.2),
                    blurRadius: 15,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFC107), Color(0xFFFFB300)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.celebration,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Rewards Unlocked',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  ...rewardsUnlockedToday.map((reward) {
                    final unlocksToday =
                        reward.unlockHistory.where((unlockDate) {
                      final unlockDateStr =
                          DateFormat('yyyy-MM-dd').format(unlockDate);
                      return unlockDateStr == dateStr;
                    }).toList();

                    return Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Color(0xFF4CAF50).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Color(0xFF4CAF50).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                reward.emoji,
                                style: TextStyle(fontSize: 28),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reward.title,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    unlocksToday.length > 1
                                        ? 'Unlocked ${unlocksToday.length} times'
                                        : 'Unlocked at ${DateFormat('h:mm a').format(unlocksToday.first)}',
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFFFFC107).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('🪙', style: TextStyle(fontSize: 14)),
                                  SizedBox(width: 4),
                                  Text(
                                    '${reward.coinCost * unlocksToday.length}',
                                    style: TextStyle(
                                      color: Color(0xFFFFC107),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
          SizedBox(height: 100),
        ],
      ),
    );
  }

  
  
  
  Widget _buildBottomDateBar() {
    if (showingOverall) return SizedBox.shrink();

    return Container(
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color(0xFF0A0E27).withOpacity(0.95),
            Color(0xFF0A0E27),
          ],
        ),
      ),
      child: ListView.builder(
        controller: _dateScrollController,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        itemCount: 365,
        itemBuilder: (context, index) {
          final date = DateTime.now().subtract(Duration(days: index));
          final isSelected = DateFormat('yyyy-MM-dd').format(date) ==
              DateFormat('yyyy-MM-dd').format(selectedDate);
          final dateStr = DateFormat('yyyy-MM-dd').format(date);
          final hasStat = controller.stats.any((s) => s.date == dateStr);
          final isToday = index == 0;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedDate = date;
                showingOverall = false;
              });
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              margin: EdgeInsets.symmetric(horizontal: 4),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                      )
                    : null,
                color: isSelected
                    ? null
                    : hasStat
                        ? Colors.white.withOpacity(0.05)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? Color(0xFF6C63FF).withOpacity(0.5)
                      : hasStat
                          ? Colors.white.withOpacity(0.1)
                          : Colors.transparent,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isToday ? 'Today' : DateFormat('MMM').format(date),
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : hasStat
                              ? Colors.white60
                              : Colors.white38,
                      fontSize: 9,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  Text(
                    DateFormat('d').format(date),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!isToday)
                    Text(
                      DateFormat('EEE').format(date).substring(0, 1),
                      style: TextStyle(
                        color: isSelected ? Colors.white70 : Colors.white38,
                        fontSize: 8,
                      ),
                    ),
                  if (hasStat && !isSelected) ...[
                    SizedBox(height: 2),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                        color: Color(0xFF4ECDC4),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
