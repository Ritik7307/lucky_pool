import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';

class MonthlyPaymentScreen extends StatefulWidget {
  const MonthlyPaymentScreen({super.key});

  @override
  State<MonthlyPaymentScreen> createState() => _MonthlyPaymentScreenState();
}

class _MonthlyPaymentScreenState extends State<MonthlyPaymentScreen> {
  int? _selectedMonthIndex;

  static const List<String> monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  String getMonthLabel(int startMonth, int index) {
    int currentMonthNumber = (startMonth - 1 + index) % 12;
    return monthNames[currentMonthNumber];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Payments'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
        ],
      ),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pool = provider.currentPool;
          final members = provider.members;
          if (pool == null || members.isEmpty) return const Center(child: Text('No members'));

          final currentMonth = pool.currentMonthIndex;
          _selectedMonthIndex ??= currentMonth;
          
          final monthIndex = _selectedMonthIndex!;
          final year = pool.startYear + ((pool.startMonth - 1 + monthIndex) ~/ 12);
          
          final paidCount = members.where((m) => (provider.getMemberPayment(m.id, monthIndex)?.isPaid ?? false)).length;
          final totalMembers = members.length;
          
          return Column(
            children: [
              // Month Selector Header
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.keyboard_double_arrow_left, color: Colors.white),
                      onPressed: monthIndex > 0 ? () => setState(() => _selectedMonthIndex = monthIndex - 1) : null,
                    ),
                    Text(
                      '${getMonthLabel(pool.startMonth, monthIndex)} $year',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.keyboard_double_arrow_right, color: Colors.white),
                      onPressed: monthIndex < pool.totalMonths - 1 ? () => setState(() => _selectedMonthIndex = monthIndex + 1) : null,
                    ),
                  ],
                ),
              ),
              
              // Progress Bar Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$paidCount / $totalMembers Members Paid', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.green)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: totalMembers > 0 ? paidCount / totalMembers : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Collected Amount', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black87)),
                        Text('₹${(paidCount * pool.contributionAmount).toStringAsFixed(0)} / ₹${(totalMembers * pool.contributionAmount).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Member List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: members.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.black12),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final payment = provider.getMemberPayment(member.id, monthIndex);
                    final isPaid = payment?.isPaid ?? false;
                    
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey[200],
                        backgroundImage: const NetworkImage('https://i.pravatar.cc/100'), // Placeholder for photo
                        child: const Icon(Icons.person, color: Colors.grey),
                      ),
                      title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isPaid ? 'Paid' : 'Pending',
                            style: TextStyle(color: isPaid ? Colors.green : Colors.red, fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () async {
                              if (!isPaid) {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2030),
                                );
                                if (date != null) {
                                  provider.togglePayment(member.id, monthIndex, true, date);
                                }
                              } else {
                                provider.togglePayment(member.id, monthIndex, false, null);
                              }
                            },
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: isPaid ? Colors.green : Colors.white,
                                border: Border.all(color: isPaid ? Colors.green : Colors.red, width: 2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: isPaid ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}