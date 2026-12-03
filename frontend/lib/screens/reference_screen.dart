import 'package:flutter/material.dart';

import '../services/api_service.dart';

class ReferenceScreen extends StatefulWidget {
  const ReferenceScreen({super.key});

  @override
  State<ReferenceScreen> createState() => _ReferenceScreenState();
}

class _ReferenceScreenState extends State<ReferenceScreen> {
  bool loading = true;
  String? error;
  List<LookupItem> categories = [];
  List<LookupItem> occasions = [];
  List<BudgetItem> budgets = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await Future.wait([
        ApiService.getCategories(),
        ApiService.getOccasions(),
        ApiService.getBudgets(),
      ]);
      if (mounted)
        setState(() {
          categories = result[0] as List<LookupItem>;
          occasions = result[1] as List<LookupItem>;
          budgets = result[2] as List<BudgetItem>;
          loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          error = e.toString();
          loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Лавлах мэдээлэл')),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Лавлах мэдээлэл ачаалсангүй: $error',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: _load,
                  child: const Text('Дахин оролдох'),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _LookupSection(
                  title: 'Бүтээгдэхүүний ангилал',
                  icon: Icons.category_outlined,
                  names: categories.map((e) => e.name).toList(),
                ),
                _LookupSection(
                  title: 'Бэлэглэх тохиолдол',
                  icon: Icons.event_outlined,
                  names: occasions.map((e) => e.name).toList(),
                ),
                _LookupSection(
                  title: 'Үнийн ангилал',
                  icon: Icons.payments_outlined,
                  names: budgets
                      .map(
                        (e) =>
                            '${e.name} (${e.minPrice}₮–${e.maxPrice?.toString() ?? 'дээш'}₮)',
                      )
                      .toList(),
                ),
              ],
            ),
          ),
  );
}

class _LookupSection extends StatelessWidget {
  const _LookupSection({
    required this.title,
    required this.icon,
    required this.names,
  });
  final String title;
  final IconData icon;
  final List<String> names;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 16),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          if (names.isEmpty)
            const Text('Одоогоор мэдээлэл алга.')
          else
            ...names.map(
              (name) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_outline),
                title: Text(name),
              ),
            ),
        ],
      ),
    ),
  );
}
