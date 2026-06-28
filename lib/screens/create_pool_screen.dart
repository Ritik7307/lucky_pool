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
        Navigator.pop(context); 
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