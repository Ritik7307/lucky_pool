import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pool_provider.dart';
import 'create_pool_screen.dart';
import 'main_screen.dart';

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
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MainScreen()),
                    );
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