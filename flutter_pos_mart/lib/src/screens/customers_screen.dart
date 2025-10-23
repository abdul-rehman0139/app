import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../db/app_database.dart';
import '../models/customer.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Customer> _customers = [];
  bool _loading = false;
  String _query = '';

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = context.read<AppDatabase>();
    _customers = await db.listCustomers(query: _query);
    setState(() => _loading = false);
  }

  Future<void> _showDialog([Customer? c]) async {
    final nameCtrl = TextEditingController(text: c?.name);
    final phoneCtrl = TextEditingController(text: c?.phone);
    final emailCtrl = TextEditingController(text: c?.email);
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(c == null ? 'Add Customer' : 'Edit Customer'),
        content: SizedBox(
          width: 360,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                TextFormField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
                TextFormField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final db = context.read<AppDatabase>();
              await db.upsertCustomer(Customer(
                id: c?.id,
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                email: emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
                createdAt: c?.createdAt ?? DateTime.now(),
              ));
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
    await _load();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [IconButton(onPressed: () => _showDialog(), icon: const Icon(Icons.add))],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search customers...'),
              onChanged: (v) {
                _query = v;
                _load();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.separated(
                      itemCount: _customers.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final c = _customers[index];
                        return ListTile(
                          title: Text(c.name),
                          subtitle: Text([c.phone, c.email].where((e) => e != null && e!.isNotEmpty).join(' • ')),
                          onTap: () => _showDialog(c),
                        );
                      },
                    ),
                  ),
          )
        ],
      ),
    );
  }
}
