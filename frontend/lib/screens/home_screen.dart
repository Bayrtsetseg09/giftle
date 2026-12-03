import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../main.dart';
import '../models/gift_models.dart';
import '../services/api_service.dart';
import '../widgets/gift_card_widget.dart';
import '../widgets/giftly_wordmark.dart';
import '../widgets/product_detail_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.favoriteIds,
    required this.cartCount,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onOpenCatalog,
    required this.onOpenBuilder,
    required this.onOpenCart,
  });

  final Set<String> favoriteIds;
  final int cartCount;
  final ValueChanged<GiftProduct> onToggleFavorite;
  final void Function(GiftProduct product, [int quantity]) onAddToCart;
  final void Function([CatalogFilter? filter]) onOpenCatalog;
  final void Function({
    String? recipient,
    String? budget,
    bool openTenLetters,
  }) onOpenBuilder;
  final VoidCallback onOpenCart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool loading = true;
  String? error;
  List<LookupItem> categories = [];
  List<BudgetItem> budgets = [];
  List<GiftProduct> bestsellers = [];
  List<GiftProduct> readyBundles = [];

  static const _recipients = [
    {'emoji': '💌', 'label': 'Хайртдаа', 'sub': 'Романтик', 'key': 'Хайртдаа'},
    {'emoji': '💐', 'label': 'Ээждээ', 'sub': 'Хайр хүндэтгэл', 'key': 'Ээждээ'},
    {'emoji': '🎁', 'label': 'Аавдаа', 'sub': 'Онцгой багц', 'key': 'Аавдаа'},
    {'emoji': '✨', 'label': 'Найздаа', 'sub': 'Дурсамж', 'key': 'Найздаа'},
    {'emoji': '🌙', 'label': 'Өөртөө', 'sub': 'Өөрийгөө баярлуул', 'key': 'Өөртөө'},
    {'emoji': '🎈', 'label': 'Дүүдээ', 'sub': 'Өхөөрдөм', 'key': 'Дүүдээ'},
    {'emoji': '🧶', 'label': 'Эмээдээ', 'sub': 'Дулаахан', 'key': 'Эмээдээ'},
    {'emoji': '🧣', 'label': 'Өвөөдөө', 'sub': 'Халамж', 'key': 'Өвөөдөө'},
    {'emoji': '🍎', 'label': 'Багшдаа', 'sub': 'Талархал', 'key': 'Багшдаа'},
  ];

  static const _categoryStyles = <String, Map<String, dynamic>>{
    'cutecup': {
      'icon': Icons.coffee_outlined,
      'bg': Color(0xFFFFEFEA),
      'fg': Color(0xFFB52B35),
    },
    'gift-bundle': {
      'icon': Icons.card_giftcard_rounded,
      'bg': Color(0xFFFFF6E5),
      'fg': Color(0xFFC58B12),
    },
    'flowers': {
      'icon': Icons.local_florist_outlined,
      'bg': Color(0xFFFCE9E6),
      'fg': Color(0xFF941D27),
    },
    'packaging': {
      'icon': Icons.inventory_2_outlined,
      'bg': Color(0xFFFFF1EE),
      'fg': Color(0xFFB52B35),
    },
    'greeting': {
      'icon': Icons.mark_email_read_outlined,
      'bg': Color(0xFFFFF6E5),
      'fg': Color(0xFFD97706),
    },
    'accessories': {
      'icon': Icons.auto_awesome_outlined,
      'bg': Color(0xFFFCE9E6),
      'fg': Color(0xFF941D27),
    },
    'monita': {
      'icon': Icons.celebration_outlined,
      'bg': Color(0xFFFFEFEA),
      'fg': Color(0xFFB52B35),
    },
    'sweets': {
      'icon': Icons.cake_outlined,
      'bg': Color(0xFFFFF6E5),
      'fg': Color(0xFFC58B12),
    },
    'home': {
      'icon': Icons.wb_incandescent_outlined,
      'bg': Color(0xFFFCE9E6),
      'fg': Color(0xFF941D27),
    },
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.getCategories(),
        ApiService.getBudgets(),
        ApiService.getProducts(monita: true),
        ApiService.getProducts(category: 'gift-bundle'),
      ]);
      if (!mounted) return;
      final loadedCategories = (results[0] as List<LookupItem>)
          .where((c) => c.productCount > 0)
          .toList();
      final loadedBudgets = results[1] as List<BudgetItem>;
      var loadedBestsellers = results[2] as List<GiftProduct>;
      var loadedBundles = results[3] as List<GiftProduct>;

      if (loadedBestsellers.isEmpty || loadedBundles.isEmpty) {
        final fallback = await ApiService.getProducts(type: 'item');
        if (loadedBestsellers.isEmpty) {
          loadedBestsellers = fallback.take(6).toList();
        }
        if (loadedBundles.isEmpty) {
          loadedBundles = fallback.take(4).toList();
        }
      }

      setState(() {
        categories = loadedCategories;
        budgets = loadedBudgets;
        bestsellers = loadedBestsellers;
        readyBundles = loadedBundles;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _openDetail(GiftProduct product) {
    showProductDetailSheet(
      context: context,
      product: product,
      isFavorite: widget.favoriteIds.contains(product.id),
      onToggleFavorite: () => widget.onToggleFavorite(product),
      onAddToCart: (p, qty) => widget.onAddToCart(p, qty),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const GiftlyWordmark(fontSize: 21),
        actions: [
          IconButton(
            tooltip: 'Хайх',
            onPressed: () => widget.onOpenCatalog(),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Сагс',
            onPressed: widget.onOpenCart,
            icon: Badge(
              isLabelVisible: widget.cartCount > 0,
              backgroundColor: AppColors.primaryDark,
              label: Text('${widget.cartCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primaryDark,
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _WaveHeroBanner(
              onBuildGift: () => widget.onOpenBuilder(),
              onViewProducts: () => widget.onOpenCatalog(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => widget.onOpenCatalog(),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryDark,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Аяга, цэцэг, бэлгийн багц хайх...',
                              style: TextStyle(
                                color: AppColors.subText,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.tune_rounded,
                            color: AppColors.subText,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionHeader(
                    eyebrow: 'ӨӨРИЙНХӨӨРӨӨ БЭЛДЭХ',
                    title: 'Хэнд бэлэглэх вэ?',
                    subtitle: 'Хүлээн авагчаа сонгоод 5 алхмаар бэлгээ угсраарай.',
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 118,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _recipients.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, idx) {
                        final r = _recipients[idx];
                        return InkWell(
                          onTap: () => widget.onOpenBuilder(
                            recipient: r['key'],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 104,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  r['emoji']!,
                                  style: const TextStyle(fontSize: 24),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  r['label']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'бэлдэх →',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryDark.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (error != null)
                    _OfflineRetryCard(onRetry: _loadData)
                  else ...[
                    const _SectionHeader(
                      eyebrow: 'ОНЦГОЙ ӨДӨРТ ЗОРИУЛСАН',
                      title: 'Бестселлер & Монита 🎁',
                      subtitle: 'Хамгийн их захиалагддаг бэлэн бэлгийн багцууд.',
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 276,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: bestsellers.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, idx) {
                          final item = bestsellers[idx];
                          return SizedBox(
                            width: 168,
                            child: GiftCardWidget(
                              product: item,
                              isFavorite: widget.favoriteIds.contains(item.id),
                              onToggleFavorite: () =>
                                  widget.onToggleFavorite(item),
                              onAdd: () => widget.onAddToCart(item),
                              onTap: () => _openDetail(item),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 26),
                    const _SectionHeader(
                      eyebrow: 'БҮХ БҮТЭЭГДЭХҮҮН',
                      title: 'Юу хайж байна вэ',
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.9,
                      ),
                      itemBuilder: (_, idx) {
                        final cat = categories[idx];
                        final style = _categoryStyles[cat.slug] ??
                            const {
                              'icon': Icons.card_giftcard_outlined,
                              'bg': Color(0xFFFCE9E6),
                              'fg': AppColors.primaryDark,
                            };
                        return InkWell(
                          onTap: () => widget.onOpenCatalog(
                            CatalogFilter(category: '${cat.id}'),
                          ),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: style['bg'] as Color,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    style['icon'] as IconData,
                                    color: style['fg'] as Color,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${cat.productCount} бараа',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.subText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    const _SectionHeader(
                      eyebrow: 'ТӨСӨВДӨӨ ТААРУУЛЖ ХАЙХ',
                      title: 'Төсөв хэдэн төгрөг вэ?',
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: budgets.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final b = budgets[idx];
                          return ActionChip(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            label: Text(
                              b.name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                            onPressed: () => widget.onOpenCatalog(
                              CatalogFilter(
                                minPrice: b.minPrice,
                                maxPrice: b.maxPrice,
                                budgetLabel: b.name,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                    _HowItWorksCard(
                      onStartBuilder: () => widget.onOpenBuilder(),
                    ),
                    const SizedBox(height: 12),
                    _OpenWhenPromoCard(
                      onTap: () => widget.onOpenBuilder(openTenLetters: true),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: _SectionHeader(
                            eyebrow: 'ЦАГ ХУГАЦАА ХЭМНЭХ',
                            title: 'Бэлэн бэлгийн багцууд',
                            subtitle: 'Шууд сагслаад захиалах боломжтой.',
                          ),
                        ),
                        TextButton(
                          onPressed: () => widget.onOpenCatalog(
                            const CatalogFilter(category: 'gift-bundle'),
                          ),
                          child: const Text(
                            'Бүгд →',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: readyBundles.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.64,
                      ),
                      itemBuilder: (_, idx) {
                        final item = readyBundles[idx];
                        return GiftCardWidget(
                          product: item,
                          isFavorite: widget.favoriteIds.contains(item.id),
                          onToggleFavorite: () => widget.onToggleFavorite(item),
                          onAdd: () => widget.onAddToCart(item),
                          onTap: () => _openDetail(item),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const _StoreInfoFooter(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
          letterSpacing: 0.7,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        title,
        style: const TextStyle(
          fontFamily: 'serif',
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
          height: 1.15,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 3),
        Text(
          subtitle!,
          style: const TextStyle(fontSize: 12.5, color: AppColors.subText),
        ),
      ],
    ],
  );
}

class _OfflineRetryCard extends StatelessWidget {
  const _OfflineRetryCard({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        const Icon(Icons.cloud_off_outlined, size: 36, color: AppColors.primary),
        const SizedBox(height: 10),
        const Text(
          'Бүтээгдэхүүн ачаалж чадсангүй. Django серверээ асаагаад дахин оролдоорой.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.subText),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Дахин ачаалах'),
        ),
      ],
    ),
  );
}

class _HowItWorksCard extends StatelessWidget {
  const _HowItWorksCard({required this.onStartBuilder});
  final VoidCallback onStartBuilder;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0E8),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFF6DCD2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ЯАЖ АЖИЛЛАДАГ ВЭ',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Бэлгээ өөрөө бүрдүүлээрэй',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 12),
        const _HowStep(number: '1', title: 'Хүлээн авагч ба сав баглаагаа сонго'),
        const _HowStep(number: '2', title: 'Гол бэлэг, CuteCup, цэцэгсээ нэм'),
        const _HowStep(number: '3', title: 'Мэндчилгээ & 10 захиа бичиж хүргүүл'),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onStartBuilder,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text(
              'Бэлгээ угсарч эхлэх',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    ),
  );
}

class _OpenWhenPromoCard extends StatelessWidget {
  const _OpenWhenPromoCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightPink,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3D1CC)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Text('💌', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OPEN WHEN · ОНЦГОЙ ЗАХИА',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Түүнд зориулсан 10 захиа бэлдэх',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Санасан, баярласан, гунигласан үедээ нээх захидлууд.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.subText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: AppColors.primaryDark,
          ),
        ],
      ),
    ),
  );
}

class _StoreInfoFooter extends StatelessWidget {
  const _StoreInfoFooter();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.favorite_rounded, color: AppColors.primaryDark, size: 18),
            SizedBox(width: 8),
            Text(
              'Giftly — Зөвхөн түүнд',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Text(
          'Улаанбаатар хот даяар өдөр бүр хүргэлттэй • Бүх бэлгийг хайрцаг, тууз, мэндчилгээний хамт бэлдэж хүргэнэ.',
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: AppColors.subText,
          ),
        ),
      ],
    ),
  );
}

class _WaveHeroBanner extends StatefulWidget {
  final VoidCallback onBuildGift;
  final VoidCallback onViewProducts;

  const _WaveHeroBanner({
    required this.onBuildGift,
    required this.onViewProducts,
  });

  @override
  State<_WaveHeroBanner> createState() => _WaveHeroBannerState();
}

class _WaveHeroBannerState extends State<_WaveHeroBanner> {
  static const _recipients = [
    'Хайртдаа',
    'Ээждээ',
    'Аавдаа',
    'Эмээдээ',
    'Өвөөдөө',
    'Найздаа',
    'Багшдаа',
    'Дүүдээ',
    'Өөртөө',
  ];
  Timer? _recipientTimer;
  int _recipientIndex = 0;

  @override
  void initState() {
    super.initState();
    _recipientTimer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      if (mounted) {
        setState(
          () => _recipientIndex = (_recipientIndex + 1) % _recipients.length,
        );
      }
    });
  }

  @override
  void dispose() {
    _recipientTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _BottomWaveClipper(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9E1B24), Color(0xFF74131D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.34,
                  child: Lottie.asset(
                    'assets/animations/snowfall.json',
                    fit: BoxFit.cover,
                    repeat: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 38),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'GIFTLY · ЗӨВХӨН ТҮҮНД',
                              style: TextStyle(
                                color: Color(0xFFFFD670),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 8),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 520),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) => ClipRect(
                                child: FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.55),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                              ),
                              child: Text(
                                '${_recipients[_recipientIndex]},',
                                key: ValueKey(_recipientIndex),
                                style: const TextStyle(
                                  fontFamily: 'serif',
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  height: 1.12,
                                  letterSpacing: -0.4,
                                ),
                              ),
                            ),
                            const Text(
                              'онцгой бэлэг.',
                              style: TextStyle(
                                fontFamily: 'serif',
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                height: 1.12,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 92,
                        height: 92,
                        child: Lottie.asset(
                          'assets/animations/gift_open.json',
                          fit: BoxFit.contain,
                          repeat: true,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.card_giftcard_rounded,
                            color: Color(0xFFFFD670),
                            size: 54,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Хайрцаг, гол бэлэг, цэцэг, мэндчилгээгээ өөрөө сонгож хайртай хүндээ хүргүүлээрэй.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: const Color(0xFFF7C948),
                            foregroundColor: const Color(0xFF231719),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          onPressed: widget.onBuildGift,
                          child: const Text(
                            'Бэлгийн багц бэлдье →',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        onPressed: widget.onViewProducts,
                        child: const Text(
                          'Бүх бэлэг',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 22);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height - 34,
      size.width * 0.5,
      size.height - 18,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height - 2,
      size.width,
      size.height - 18,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _HowStep extends StatelessWidget {
  const _HowStep({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primaryDark,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
