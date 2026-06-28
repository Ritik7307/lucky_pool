import os

lib_dir = r"c:\Users\Ritik prajapati\Desktop\project\investor\lucky_pool\lib"

files = {
    "providers/pool_provider.dart": """
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/pool_model.dart';
import '../models/member_model.dart';
import '../models/payment_model.dart';
import '../models/winner_history_model.dart';
import 'dart:math';
import 'package:uuid/uuid.dart';

class PoolProvider with ChangeNotifier {
  Box<PoolModel>? _poolBox;
  Box<MemberModel>? _memberBox;
  Box<PaymentModel>? _paymentBox;
  Box<WinnerHistoryModel>? _winnerBox;

  String? _selectedPoolId;

  List<PoolModel> get allPools => _poolBox?.values.toList() ?? [];

  PoolModel? get currentPool {
    if (_selectedPoolId == null || _poolBox == null) return null;
    try {
      return _poolBox!.values.firstWhere((p) => p.id == _selectedPoolId);
    } catch (e) {
      return null;
    }
  }

  void selectPool(String poolId) {
    _selectedPoolId = poolId;
    notifyListeners();
  }

  List<MemberModel> get members {
    if (_selectedPoolId == null) return [];
    return _memberBox?.values.where((m) => m.poolId == _selectedPoolId).toList() ?? [];
  }

  List<PaymentModel> get payments {
    if (_selectedPoolId == null) return [];
    return _paymentBox?.values.where((p) => p.poolId == _selectedPoolId).toList() ?? [];
  }

  List<WinnerHistoryModel> get winnerHistory {
    if (_selectedPoolId == null) return [];
    return _winnerBox?.values.where((w) => w.poolId == _selectedPoolId).toList() ?? [];
  }

  Future<void> init() async {
    _poolBox = await Hive.openBox<PoolModel>('poolBox');
    _memberBox = await Hive.openBox<MemberModel>('memberBox');
    _paymentBox = await Hive.openBox<PaymentModel>('paymentBox');
    _winnerBox = await Hive.openBox<WinnerHistoryModel>('winnerBox');
    notifyListeners();
  }

  Future<void> createPool({
    required String name,
    required double contributionAmount,
    required int totalMonths,
    required int startMonth,
    required int startYear,
  }) async {
    final pool = PoolModel(
      id: const Uuid().v4(),
      name: name,
      contributionAmount: contributionAmount,
      totalMonths: totalMonths,
      startMonth: startMonth,
      startYear: startYear,
      currentMonthIndex: 0,
      isCompleted: false,
    );
    await _poolBox?.add(pool);
    notifyListeners();
  }

  Future<void> addMember(String name, String? phone) async {
    if (_selectedPoolId == null) return;
    final member = MemberModel(id: const Uuid().v4(), name: name, phoneNumber: phone, poolId: _selectedPoolId!);
    await _memberBox?.add(member);
    notifyListeners();
  }
  
  Future<void> deleteMember(String memberId) async {
    final key = _memberBox?.keys.firstWhere((k) => _memberBox?.get(k)?.id == memberId, orElse: () => null);
    if (key != null) {
      await _memberBox?.delete(key);
      notifyListeners();
    }
  }

  bool isPaymentCompleteForMonth(int monthIndex) {
    if (members.isEmpty) return false;
    final paidCount = payments.where((p) => p.monthIndex == monthIndex && p.isPaid).length;
    return paidCount == members.length;
  }

  Future<void> togglePayment(String memberId, int monthIndex, bool isPaid, DateTime? date) async {
    if (_selectedPoolId == null) return;
    final existing = _paymentBox?.values.firstWhere(
      (p) => p.memberId == memberId && p.monthIndex == monthIndex && p.poolId == _selectedPoolId,
      orElse: () => PaymentModel(memberId: memberId, monthIndex: monthIndex, poolId: _selectedPoolId!),
    );
    
    if (existing != null && existing.isInBox) {
      existing.isPaid = isPaid;
      existing.paymentDate = date;
      await existing.save();
    } else {
      existing?.isPaid = isPaid;
      existing?.paymentDate = date;
      await _paymentBox?.add(existing!);
    }
    notifyListeners();
  }
  
  PaymentModel? getMemberPayment(String memberId, int monthIndex) {
    if (_selectedPoolId == null) return null;
    try {
      return _paymentBox?.values.firstWhere(
        (p) => p.memberId == memberId && p.monthIndex == monthIndex && p.poolId == _selectedPoolId
      );
    } catch (e) {
      return null;
    }
  }

  Future<MemberModel?> conductLuckyDraw() async {
    final pool = currentPool;
    if (pool == null) return null;

    final eligibleMembers = members.where((m) => !m.hasWon).toList();
    if (eligibleMembers.isEmpty) return null;

    final random = Random();
    final winnerIndex = random.nextInt(eligibleMembers.length);
    final winner = eligibleMembers[winnerIndex];

    winner.hasWon = true;
    await winner.save();

    final history = WinnerHistoryModel(
      monthIndex: pool.currentMonthIndex,
      memberId: winner.id,
      dateWon: DateTime.now(),
      amountWon: pool.contributionAmount * members.length,
      poolId: pool.id,
    );
    await _winnerBox?.add(history);

    pool.currentMonthIndex++;
    if (pool.currentMonthIndex >= pool.totalMonths) {
      pool.isCompleted = true;
    }
    await pool.save();

    notifyListeners();
    return winner;
  }

  Future<void> deletePool(String poolId) async {
    // Delete the pool itself
    final poolKey = _poolBox?.keys.firstWhere((k) => _poolBox?.get(k)?.id == poolId, orElse: () => null);
    if (poolKey != null) await _poolBox?.delete(poolKey);
    
    // Delete associated members
    final memberKeys = _memberBox?.keys.where((k) => _memberBox?.get(k)?.poolId == poolId).toList() ?? [];
    for (var k in memberKeys) await _memberBox?.delete(k);

    // Delete associated payments
    final paymentKeys = _paymentBox?.keys.where((k) => _paymentBox?.get(k)?.poolId == poolId).toList() ?? [];
    for (var k in paymentKeys) await _paymentBox?.delete(k);

    // Delete winner history
    final winnerKeys = _winnerBox?.keys.where((k) => _winnerBox?.get(k)?.poolId == poolId).toList() ?? [];
    for (var k in winnerKeys) await _winnerBox?.delete(k);

    if (_selectedPoolId == poolId) _selectedPoolId = null;
    notifyListeners();
  }
}
""",
    "screens/splash_screen.dart": """
import 'package:flutter/material.dart';
import 'pools_list_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  void _route() async {
    await Future.delayed(const Duration(seconds: 1)); // Small delay for splash effect
    if (!mounted) return;
    
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const PoolsListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
""",
    "screens/pools_list_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';
import 'create_pool_screen.dart';
import 'dashboard_screen.dart';

class PoolsListScreen extends StatelessWidget {
  const PoolsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Lucky Pools'),
      ),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pools = provider.allPools;
          if (pools.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No pools created yet.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePoolScreen())),
                    child: const Text('Create Pool'),
                  )
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: pools.length,
            itemBuilder: (context, index) {
              final pool = pools[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(pool.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Status: ${pool.isCompleted ? "Completed" : "Active (Month ${pool.currentMonthIndex + 1}/${pool.totalMonths})"}'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    provider.selectPool(pool.id);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePoolScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
""",
    "screens/create_pool_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';

class CreatePoolScreen extends StatefulWidget {
  const CreatePoolScreen({super.key});

  @override
  State<CreatePoolScreen> createState() => _CreatePoolScreenState();
}

class _CreatePoolScreenState extends State<CreatePoolScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _contribCtrl = TextEditingController();
  final _monthsCtrl = TextEditingController();

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      await context.read<PoolProvider>().createPool(
        name: _nameCtrl.text,
        contributionAmount: double.parse(_contribCtrl.text),
        totalMonths: int.parse(_monthsCtrl.text),
        startMonth: DateTime.now().month,
        startYear: DateTime.now().year,
      );
      if (mounted) {
        Navigator.pop(context); // Go back to pool list
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Pool')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Pool Name'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contribCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Contribution per Member'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _monthsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Number of Months'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Create Pool'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
""",
    "screens/dashboard_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';
import 'members_screen.dart';
import 'monthly_payment_screen.dart';
import 'lucky_draw_screen.dart';
import 'pools_list_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lucky Pool Dashboard'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'history') {
                // TODO: Navigate to history
              } else if (value == 'stats') {
                // TODO: Navigate to stats
              } else if (value == 'reset') {
                _confirmDeletePool(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'history',
                child: Row(children: [Icon(Icons.history), SizedBox(width: 8), Text('Winner History')]),
              ),
              const PopupMenuItem(
                value: 'stats',
                child: Row(children: [Icon(Icons.bar_chart), SizedBox(width: 8), Text('Statistics')]),
              ),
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
          final isReadyForDraw = totalMembers > 0;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(pool.name, style: Theme.of(context).textTheme.headlineSmall),
                        Text('Month $currentMonth / ${pool.totalMonths}'),
                        Text('Total Members: $totalMembers'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembersScreen())),
                      child: const Text('Manage Members'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MonthlyPaymentScreen())),
                      child: const Text('Monthly Payments'),
                    ),
                  ],
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: isReadyForDraw
                      ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LuckyDrawScreen()))
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(20),
                  ),
                  child: const Text('Start Lucky Draw', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          );
        },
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
""",
    "screens/members_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Members'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddMemberDialog(context),
          ),
        ],
      ),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final members = provider.members;
          if (members.isEmpty) return const Center(child: Text('No members added yet.'));
          
          return ListView.builder(
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              return ListTile(
                leading: CircleAvatar(child: Text(member.name[0])),
                title: Text(member.name),
                subtitle: Text(member.hasWon ? 'Winner 🏆' : 'Waiting for draw'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (member.hasWon) const Icon(Icons.check_circle, color: Colors.green),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(context, member.id, member.name),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Member'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                context.read<PoolProvider>().addMember(nameCtrl.text, null);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String memberId, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Member?'),
        content: Text('Are you sure you want to remove $name?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<PoolProvider>().deleteMember(memberId);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
""",
    "screens/monthly_payment_screen.dart": """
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
      appBar: AppBar(title: const Text('Monthly Payments')),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pool = provider.currentPool;
          final members = provider.members;
          if (pool == null || members.isEmpty) return const Center(child: Text('No members'));

          final currentMonth = pool.currentMonthIndex;
          _selectedMonthIndex ??= currentMonth;
          
          final monthIndex = _selectedMonthIndex!;
          
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: DropdownButtonFormField<int>(
                  value: monthIndex,
                  decoration: const InputDecoration(
                    labelText: 'Select Month',
                    border: OutlineInputBorder(),
                  ),
                  items: List.generate(
                    pool.totalMonths,
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text('${getMonthLabel(pool.startMonth, i)} (Month ${i + 1}) ${i == currentMonth ? "(Current)" : ""}'),
                    ),
                  ),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedMonthIndex = val);
                    }
                  },
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final payment = provider.getMemberPayment(member.id, monthIndex);
                    final isPaid = payment?.isPaid ?? false;
                    final paymentDate = payment?.paymentDate;
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(member.name[0])),
                        title: Text(member.name),
                        subtitle: Text(isPaid && paymentDate != null 
                            ? 'Paid on \${paymentDate.day}/\${paymentDate.month}/\${paymentDate.year}' 
                            : 'Pending'),
                        trailing: Checkbox(
                          value: isPaid,
                          onChanged: (val) async {
                            if (val == true) {
                              // Ask for date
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
                        ),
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
"""
}

for filename, content in files.items():
    filepath = os.path.join(lib_dir, filename.replace('/', os.sep))
    with open(filepath, "w", encoding="utf-8") as f:
        f.write(content.strip())
print("Multi-pool Refactor Complete.")
