import 'package:flutter/material.dart';

import '../main.dart';
import '../models/gift_models.dart';
import '../services/api_service.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/gift_card_widget.dart';
import '../widgets/giftly_wordmark.dart';
import '../widgets/product_detail_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onAuthChanged,
  });

  final List<GiftProduct> favorites;
  final ValueChanged<GiftProduct> onToggleFavorite;
  final void Function(GiftProduct product, [int quantity]) onAddToCart;
  final VoidCallback onAuthChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool loadingRecords = false;
  String? recordsError;
  List<OrderRecord> orders = [];
  List<GiftBoxRecord> giftBoxes = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (ApiService.currentUser != null) {
      _loadRecords();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    if (ApiService.currentUser == null) return;
    setState(() {
      loadingRecords = true;
      recordsError = null;
    });
    try {
      final result = await Future.wait([
        ApiService.getOrders(),
        ApiService.getGiftBoxes(),
      ]);
      if (!mounted) return;
      setState(() {
        orders = result[0] as List<OrderRecord>;
        giftBoxes = result[1] as List<GiftBoxRecord>;
        loadingRecords = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        recordsError = e.toString();
        loadingRecords = false;
      });
    }
  }

  Future<void> _openAuth() async {
    final ok = await showAuthBottomSheet(context);
    if (ok && mounted) {
      widget.onAuthChanged();
      _loadRecords();
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    setState(() {
      orders = [];
      giftBoxes = [];
    });
    widget.onAuthChanged();
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiService.currentUser;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const GiftlyAppBarTitle(title: 'Миний булан'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Гарах',
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9E1B24), Color(0xFF74131D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    child: Icon(
                      user != null
                          ? Icons.person_rounded
                          : Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: user != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.username,
                                style: const TextStyle(
                                  fontFamily: 'serif',
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (user.email.isNotEmpty)
                                Text(
                                  user.email,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12.5,
                                  ),
                                ),
                            ],
                          )
                        : const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Зочин хэрэглэгч',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Захиалгын түүхээ харахын тулд нэвтэрнэ үү.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (user == null)
                    ElevatedButton(
                      onPressed: _openAuth,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.text,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Нэвтрэх',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primaryDark,
            unselectedLabelColor: AppColors.subText,
            indicatorColor: AppColors.primaryDark,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
            tabs: [
              Tab(text: 'Таалагдсан (${widget.favorites.length})'),
              const Tab(text: 'Захиалгууд'),
              const Tab(text: 'Миний багц'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFavoritesTab(),
                _buildOrdersTab(),
                _buildGiftBoxesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab() {
    if (widget.favorites.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Таалагдсан бэлэг одоогоор алга. Зүрхэн дээр дарж хадгалаарай ♡',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.subText, fontSize: 13),
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.favorites.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.64,
      ),
      itemBuilder: (_, idx) {
        final item = widget.favorites[idx];
        return GiftCardWidget(
          product: item,
          isFavorite: true,
          onToggleFavorite: () => widget.onToggleFavorite(item),
          onAdd: () => widget.onAddToCart(item),
          onTap: () => showProductDetailSheet(
            context: context,
            product: item,
            isFavorite: true,
            onToggleFavorite: () => widget.onToggleFavorite(item),
            onAddToCart: (p, qty) => widget.onAddToCart(p, qty),
          ),
        );
      },
    );
  }

  Widget _buildOrdersTab() {
    if (ApiService.currentUser == null) {
      return _LoginPrompt(onLogin: _openAuth);
    }
    if (loadingRecords) {
      return const Center(child: CircularProgressIndicator());
    }
    if (recordsError != null) {
      return Center(
        child: TextButton(
          onPressed: _loadRecords,
          child: const Text('Дахин ачаалах'),
        ),
      );
    }
    if (orders.isEmpty) {
      return const Center(
        child: Text(
          'Захиалга одоогоор алга байна.',
          style: TextStyle(color: AppColors.subText),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadRecords,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, idx) {
          final order = orders[idx];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.lightPink,
                foregroundColor: AppColors.primaryDark,
                child: Text('#${order.id}'),
              ),
              title: Text(
                '${order.phone} • ${order.itemCount} ширхэг',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${order.address}\nТөлөв: ${order.status}'),
              isThreeLine: true,
              trailing: Text(
                formatMnt(order.total),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGiftBoxesTab() {
    if (ApiService.currentUser == null) {
      return _LoginPrompt(onLogin: _openAuth);
    }
    if (loadingRecords) {
      return const Center(child: CircularProgressIndicator());
    }
    if (giftBoxes.isEmpty) {
      return const Center(
        child: Text(
          'Хадгалсан бэлгийн багц одоогоор алга байна.',
          style: TextStyle(color: AppColors.subText),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadRecords,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: giftBoxes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, idx) {
          final box = giftBoxes[idx];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.lightPink,
                foregroundColor: AppColors.primaryDark,
                child: Icon(Icons.card_giftcard_rounded),
              ),
              title: Text(
                'Багц #${box.id} • ${box.recipient}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(box.budget),
              trailing: Text(
                formatMnt(box.totalPrice),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt({required this.onLogin});
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock_open_rounded,
            size: 40,
            color: AppColors.primaryDark,
          ),
          const SizedBox(height: 10),
          const Text(
            'Нэвтэрсний дараа таны захиалга болон угсарсан бэлгийн түүх энд харагдана.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.subText, fontSize: 13),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: onLogin,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Нэвтрэх / Бүртгүүлэх'),
          ),
        ],
      ),
    ),
  );
}
