import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../db/app_database.dart';
import '../models/sale.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTimeRange? _range;
  List<Sale> _sales = [];
  bool _loading = false;

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = context.read<AppDatabase>();
    final from = _range?.start;
    final to = _range?.end;
    _sales = await db.listSales(from: from, to: to);
    setState(() => _loading = false);
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _range = DateTimeRange(start: DateTime(now.year, now.month, now.day), end: now);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd');
    final nf = NumberFormat.currency(symbol: '');

    final total = _sales.fold<double>(0, (s, e) => s + e.total);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDateRange: _range,
                  );
                  if (picked != null) {
                    setState(() => _range = picked);
                    _load();
                  }
                },
                icon: const Icon(Icons.date_range),
                label: Text('${df.format(_range!.start)} - ${df.format(_range!.end)}'),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Chip(label: Text('Total: ${nf.format(total)}')),
              ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    itemCount: _sales.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final s = _sales[index];
                      return ListTile(
                        title: Text('Sale #${s.id ?? ''} - ${df.format(s.createdAt)}'),
                        subtitle: Text('${s.items.length} items'),
                        trailing: Text(nf.format(s.total)),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }
}
