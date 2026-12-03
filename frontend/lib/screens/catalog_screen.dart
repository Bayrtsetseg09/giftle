import 'package:flutter/material.dart';

import '../main.dart';
import '../models/gift_models.dart';
import '../services/api_service.dart';
import '../widgets/boutique_widgets.dart';
import '../widgets/gift_card_widget.dart';
import '../widgets/product_detail_sheet.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.filter,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onOpenBuilder,
  });

  final CatalogFilter filter;
  final Set<String> favoriteIds;
  final ValueChanged<GiftProduct> onToggleFavorite;
  final void Function(GiftProduct product, [int quantity]) onAddToCart;
  final VoidCallback onOpenBuilder;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final searchCtrl = TextEditingController();
  List<LookupItem> categories = [];
  List<BudgetItem> budgets = [];
  List<GiftProduct> products = [];

  String? categoryFilter;
  String? recipientFilter;
  String? typeFilter;
  int? minPrice;
  int? maxPrice;
  String? budgetLabel;

  bool loading = true;
  String? error;

  static const recipients = [
    'Хайртдаа',
    'Ээждээ',
    'Аавдаа',
    'Найздаа',
    'Өөртөө',
    'Дүүдээ',
    'Эмээдээ',
    'Өвөөдөө',
    'Багшдаа',
  ];

  @override
  void initState() {
    super.initState();
    _applyIncomingFilter(widget.filter);
    _loadLookups();
    _search();
  }

  @override
  void didUpdateWidget(covariant CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter.version != widget.filter.version) {
      _applyIncomingFilter(widget.filter);
      _search();
    }
  }

  void _applyIncomingFilter(CatalogFilter f) {
    categoryFilter = f.category;
    recipientFilter = f.recipient;
    typeFilter = f.type;
    minPrice = f.minPrice;
    maxPrice = f.maxPrice;
    budgetLabel = f.budgetLabel;
    if (f.search != null) {
      searchCtrl.text = f.search!;
    }
  }

  Future<void> _loadLookups() async {
    try {
      final results = await Future.wait([
        ApiService.getCategories(),
        ApiService.getBudgets(),
      ]);
      if (!mounted) return;
      setState(() {
        categories = (results[0] as List<LookupItem>)
            .where((c) => c.productCount > 0)
            .toList();
        budgets = results[1] as List<BudgetItem>;
      });
    } catch (_) {}
  }

  Future<void> _search() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await ApiService.getProducts(
        search: searchCtrl.text,
        category: categoryFilter,
        recipient: recipientFilter,
        type: typeFilter,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      if (mounted) {
        setState(() {
          products = result;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          loading = false;
        });
      }
    }
  }

  int get _activeFilterCount {
    int count = 0;
    if (recipientFilter != null) count++;
    if (typeFilter != null) count++;
    if (minPrice != null || maxPrice != null) count++;
    return count;
  }

  void _openFilterSheet() {
    String? tempRecipient = recipientFilter;
    String? tempType = typeFilter;
    int? tempMin = minPrice;
    int? tempMax = maxPrice;
    String? tempBudgetLabel = budgetLabel;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            24 + MediaQuery.paddingOf(ctx).bottom,
          ),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDFD0CC),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Бэлгийн шүүлтүүр',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setModalState(() {
                        tempRecipient = null;
                        tempType = null;
                        tempMin = null;
                        tempMax = null;
                        tempBudgetLabel = null;
                      }),
                      child: const Text('Цэвэрлэх'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Хэнд зориулсан',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Бүх хүн'),
                      selected: tempRecipient == null,
                      selectedColor: AppColors.lightPink,
                      onSelected: (_) =>
                          setModalState(() => tempRecipient = null),
                    ),
                    ...recipients.map(
                      (r) => ChoiceChip(
                        label: Text(r),
                        selected: tempRecipient == r,
                        selectedColor: AppColors.lightPink,
                        onSelected: (_) => setModalState(
                          () => tempRecipient = tempRecipient == r ? null : r,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Бүтээгдэхүүний төрөл',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Бүгд'),
                      selected: tempType == null,
                      selectedColor: AppColors.lightPink,
                      onSelected: (_) => setModalState(() => tempType = null),
                    ),
                    ChoiceChip(
                      label: const Text('Бэлэг & Цэцэг'),
                      selected: tempType == 'item',
                      selectedColor: AppColors.lightPink,
                      onSelected: (_) => setModalState(() => tempType = 'item'),
                    ),
                    ChoiceChip(
                      label: const Text('Хайрцаг & Баглаа'),
                      selected: tempType == 'box',
                      selectedColor: AppColors.lightPink,
                      onSelected: (_) => setModalState(() => tempType = 'box'),
                    ),
                  ],
                ),
                if (budgets.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Төсвийн ангилал',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Бүх үнэ'),
                        selected: tempMin == null && tempMax == null,
                        selectedColor: AppColors.lightPink,
                        onSelected: (_) => setModalState(() {
                          tempMin = null;
                          tempMax = null;
                          tempBudgetLabel = null;
                        }),
                      ),
                      ...budgets.map((b) {
                        final selected =
                            tempMin == b.minPrice && tempMax == b.maxPrice;
                        return ChoiceChip(
                          label: Text(b.name),
                          selected: selected,
                          selectedColor: AppColors.lightPink,
                          onSelected: (_) => setModalState(() {
                            if (selected) {
                              tempMin = null;
                              tempMax = null;
                              tempBudgetLabel = null;
                            } else {
                              tempMin = b.minPrice;
                              tempMax = b.maxPrice;
                              tempBudgetLabel = b.name;
                            }
                          }),
                        );
                      }),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        recipientFilter = tempRecipient;
                        typeFilter = tempType;
                        minPrice = tempMin;
                        maxPrice = tempMax;
                        budgetLabel = tempBudgetLabel;
                      });
                      Navigator.pop(ctx);
                      _search();
                    },
                    child: const Text(
                      'Шүүлтүүр хэрэглэх',
                      style: TextStyle(fontWeight: FontWeight.w800),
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

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF9E1B24),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                size: 18,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Бэлгийн дэлгүүр',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: widget.onOpenBuilder,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.text,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.auto_awesome, size: 15),
              label: const Text(
                'Угсрах',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primaryDark,
        onRefresh: _search,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: BoutiqueWaveHeader(
                eyebrow: 'GIFTLY · СОНГОМОЛ БЭЛЭГ',
                title: 'Хайртай хүндээ төгс бэлгийг олоорой',
                subtitle: 'Аяга, цэцэгс, шоколад, бэлгийн багц бүгд нэг дор.',
                trailing: const BoutiqueHeaderIconBadge(
                  icon: Icons.card_giftcard_rounded,
                ),
                bottomChild: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppColors.cardShadow,
                        ),
                        child: TextField(
                          controller: searchCtrl,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _search(),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Бэлэг, аяга, цэцэг хайх...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.primaryDark,
                            ),
                            suffixIcon: searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      searchCtrl.clear();
                                      _search();
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: _openFilterSheet,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: _activeFilterCount > 0
                              ? AppColors.secondary
                              : Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _activeFilterCount > 0
                                ? AppColors.secondary
                                : Colors.white24,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 19,
                              color: _activeFilterCount > 0
                                  ? AppColors.text
                                  : Colors.white,
                            ),
                            if (_activeFilterCount > 0) ...[
                              const SizedBox(width: 6),
                              Text(
                                '$_activeFilterCount',
                                style: const TextStyle(
                                  color: AppColors.text,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 10),
                child: SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _CategoryChip(
                        label: 'Бүгд',
                        selected: categoryFilter == null,
                        onTap: () {
                          setState(() => categoryFilter = null);
                          _search();
                        },
                      ),
                      ...categories.map((c) {
                        final selected =
                            categoryFilter == '${c.id}' || categoryFilter == c.slug;
                        return _CategoryChip(
                          label: '${c.name} (${c.productCount})',
                          selected: selected,
                          onTap: () {
                            setState(
                              () => categoryFilter = selected ? null : '${c.id}',
                            );
                            _search();
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
            if (_activeFilterCount > 0)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (recipientFilter != null)
                          _ActiveFilterPill(
                            label: recipientFilter!,
                            onClear: () {
                              setState(() => recipientFilter = null);
                              _search();
                            },
                          ),
                        if (typeFilter != null)
                          _ActiveFilterPill(
                            label: typeFilter == 'box' ? 'Хайрцаг' : 'Бэлэг',
                            onClear: () {
                              setState(() => typeFilter = null);
                              _search();
                            },
                          ),
                        if (minPrice != null || maxPrice != null)
                          _ActiveFilterPill(
                            label: budgetLabel ??
                                '${minPrice ?? 0}–${maxPrice ?? '∞'}₮',
                            onClear: () {
                              setState(() {
                                minPrice = null;
                                maxPrice = null;
                                budgetLabel = null;
                              });
                              _search();
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: InkWell(
                  onTap: widget.onOpenBuilder,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF1EC), Color(0xFFFFF6E5)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFF3D5CB)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.primaryDark,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Өөрийнхөөрөө бэлгийн багц угсрах уу?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.text,
                                ),
                              ),
                              Text(
                                'Хайрцаг + Бэлэг + Мэндчилгээ + 10 захиа',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.subText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 15,
                          color: AppColors.primaryDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ..._buildResultSlivers(),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildResultSlivers() {
    if (loading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wifi_off_outlined,
                    size: 42,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Бүтээгдэхүүн ачаалсангүй\n$error',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _search,
                    child: const Text('Дахин оролдох'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }
    if (products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 46,
                    color: AppColors.subText,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Тохирох бэлэг олдсонгүй.',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () {
                      searchCtrl.clear();
                      setState(() {
                        categoryFilter = null;
                        recipientFilter = null;
                        typeFilter = null;
                        minPrice = null;
                        maxPrice = null;
                        budgetLabel = null;
                      });
                      _search();
                    },
                    child: const Text('Бүх шүүлтүүр цэвэрлэх'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final p = products[index];
              return GiftCardWidget(
                product: p,
                isFavorite: widget.favoriteIds.contains(p.id),
                onToggleFavorite: () => widget.onToggleFavorite(p),
                onAdd: () => widget.onAddToCart(p),
                onTap: () => showProductDetailSheet(
                  context: context,
                  product: p,
                  isFavorite: widget.favoriteIds.contains(p.id),
                  onToggleFavorite: () => widget.onToggleFavorite(p),
                  onAddToCart: (item, qty) => widget.onAddToCart(item, qty),
                ),
              );
            },
            childCount: products.length,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.64,
          ),
        ),
      ),
    ];
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryDark : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.primaryDark : AppColors.border,
              ),
              boxShadow: selected ? AppColors.cardShadow : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.text,
              ),
            ),
          ),
        ),
      );
}

class _ActiveFilterPill extends StatelessWidget {
  const _ActiveFilterPill({required this.label, required this.onClear});
  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: InputChip(
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          backgroundColor: AppColors.lightPink,
          side: BorderSide.none,
          deleteIcon:
              const Icon(Icons.close, size: 15, color: AppColors.primaryDark),
          onDeleted: onClear,
          visualDensity: VisualDensity.compact,
        ),
      );
}
