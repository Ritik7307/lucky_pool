import os

screens_dir = r"c:\Users\Ritik prajapati\Desktop\project\investor\lucky_pool\lib\screens"
os.makedirs(screens_dir, exist_ok=True)

files = {
    "create_pool_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';
import 'dashboard_screen.dart';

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
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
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
    "dashboard_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';
import 'members_screen.dart';
import 'monthly_payment_screen.dart';
import 'lucky_draw_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lucky Pool Dashboard'),
      ),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pool = provider.currentPool;
          if (pool == null) return const Center(child: Text('No active pool'));

          final totalMembers = provider.members.length;
          final currentMonth = pool.currentMonthIndex + 1;
          final isReadyForDraw = totalMembers > 0 && provider.isPaymentCompleteForMonth(pool.currentMonthIndex);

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
}
""",
    "members_screen.dart": """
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
                trailing: member.hasWon ? const Icon(Icons.check_circle, color: Colors.green) : null,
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
}
""",
    "monthly_payment_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';

class MonthlyPaymentScreen extends StatelessWidget {
  const MonthlyPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Payments')),
      body: Consumer<PoolProvider>(
        builder: (context, provider, _) {
          final pool = provider.currentPool;
          final members = provider.members;
          if (pool == null || members.isEmpty) return const Center(child: Text('No members'));

          final monthIndex = pool.currentMonthIndex;
          
          return ListView.builder(
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              final isPaid = provider.hasMemberPaid(member.id, monthIndex);
              
              return CheckboxListTile(
                title: Text(member.name),
                value: isPaid,
                onChanged: (val) {
                  provider.togglePayment(member.id, monthIndex, val ?? false);
                },
                secondary: CircleAvatar(child: Text(member.name[0])),
              );
            },
          );
        },
      ),
    );
  }
}
""",
    "lucky_draw_screen.dart": """
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/pool_provider.dart';
import '../models/member_model.dart';

class LuckyDrawScreen extends StatefulWidget {
  const LuckyDrawScreen({super.key});

  @override
  State<LuckyDrawScreen> createState() => _LuckyDrawScreenState();
}

class _LuckyDrawScreenState extends State<LuckyDrawScreen> {
  MemberModel? _winner;
  late ConfettiController _confettiController;
  bool _drawing = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }
  
  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _startDraw() async {
    setState(() => _drawing = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate animation
    if (!mounted) return;
    
    final winner = await context.read<PoolProvider>().conductLuckyDraw();
    setState(() {
      _drawing = false;
      _winner = winner;
    });
    if (winner != null) {
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lucky Draw')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_winner == null && !_drawing) ...[
              ElevatedButton(
                onPressed: _startDraw,
                child: const Text('Tap to Draw!'),
              ),
            ] else if (_drawing) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('Shuffling names...'),
            ] else if (_winner != null) ...[
              ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
              ),
              const Text('🎉 Congratulations! 🎉', style: TextStyle(fontSize: 24)),
              Text(_winner!.name, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
              const Text('You won this month!'),
            ]
          ],
        ),
      ),
    );
  }
}
"""
}

for filename, content in files.items():
    filepath = os.path.join(screens_dir, filename)
    with open(filepath, "w", encoding="utf-8") as f:
        f.write(content.strip())
print("Screens generated.")
