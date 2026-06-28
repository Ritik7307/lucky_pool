import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';
import 'members_screen.dart';
import 'monthly_payment_screen.dart';
import 'lucky_draw_screen.dart';
import 'pools_list_screen.dart';
import 'winner_history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'reset') {
                _confirmDeletePool(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'reset',
                child: Row(children: [Icon(Icons.delete_forever, color: Colors.red), SizedBox(width: 8), Text('Delete Pool', style: TextStyle(color: Colors.red))]),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pool = provider.currentPool;
          if (pool == null) return const Center(child: Text('Pool not found'));

          final totalMembers = provider.members.length;
          final currentMonth = pool.currentMonthIndex + 1;
          
          final paidCount = provider.payments.where((p) => p.isPaid && p.monthIndex == pool.currentMonthIndex).length;
          final pendingCount = totalMembers - paidCount;
          final membersYetToWin = provider.members.where((m) => !m.hasWon).length;
          
          final targetAmount = totalMembers * pool.contributionAmount;
          final collectedAmount = paidCount * pool.contributionAmount;
          
          final totalTargetAmount = totalMembers * pool.totalMonths * pool.contributionAmount;
          final totalCollectedAmount = provider.payments.where((p) => p.isPaid).length * pool.contributionAmount;

          final isReadyForDraw = totalMembers > 0;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Top Green Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.group, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            Text(
                              pool.name,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const Icon(Icons.more_vert, color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Monthly Contribution', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text('₹${pool.contributionAmount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Months', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text('${pool.totalMonths}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
                children: [
                  _buildGridItem(Icons.people_outline, Colors.grey[700]!, 'Total Members', '$totalMembers'),
                  _buildGridItem(Icons.calendar_today, Colors.green, 'Current Month', '$currentMonth / ${pool.totalMonths}'),
                  _buildGridItem(Icons.currency_rupee, Colors.green, 'Total Collection', '₹${totalCollectedAmount.toStringAsFixed(0)}'),
                  _buildGridItem(Icons.check_circle_outline, Colors.green, 'Members Paid', '$paidCount'),
                  _buildGridItem(Icons.cancel_outlined, Colors.red, 'Members Pending', '$pendingCount'),
                  _buildGridItem(Icons.emoji_events_outlined, Colors.orange, 'Yet to Win', '$membersYetToWin'),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Payment Progress', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$paidCount / $totalMembers Members Paid', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.green)),
                        Text(totalMembers > 0 ? '${((paidCount / totalMembers) * 100).toStringAsFixed(0)}%' : '0%', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: totalMembers > 0 ? paidCount / totalMembers : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Collected Amount', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                        Text('₹${collectedAmount.toStringAsFixed(0)} / ₹${targetAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Start Lucky Draw Button
              ElevatedButton(
                onPressed: isReadyForDraw
                    ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LuckyDrawScreen()))
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Start Lucky Draw', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(width: 8),
                    Icon(Icons.card_giftcard, color: Colors.white),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGridItem(IconData icon, Color iconColor, String title, String value) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 10, color: Colors.black54), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }

  void _confirmDeletePool(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Pool?'),
        content: const Text('Are you sure you want to completely delete this pool and all its data? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = context.read<PoolProvider>();
              final pool = provider.currentPool;
              if (pool != null) {
                await provider.deletePool(pool.id);
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const PoolsListScreen()),
                    (route) => false,
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}