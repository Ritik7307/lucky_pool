import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pool = provider.currentPool;
          if (pool == null) return const Center(child: Text('No pool selected'));

          final totalMembers = provider.members.length;
          final totalCollected = provider.payments.where((p) => p.isPaid).length * pool.contributionAmount;
          final targetAmount = totalMembers * pool.totalMonths * pool.contributionAmount;
          final paidCount = provider.payments.where((p) => p.isPaid).length;
          final pendingCount = (totalMembers * pool.totalMonths) - paidCount;
          final totalExpectedPayments = totalMembers * pool.totalMonths;
          
          final paidPercentage = totalExpectedPayments > 0 ? paidCount / totalExpectedPayments : 0.0;
          final pendingPercentage = totalExpectedPayments > 0 ? pendingCount / totalExpectedPayments : 0.0;
          
          final membersYetToWin = provider.members.where((m) => !m.hasWon).length;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                _buildStatRow('Total Money Collected', '₹${totalCollected.toStringAsFixed(0)}', true),
                const Divider(),
                _buildStatRow('Total Months Completed', '${pool.currentMonthIndex} / ${pool.totalMonths}'),
                const Divider(),
                _buildStatRow('Remaining Months', '${pool.totalMonths - pool.currentMonthIndex}'),
                const Divider(),
                _buildProgressRow('Paid Percentage', paidPercentage, Colors.green),
                const Divider(),
                _buildProgressRow('Pending Percentage', pendingPercentage, Colors.red),
                const Divider(),
                _buildStatRow('Members Yet to Win', '$membersYetToWin'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatRow(String label, String value, [bool isHighlight = false]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isHighlight ? Colors.green : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(String label, double percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 16)),
              Text('${(percentage * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}
