import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';

class WinnerHistoryScreen extends StatelessWidget {
  const WinnerHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Winner History')),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pool = provider.currentPool;
          if (pool == null) return const Center(child: Text('No pool found.'));
          
          final history = provider.winnerHistory;
          const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
          
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: pool.totalMonths,
            separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.black12),
            itemBuilder: (context, index) {
              final h = history.where((element) => element.monthIndex == index).firstOrNull;
              final year = pool.startYear + ((pool.startMonth - 1 + index) ~/ 12);
              int currentMonthNumber = (pool.startMonth - 1 + index) % 12;
              final monthLabel = 'Month ${index + 1} - ${monthNames[currentMonthNumber]} $year';
              
              if (h != null) {
                final member = provider.members.firstWhere((m) => m.id == h.memberId, orElse: () => throw Exception('Member not found'));
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(monthLabel, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.green)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.grey[200],
                                backgroundImage: const NetworkImage('https://i.pravatar.cc/100'),
                                child: const Icon(Icons.person, color: Colors.grey),
                              ),
                              const SizedBox(width: 12),
                              Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                          Row(
                            children: [
                              Text('₹${h.amountWon.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16)),
                              if (h.remark != null && h.remark!.isNotEmpty)
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: const Icon(Icons.info_outline, size: 20, color: Colors.grey),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('Remark'),
                                        content: Text(h.remark!),
                                        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
                                      )
                                    );
                                  },
                                ),
                            ],
                          ),
                        ],
                      )
                    ],
                  ),
                );
              } else {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(monthLabel, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
                      const SizedBox(height: 4),
                      const Text('Yet to be drawn', style: TextStyle(color: Colors.grey, fontSize: 14)),
                    ],
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
