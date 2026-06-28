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
  
  String? _selectedMemberId;
  final TextEditingController _remarkController = TextEditingController();
  
  @override
  void dispose() {
    _confettiController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _startDraw() async {
    setState(() => _drawing = true);
    await Future.delayed(const Duration(seconds: 2)); 
    if (!mounted) return;
    
    final winner = await context.read<PoolProvider>().conductLuckyDraw(
      manualWinnerId: _selectedMemberId,
      remark: _remarkController.text.isNotEmpty ? _remarkController.text : null,
    );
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
      backgroundColor: const Color(0xFF0F3818),
      appBar: AppBar(
        title: const Text('Lucky Draw', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
        
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_winner == null && !_drawing) ...[
                  Consumer<PoolProvider>(
                    builder: (context, provider, child) {
                      final eligibleMembers = provider.members.where((m) => !m.hasWon).toList();
                      return Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            const Text('Ready to pick a winner?', style: TextStyle(color: Colors.white70, fontSize: 18)),
                            const SizedBox(height: 24),
                            Theme(
                              data: Theme.of(context).copyWith(canvasColor: Colors.white),
                              child: DropdownButtonFormField<String?>(
                                value: _selectedMemberId,
                                decoration: InputDecoration(
                                  labelText: 'Select Winner (Optional)',
                                  labelStyle: const TextStyle(color: Colors.white),
                                  enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white54), borderRadius: BorderRadius.circular(12)),
                                  focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white), borderRadius: BorderRadius.circular(12)),
                                ),
                                style: const TextStyle(color: Colors.black87),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('Random Draw')),
                                  ...eligibleMembers.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name)))
                                ],
                                onChanged: (val) {
                                  setState(() => _selectedMemberId = val);
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _remarkController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Remark / Note (Optional)',
                                labelStyle: const TextStyle(color: Colors.white),
                                enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white54), borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white), borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _startDraw,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Start Draw', style: TextStyle(fontSize: 18)),
                  ),
                ] else if (_drawing) ...[
                  const CircularProgressIndicator(color: Colors.greenAccent),
                  const SizedBox(height: 16),
                  const Text('Shuffling names...', style: TextStyle(color: Colors.white, fontSize: 18)),
                ] else if (_winner != null) ...[
                  ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    colors: const [Colors.green, Colors.yellow, Colors.orange, Colors.red, Colors.blue],
                  ),
                  // Congratulations script
                  const Text('Congratulations!', style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.orangeAccent, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 12),
                  const Text("This Month's Winner", style: TextStyle(fontSize: 18, color: Colors.white)),
                  const SizedBox(height: 32),
                  // Avatar with glowing border
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.greenAccent.withOpacity(0.5), width: 4),
                      boxShadow: [
                        BoxShadow(color: Colors.greenAccent.withOpacity(0.3), blurRadius: 30, spreadRadius: 10),
                      ],
                    ),
                    child: const CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white,
                      backgroundImage: NetworkImage('https://i.pravatar.cc/200'),
                      child: Icon(Icons.person, size: 60, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Ribbon for name
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(_winner!.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(height: 32),
                  const Text('You received', style: TextStyle(fontSize: 18, color: Colors.white70)),
                  Consumer<PoolProvider>(
                    builder: (context, provider, child) {
                      final amount = provider.currentPool!.contributionAmount * provider.members.length;
                      return Text('₹${amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.greenAccent));
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text('🎉 Congratulations! 🎉', style: TextStyle(fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 8),
                  const Text('Keep Saving & Keep Growing!', style: TextStyle(fontSize: 14, color: Colors.white70)),
                  const SizedBox(height: 48),
                ]
              ],
            ),
          ),
          if (_winner != null)
            Positioned(
              bottom: 32,
              left: 24,
              right: 24,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Next Month', style: TextStyle(fontSize: 16)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}