import 'package:flutter/material.dart';

import '../models/gift_models.dart';
import '../services/api_service.dart';
import '../widgets/giftly_wordmark.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  bool loading = true;
  String? error;
  List<OrderRecord> orders = [];
  List<GiftBoxRecord> giftBoxes = [];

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
        ApiService.getOrders(),
        ApiService.getGiftBoxes(),
      ]);
      if (mounted)
        setState(() {
          orders = result[0] as List<OrderRecord>;
          giftBoxes = result[1] as List<GiftBoxRecord>;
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
    appBar: AppBar(title: const GiftlyAppBarTitle(title: 'Миний бэлгийн түүх')),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Бүртгэлүүд ачаалсангүй: $error',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: _load,
                  child: const Text('Дахин оролдох'),
                ),
              ],
            ),
          )
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF9E1B24), Color(0xFF74131D)]),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('GIFTLY · ДУРСАМЖ', style: TextStyle(
                      color: Color(0xFFFFD670), fontSize: 10,
                      fontWeight: FontWeight.w800, letterSpacing: 1,
                    )),
                    SizedBox(height: 6),
                    Text('Таны бэлгийн түүх', style: TextStyle(
                      fontFamily: 'serif', color: Colors.white, fontSize: 25,
                      fontWeight: FontWeight.w800,
                    )),
                  ]),
                ),
                const Text(
                  'Захиалгын бүртгэл',
                  style: TextStyle(fontFamily: 'serif', fontSize: 21, fontWeight: FontWeight.w700),
                ),
                if (orders.isEmpty)
                  const Card(child: ListTile(
                    leading: Icon(Icons.inbox_outlined, color: Color(0xFF941D27)),
                    title: Text('Захиалга одоогоор алга байна.'),
                  )),
                ...orders.map(
                  (order) => Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${order.id}')),
                      title: Text('${order.phone} • ${order.itemCount} ширхэг'),
                      subtitle: Text(
                        '${order.address}\nТөлөв: ${order.status}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        formatMnt(order.total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Бэлдсэн бэлгийн багц',
                  style: TextStyle(fontFamily: 'serif', fontSize: 21, fontWeight: FontWeight.w700),
                ),
                if (giftBoxes.isEmpty)
                  const Card(child: ListTile(
                    leading: Icon(Icons.card_giftcard, color: Color(0xFF941D27)),
                    title: Text('Бэлдсэн бэлэг одоогоор алга байна.'),
                  )),
                ...giftBoxes.map(
                  (box) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.card_giftcard),
                      title: Text('Багц #${box.id} • ${box.recipient}'),
                      subtitle: Text('${box.budget} • ${box.createdAt}'),
                      trailing: Text(
                        formatMnt(box.totalPrice),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
              ),
            ),
          ),
  );
}
