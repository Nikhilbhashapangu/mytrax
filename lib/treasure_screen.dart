import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mytrax/controllers/session_controller.dart';
import 'package:mytrax/main.dart';
import 'package:mytrax/models/reward_model.dart';
import 'package:mytrax/unlock_button.dart';
import 'dart:math' as math;

class TreasureScreen extends StatelessWidget {
  final controller = Get.find<SessionController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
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
              child: CustomScrollView(
                physics: BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: SizedBox(height: 40)),
                  _buildCoinsHeader(),
                  SliverToBoxAdapter(child: SizedBox(height: 18)),
                  _buildRewardsTimeline(),
                  SliverToBoxAdapter(child: SizedBox(height: 24)),
                  _buildRewardsHeader(),
                  _buildRewardsList(),
                  SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ),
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

  Widget _buildCoinsHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15),
        child: Obx(() => Column(
              children: [
                
                Container(
                  padding: EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFB300),
                        Color(0xFFFFC107),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFFC107).withOpacity(0.5),
                        blurRadius: 30,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '🪙',
                          style: TextStyle(fontSize: 48),
                        ),
                      ),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Coins',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '${controller.coins.value}',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Earn 1 coin per hour tracked',
                              style: TextStyle(
                                color: Colors.black45,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF6C63FF),
                        Color(0xFF4ECDC4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF6C63FF).withOpacity(0.4),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '⭐',
                          style: TextStyle(fontSize: 32),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Points',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '${controller.points.value}',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '10 pts/hr',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )),
      ),
    );
  }

  void _showRandomReward() {
    final availableRewards =
        controller.rewards.where((r) => r.canUnlock).toList();

    if (availableRewards.isEmpty) {
      Get.snackbar(
        '😔 No Rewards Available',
        'All rewards have been unlocked or you need to add more rewards',
        backgroundColor: Color(0xFFFF6B6B).withOpacity(0.9),
        colorText: Colors.white,
        duration: Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    final random = math.Random();
    final randomReward =
        availableRewards[random.nextInt(availableRewards.length)];

    
    final canAfford = controller.coins.value >= randomReward.coinCost;

    Get.dialog(
      Dialog(
        backgroundColor: Color(0xFF1E2746),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  randomReward.emoji,
                  style: TextStyle(fontSize: 64),
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Random Reward!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C63FF),
                ),
              ),
              SizedBox(height: 12),
              Text(
                randomReward.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Color(0xFFFFC107).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Color(0xFFFFC107),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🪙', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 8),
                    Text(
                      '${randomReward.coinCost} coins',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFC107),
                      ),
                    ),
                  ],
                ),
              ),
              
              if (!canAfford) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Color(0xFFFF6B6B).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Color(0xFFFF6B6B),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning_rounded,
                          color: Color(0xFFFF6B6B), size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Need ${randomReward.coinCost - controller.coins.value} more coins',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFFF6B6B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 24),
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
                        'Pass',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: canAfford
                            ? LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                              )
                            : null,
                        color: canAfford ? null : Colors.grey[800],
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: canAfford
                            ? [
                                BoxShadow(
                                  color: Color(0xFF6C63FF).withOpacity(0.4),
                                  blurRadius: 12,
                                  offset: Offset(0, 6),
                                ),
                              ]
                            : [],
                      ),
                      child: ElevatedButton(
                        
                        onPressed: canAfford
                            ? () {
                                controller.unlockReward(randomReward.id);
                                Get.back();
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          canAfford ? 'Unlock' : 'Not Enough Coins',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: canAfford ? Colors.white : Colors.white38,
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
    );
  }

  Widget _buildRewardsHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unlock Rewards',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Obx(() => Text(
                      '${controller.rewards.length} rewards',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white54,
                      ),
                    )),
              ],
            ),
            const Spacer(),
            Obx(() {
              if (controller.rewards.isEmpty) {
                return SizedBox.shrink();
              }
              return GestureDetector(
                  onTap: () => _showRandomReward(),
                  child: Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFffffff).withOpacity(0.2),
                          Color(0xFFffffff).withOpacity(0.3)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(Icons.casino, color: Colors.white, size: 24),
                  ));
            }),
            const SizedBox(width: 15),
            GestureDetector(
              onTap: () => _showAddRewardDialog(),
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                  ),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(Icons.add, color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardsList() {
    return Obx(() {
      if (controller.rewards.isEmpty) {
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
                  child: Text(
                    '🎁',
                    style: TextStyle(fontSize: 64),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'No rewards yet',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Add rewards to unlock with coins',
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

      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final reward = controller.rewards[index];
            return _buildRewardCard(reward, index);
          },
          childCount: controller.rewards.length,
        ),
      );
    });
  }

  Widget _buildRewardCard(Reward reward, int index) {
    return Obx(() {
      final canAfford = controller.coins.value >= reward.coinCost;
      final isUnlockable = reward.canUnlock && canAfford;

      return TweenAnimationBuilder(
        duration: Duration(milliseconds: 400 + (index * 100)),
        tween: Tween<double>(begin: 0, end: 1),
        builder: (context, double value, child) {
          return Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Opacity(
              opacity: value,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: GestureDetector(
                  onLongPress: () => _showRewardDetails(reward),
                  child: Container(
                    padding: EdgeInsets.all(20),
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
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(0xFF6C63FF).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                reward.emoji,
                                style: TextStyle(fontSize: 32),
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
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      Text(
                                        _getTypeLabel(reward),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.white60,
                                        ),
                                      ),
                                      if (reward.type == 'custom' &&
                                          reward.remainingUnlocks != 0)
                                        Text(
                                          '${reward.remainingUnlocks} left',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.white60,
                                          ),
                                        ),
                                      if (reward.timesUnlocked > 0)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.check_circle,
                                                color: Color(0xFF4CAF50),
                                                size: 12),
                                            SizedBox(width: 2),
                                            Text(
                                              '${reward.timesUnlocked}x',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF4CAF50),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Text('🪙', style: TextStyle(fontSize: 18)),
                                SizedBox(width: 6),
                                Text(
                                  '${reward.coinCost}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 18),
                        if (isUnlockable)
                          SlideToUnlockButton(
                            onUnlock: () => controller.unlockReward(reward.id),
                            text: 'Slide to unlock',
                            backgroundColor: Color(0xFFFFC107),
                            sliderColor: Colors.white,
                            textColor: Colors.black,
                            icon: Icons.lock_open,
                            enabled: true,
                          )
                        else if (!canAfford)
                          SlideToUnlockButton(
                            onUnlock: () {},
                            text:
                                'Need ${reward.coinCost - controller.coins.value} more coins',
                            backgroundColor: Colors.grey[800]!,
                            sliderColor: Colors.grey[700]!,
                            textColor: Colors.white70,
                            icon: Icons.lock_outline,
                            enabled: false,
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Color(0xFF4CAF50),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Achieved',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4CAF50),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  
  

  Widget _buildRewardsTimeline() {
    return SliverToBoxAdapter(
      child: Obx(() {
        final allUnlocks = <Map<String, dynamic>>[];

        for (var reward in controller.rewards) {
          for (var unlockDate in reward.unlockHistory) {
            allUnlocks.add({
              'reward': reward,
              'unlockDate': unlockDate,
            });
          }
        }

        if (allUnlocks.isEmpty) {
          return SizedBox.shrink();
        }

        allUnlocks.sort((a, b) => (b['unlockDate'] as DateTime)
            .compareTo(a['unlockDate'] as DateTime));

        final latestUnlock = allUnlocks.first;
        final latestReward = latestUnlock['reward'] as Reward;
        final latestDate = latestUnlock['unlockDate'] as DateTime;
        final now = DateTime.now();
        final timeSinceLastReward = now.difference(latestDate);

        return GestureDetector(
          onTap: () => _showFullAchievementHistory(allUnlocks),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 15, vertical: 16),
            padding: EdgeInsets.all(20),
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
                color: Color(0xFF6C63FF).withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: Color(0xFF6C63FF),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Last reward was',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Spacer(),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.white38,
                      size: 20,
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF6C63FF).withOpacity(0.3),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        latestReward.emoji,
                        style: TextStyle(fontSize: 32),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            _formatDetailedTimeAgo(timeSinceLastReward),
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFFFC107),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Color(0xFF6C63FF),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: List.generate(
                                        (constraints.maxWidth / 10).floor(),
                                        (index) => Container(
                                          width: 4,
                                          height: 2,
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.white.withOpacity(0.3),
                                            borderRadius:
                                                BorderRadius.circular(1),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Color(0xFF4ECDC4),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    _buildPulsingNowIndicator(),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  latestReward.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Tap to view full achievement history',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white38,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPulsingNowIndicator() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1500),
      tween: Tween(begin: 0.6, end: 1.0),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF4ECDC4).withOpacity(0.2),
                border: Border.all(
                  color: Color(0xFF4ECDC4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF4ECDC4).withOpacity(value * 0.6),
                    blurRadius: 16 * value,
                    spreadRadius: 4 * value,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Color(0xFF4ECDC4),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Now',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4ECDC4),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showFullAchievementHistory(List<Map<String, dynamic>> allUnlocks) {
    Get.dialog(Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 10),
      backgroundColor: Color(0xFF1E2746),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            
            Padding(
              padding: EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Achievement History',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${allUnlocks.length} total unlocks',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(Icons.close, color: Colors.white54),
                  ),
                ],
              ),
            ),

            
            Container(
              height: 1,
              color: Colors.white.withOpacity(0.1),
            ),

            
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(20),
                itemCount: allUnlocks.length,
                itemBuilder: (context, index) {
                  final unlock = allUnlocks[index];
                  final reward = unlock['reward'] as Reward;
                  final unlockDate = unlock['unlockDate'] as DateTime;
                  final now = DateTime.now();
                  final timeAgo = now.difference(unlockDate);
                  final isToday = DateFormat('yyyy-MM-dd').format(unlockDate) ==
                      DateFormat('yyyy-MM-dd').format(now);
                  final isYesterday =
                      DateFormat('yyyy-MM-dd').format(unlockDate) ==
                          DateFormat('yyyy-MM-dd')
                              .format(now.subtract(Duration(days: 1)));

                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: index == 0
                          ? Color(0xFF6C63FF).withOpacity(0.1)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: index == 0
                            ? Color(0xFF6C63FF).withOpacity(0.5)
                            : Colors.white.withOpacity(0.1),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(0xFF6C63FF).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14),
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
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (index == 0)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF6C63FF),
                                        Color(0xFF4ECDC4)
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Latest',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 12,
                                    color: Color(0xFFFFC107),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    isToday
                                        ? 'Today at ${DateFormat('h:mm a').format(unlockDate)}'
                                        : isYesterday
                                            ? 'Yesterday at ${DateFormat('h:mm a').format(unlockDate)}'
                                            : DateFormat('MMM d, yyyy • h:mm a')
                                                .format(unlockDate),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '(${_formatDetailedTimeAgo(timeAgo)})',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white38,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 12),

                        
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFFFFC107).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🪙', style: TextStyle(fontSize: 14)),
                              SizedBox(width: 4),
                              Text(
                                '${reward.coinCost}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFFC107),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ));
  }

  String _formatDetailedTimeAgo(Duration duration) {
    if (duration.inMinutes < 1) {
      return 'Just now';
    } else if (duration.inMinutes < 60) {
      final mins = duration.inMinutes;
      return '$mins minute${mins == 1 ? '' : 's'} ago';
    } else if (duration.inHours < 24) {
      final hours = duration.inHours;
      return '$hours hour${hours == 1 ? '' : 's'} ago';
    } else if (duration.inDays < 7) {
      final days = duration.inDays;
      return '$days day${days == 1 ? '' : 's'} ago';
    } else if (duration.inDays < 30) {
      final weeks = (duration.inDays / 7).floor();
      return '$weeks week${weeks == 1 ? '' : 's'} ago';
    } else if (duration.inDays < 365) {
      final months = (duration.inDays / 30).floor();
      return '$months month${months == 1 ? '' : 's'} ago';
    } else {
      final years = (duration.inDays / 365).floor();
      return '$years year${years == 1 ? '' : 's'} ago';
    }
  }

  void _showRewardDetails(Reward reward) {
    Get.dialog(
      Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: Color(0xFF1E2746),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.8),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFF6C63FF).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(reward.emoji, style: TextStyle(fontSize: 48)),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reward.title,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            _getTypeLabel(reward),
                            style: TextStyle(
                              fontSize: 13,
                              color: _getTypeColor(reward.type),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                
                _buildDetailRow(
                    'Cost', '${reward.coinCost} coins', Icons.monetization_on),
                SizedBox(height: 12),
                _buildDetailRow(
                  'Unlocks',
                  '${reward.timesUnlocked}',
                  Icons.check_circle,
                ),
                if (reward.type == 'custom') ...[
                  SizedBox(height: 12),
                  _buildDetailRow(
                    'Remaining',
                    '${reward.remainingUnlocks} more unlocks',
                    Icons.hourglass_bottom,
                  ),
                ],
                SizedBox(height: 12),
                _buildDetailRow(
                  'Created',
                  DateFormat('MMM d, yyyy').format(reward.createdDate),
                  Icons.calendar_today,
                ),

                
                if (reward.unlockHistory.isNotEmpty) ...[
                  SizedBox(height: 24),
                  Text(
                    'Unlock History',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12),
                  Container(
                    constraints: BoxConstraints(maxHeight: 250),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: reward.unlockHistory.length,
                      itemBuilder: (context, index) {
                        final unlockDate = reward.unlockHistory[
                            reward.unlockHistory.length -
                                1 -
                                index]; 
                        return Container(
                          margin: EdgeInsets.only(bottom: 8),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color(0xFF4CAF50).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Color(0xFF4CAF50).withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.celebration,
                                  color: Color(0xFF4CAF50),
                                  size: 16,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateFormat('MMMM d, yyyy')
                                          .format(unlockDate),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      DateFormat('h:mm a').format(unlockDate),
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '#${reward.unlockHistory.length - index}',
                                style: TextStyle(
                                  color: Color(0xFF4CAF50),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],

                SizedBox(height: 24),

                
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Get.back();
                          _showDeleteRewardDialog(reward);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Color(0xFFFF6B6B),
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          side:
                              BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.delete, size: 18),
                            SizedBox(width: 6),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF6C63FF),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text('Close'),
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

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Color(0xFF6C63FF), size: 20),
        SizedBox(width: 12),
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          ':   $value',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _getTypeLabel(Reward reward) {
    if (reward.type == 'once') return 'ONCE';
    if (reward.type == 'recurring') return 'RECURRING';
    if (reward.type == 'custom') return '${reward.customLimit}x';
    return '';
  }

  Color _getTypeColor(String type) {
    if (type == 'once') return Color(0xFF6C63FF);
    if (type == 'recurring') return Color(0xFF4ECDC4);
    if (type == 'custom') return Color(0xFFFF9800);
    return Colors.grey;
  }

  void _showDeleteRewardDialog(Reward reward) {
    Get.dialog(
      Dialog(
        backgroundColor: Color(0xFF1E2746),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_rounded,
                color: Color(0xFFFF6B6B),
                size: 48,
              ),
              SizedBox(height: 16),
              Text(
                'Delete Reward?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Are you sure you want to delete "${reward.title}"?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: BorderSide(color: Colors.white24, width: 1.5),
                      ),
                      child: Text('Cancel'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.deleteReward(reward.id);
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFF6B6B),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddRewardDialog() {
    final titleController = TextEditingController();
    final coinController = TextEditingController(text: '5');
    final customLimitController = TextEditingController(text: '3');
    String selectedEmoji = '🎁';
    String selectedType = 'once';

    final emojis = [
      '🎁',
      '🏆',
      '⭐',
      '💎',
      '🎯',
      '🏅',
      '👑',
      '🎉',
      '🍕',
      '🍦',
      '🎮',
      '📱',
      '💪',
      '🎬',
      '📚',
      '☕',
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
                  'Add New Reward',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 24),
                TextField(
                  controller: titleController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Reward Title',
                    labelStyle: TextStyle(color: Colors.white54),
                    hintText: 'e.g., Watch a movie',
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
                  controller: coinController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Coin Cost',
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
                  'Reward Type',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                StatefulBuilder(
                  builder: (context, setState) => Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTypeButton(
                              'Once',
                              'once',
                              selectedType,
                              (type) => setState(() => selectedType = type),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: _buildTypeButton(
                              'Recurring',
                              'recurring',
                              selectedType,
                              (type) => setState(() => selectedType = type),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: _buildTypeButton(
                              'Custom',
                              'custom',
                              selectedType,
                              (type) => setState(() => selectedType = type),
                            ),
                          ),
                        ],
                      ),
                      if (selectedType == 'custom') ...[
                        SizedBox(height: 16),
                        TextField(
                          controller: customLimitController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Number of Times',
                            labelStyle: TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.05),
                            enabledBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.white24, width: 1.5),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: Color(0xFF6C63FF), width: 2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Choose Icon',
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
                    children: emojis.map((emoji) {
                      final isSelected = selectedEmoji == emoji;
                      return GestureDetector(
                        onTap: () => setState(() => selectedEmoji = emoji),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(0xFF6C63FF).withOpacity(0.3)
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? Color(0xFF6C63FF)
                                  : Colors.white24,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              emoji,
                              style: TextStyle(fontSize: 28),
                            ),
                          ),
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
                            if (titleController.text.isNotEmpty) {
                              controller.addReward(
                                titleController.text,
                                selectedEmoji,
                                int.tryParse(coinController.text) ?? 5,
                                selectedType,
                                customLimit: selectedType == 'custom'
                                    ? int.tryParse(customLimitController.text)
                                    : null,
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
                            'Add Reward',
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

  Widget _buildTypeButton(
      String label, String value, String selectedType, Function(String) onTap) {
    final isSelected = selectedType == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color:
              isSelected ? Color(0xFF6C63FF) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Color(0xFF6C63FF) : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
