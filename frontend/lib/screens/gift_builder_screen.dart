import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../main.dart';
import '../models/gift_models.dart';
import '../services/api_service.dart';

class GiftBuilderScreen extends StatefulWidget {
  final List<GiftProduct> boxes;
  final List<GiftProduct> giftItems;
  final String? initialRecipient;
  final String? initialBudget;
  final bool openTenLettersMode;
  final void Function(CartEntry entry) onAddBundleToCart;

  const GiftBuilderScreen({
    super.key,
    required this.boxes,
    required this.giftItems,
    this.initialRecipient,
    this.initialBudget,
    this.openTenLettersMode = false,
    required this.onAddBundleToCart,
  });

  @override
  State<GiftBuilderScreen> createState() => _GiftBuilderScreenState();
}

class _GiftBuilderScreenState extends State<GiftBuilderScreen> {
  int currentStep = 0;
  late GiftProduct selectedBox;
  final Set<String> selectedItemIds = {};
  String selectedRecipient = 'Хайртдаа';
  String selectedBudget = '40,000–60,000₮';
  String? itemCategoryFilter;
  bool showTenLetters = false;
  bool isSaving = false;

  final TextEditingController recipientNameCtrl = TextEditingController();
  final TextEditingController messageCtrl = TextEditingController();
  final List<TextEditingController> letterCtrls = List.generate(
    10,
    (_) => TextEditingController(),
  );

  static const _stepTitles = [
    'Хэнд',
    'Хайрцаг',
    'Бэлэг',
    'Захиа',
    'Хянах',
  ];

  static const _recipientOptions = [
    {'emoji': '💌', 'label': 'Хайртдаа', 'sub': 'Романтик'},
    {'emoji': '💐', 'label': 'Ээждээ', 'sub': 'Хайр хүндэтгэл'},
    {'emoji': '🎁', 'label': 'Аавдаа', 'sub': 'Эрхэм бэлэг'},
    {'emoji': '✨', 'label': 'Найздаа', 'sub': 'Дурсамж'},
    {'emoji': '🌙', 'label': 'Өөртөө', 'sub': 'Өөрийгөө шагна'},
    {'emoji': '🎈', 'label': 'Дүүдээ', 'sub': 'Хөөрхөн'},
    {'emoji': '🧶', 'label': 'Эмээдээ', 'sub': 'Дулаахан'},
    {'emoji': '🧣', 'label': 'Өвөөдөө', 'sub': 'Халамж'},
    {'emoji': '🍎', 'label': 'Багшдаа', 'sub': 'Талархал'},
  ];

  static const _budgets = <String, int>{
    '20,000₮ хүртэл': 20000,
    '20,000–40,000₮': 40000,
    '40,000–60,000₮': 60000,
    '60,000–100,000₮': 100000,
    '100,000₮+': 150000,
  };

  static const _greetingTemplates = [
    'Төрсөн өдрийн халуун мэнд хүргэе! 🎂',
    'Чамдаа хязгааргүй их хайртай шүү ❤️',
    'Хайрт ээждээ эрүүл энх, аз жаргал хүсье 💐',
    'Сайхан инээмсэглээрэй, чамд зориулав ✨',
  ];

  static const _openWhenPrompts = [
    'Санасан үедээ нээгээрэй',
    'Гунигласан үедээ нээгээрэй',
    'Инээмсэглэмээр үедээ нээгээрэй',
    'Ядарсан үедээ нээгээрэй',
    'Төрсөн өдрөөрөө нээгээрэй',
    'Бороотой өдөр нээгээрэй',
    'Амжилт гаргасан үедээ нээгээрэй',
    'Унтахын өмнө нээгээрэй',
    'Өглөө сэрээд нээгээрэй',
    'Намайг бодох үедээ нээгээрэй',
  ];

  @override
  void initState() {
    super.initState();
    selectedBox = widget.boxes.first;
    if (widget.initialRecipient != null &&
        _recipientOptions.any((r) => r['label'] == widget.initialRecipient)) {
      selectedRecipient = widget.initialRecipient!;
    }
    if (widget.initialBudget != null &&
        _budgets.containsKey(widget.initialBudget)) {
      selectedBudget = widget.initialBudget!;
    }
    showTenLetters = widget.openTenLettersMode;
    if (widget.openTenLettersMode) {
      currentStep = 3;
    }
  }

  @override
  void dispose() {
    recipientNameCtrl.dispose();
    messageCtrl.dispose();
    for (final c in letterCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  List<GiftProduct> get _chosenItems => widget.giftItems
      .where((item) => selectedItemIds.contains(item.id))
      .toList();

  int get totalPrice {
    final itemsSum = _chosenItems.fold<int>(0, (sum, item) => sum + item.price);
    return selectedBox.price + itemsSum;
  }

  int get _budgetTarget => _budgets[selectedBudget] ?? 60000;

  String get _recipientEmoji => _recipientOptions.firstWhere(
        (r) => r['label'] == selectedRecipient,
        orElse: () => {'emoji': '🎁'},
      )['emoji']!;

  List<String> get _itemCategories {
    final set = <String>{};
    for (final item in widget.giftItems) {
      if (item.category.isNotEmpty) set.add(item.category);
    }
    return set.toList();
  }

  Future<void> _submitBundle() async {
    final nonEmptyLetters = letterCtrls
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    setState(() => isSaving = true);
    String? savedGiftBoxId;
    try {
      final savedId = await ApiService.createGiftBox(
        recipient: selectedRecipient,
        budget: selectedBudget,
        boxId: selectedBox.id,
        itemIds: selectedItemIds.toList(),
        greetingMessage: messageCtrl.text.trim(),
        openWhenNotes: nonEmptyLetters,
      );
      if (savedId != null) savedGiftBoxId = '$savedId';
    } catch (error) {
      if (mounted) {
        setState(() => isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Багцыг серверт хадгалж чадсангүй: $error'),
          ),
        );
      }
      return;
    }

    if (mounted) setState(() => isSaving = false);

    final chosenNames = _chosenItems.map((e) => e.name).toList();
    final summaryParts = <String>[
      'Хэнд: $selectedRecipient',
      'Хайрцаг: ${selectedBox.name}',
      if (chosenNames.isNotEmpty) 'Дотор нь: ${chosenNames.join(", ")}',
      if (recipientNameCtrl.text.trim().isNotEmpty)
        'Нэр: ${recipientNameCtrl.text.trim()}',
      if (messageCtrl.text.trim().isNotEmpty)
        'Мэндчилгээ: "${messageCtrl.text.trim()}"',
      if (nonEmptyLetters.isNotEmpty)
        'Open When: ${nonEmptyLetters.length} захиа',
    ];

    widget.onAddBundleToCart(
      CartEntry(
        title: 'Бэлгийн багц ($selectedRecipient)',
        subtitle: summaryParts.join(' • '),
        price: totalPrice,
        image: selectedBox.image,
        giftBoxId: savedGiftBoxId,
      ),
    );

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/animations/gift_open.json',
              width: 140,
              height: 124,
              repeat: false,
            ),
            const SizedBox(height: 4),
            const Text(
              'Таны бэлэг бэлэн боллоо',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Бэлгийн багцыг сагсанд амжилттай нэмлээ.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.subText),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.pop(dialogContext),
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: const Text('Сагс руу очих'),
              ),
            ),
          ],
        ),
      ),
    );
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
                Icons.auto_awesome_rounded,
                size: 18,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Бэлгийн студи',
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
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$_recipientEmoji $selectedRecipient',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _LiveStudioBanner(
            currentStep: currentStep,
            stepTitles: _stepTitles,
            recipientEmoji: _recipientEmoji,
            recipient: selectedRecipient,
            boxName: selectedBox.name,
            itemCount: selectedItemIds.length,
            totalPrice: totalPrice,
            budgetTarget: _budgetTarget,
            onTapStep: (idx) => setState(() => currentStep = idx),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _buildCurrentStep(),
            ),
          ),
          _StickySummaryBar(
            totalPrice: totalPrice,
            itemCount: selectedItemIds.length,
            currentStep: currentStep,
            totalSteps: _stepTitles.length,
            isSaving: isSaving,
            onBack: currentStep > 0
                ? () => setState(() => currentStep--)
                : null,
            onNext: () {
              if (currentStep < _stepTitles.length - 1) {
                setState(() => currentStep++);
              } else {
                _submitBundle();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 0:
        return _buildStepOneRecipient();
      case 1:
        return _buildStepTwoBox();
      case 2:
        return _buildStepThreeItems();
      case 3:
        return _buildStepFourMessage();
      default:
        return _buildStepFiveReview();
    }
  }

  Widget _buildStepOneRecipient() {
    return ListView(
      key: const ValueKey('step-0'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        const _StepHeader(
          eyebrow: 'АЛХАМ 1 / 5',
          title: 'Хэнд бэлэг бэлдэх вэ?',
          subtitle: 'Онцгой хүнийхээ ангилал болон төлөвлөсөн төсвөө сонгоорой.',
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _recipientOptions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.96,
          ),
          itemBuilder: (_, idx) {
            final opt = _recipientOptions[idx];
            final label = opt['label']!;
            final selected = selectedRecipient == label;
            return InkWell(
              onTap: () => setState(() => selectedRecipient = label),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [Color(0xFFFCE9E6), Color(0xFFFFF6E5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: selected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? AppColors.primaryDark : AppColors.border,
                    width: selected ? 2 : 1,
                  ),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(opt['emoji']!, style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: selected ? AppColors.primaryDark : AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      opt['sub']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: AppColors.subText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                    color: AppColors.primaryDark,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Төлөвлөсөн төсөв',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _budgets.keys.map((b) {
                  final active = selectedBudget == b;
                  return ChoiceChip(
                    label: Text(b),
                    selected: active,
                    selectedColor: AppColors.primaryDark,
                    backgroundColor: AppColors.background,
                    side: BorderSide(
                      color: active ? AppColors.primaryDark : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : AppColors.text,
                    ),
                    onSelected: (_) => setState(() => selectedBudget = b),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepTwoBox() {
    return ListView(
      key: const ValueKey('step-1'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        const _StepHeader(
          eyebrow: 'АЛХАМ 2 / 5',
          title: 'Сав, баглаа боодол сонгох',
          subtitle: 'Бэлгийг тань илүү онцгой болгох хайрцаг эсвэл баглаа боодлоо сонгоно уу.',
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.boxes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (_, idx) {
            final box = widget.boxes[idx];
            final isSelected = box.id == selectedBox.id;
            return InkWell(
              onTap: () => setState(() => selectedBox = box),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.lightPink : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryDark : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: AspectRatio(
                              aspectRatio: 1.12,
                              child: box.image.isEmpty
                                  ? Container(
                                      color: AppColors.lightPink,
                                      child: const Icon(
                                        Icons.inventory_2_outlined,
                                        size: 38,
                                        color: AppColors.primaryDark,
                                      ),
                                    )
                                  : Image.network(
                                      box.image,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        color: AppColors.lightPink,
                                        child: const Icon(
                                          Icons.inventory_2_outlined,
                                          size: 38,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            top: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.redeem_rounded,
                                    size: 11,
                                    color: AppColors.primaryDark,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'Баглаа',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryDark,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              box.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                                height: 1.2,
                              ),
                            ),
                            if (box.description.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                box.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.subText,
                                ),
                              ),
                            ],
                            const Spacer(),
                            Text(
                              formatMnt(box.price),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStepThreeItems() {
    final filteredItems = itemCategoryFilter == null
        ? widget.giftItems
        : widget.giftItems
            .where((e) => e.category == itemCategoryFilter)
            .toList();

    return Column(
      key: const ValueKey('step-2'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _StepHeader(
                eyebrow: 'АЛХАМ 3 / 5',
                title: 'Гол бэлэг & нэмэлтүүд',
                subtitle: 'Хайрцагт багтаах аяга, цэцэг, амттанаа сонгоорой.',
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('Бүгд'),
                        selected: itemCategoryFilter == null,
                        selectedColor: AppColors.primaryDark,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: itemCategoryFilter == null
                              ? Colors.white
                              : AppColors.text,
                        ),
                        onSelected: (_) =>
                            setState(() => itemCategoryFilter = null),
                      ),
                    ),
                    ..._itemCategories.map((cat) {
                      final active = itemCategoryFilter == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: active,
                          selectedColor: AppColors.primaryDark,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : AppColors.text,
                          ),
                          onSelected: (_) => setState(
                            () => itemCategoryFilter = active ? null : cat,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: filteredItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.67,
            ),
            itemBuilder: (_, idx) {
              final item = filteredItems[idx];
              final checked = selectedItemIds.contains(item.id);
              return InkWell(
                onTap: () => setState(() {
                  if (!selectedItemIds.add(item.id)) {
                    selectedItemIds.remove(item.id);
                  }
                }),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    color: checked ? AppColors.lightPink : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: checked ? AppColors.primaryDark : AppColors.border,
                      width: checked ? 2 : 1,
                    ),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: AspectRatio(
                                aspectRatio: 1.08,
                                child: item.image.isEmpty
                                    ? Container(
                                        color: AppColors.lightPink,
                                        child: const Icon(
                                          Icons.card_giftcard_rounded,
                                          color: AppColors.primaryDark,
                                          size: 36,
                                        ),
                                      )
                                    : Image.network(
                                        item.image,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          color: AppColors.lightPink,
                                          child: const Icon(
                                            Icons.card_giftcard_rounded,
                                            color: AppColors.primaryDark,
                                            size: 36,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: checked
                                      ? AppColors.primaryDark
                                      : Colors.white.withValues(alpha: 0.92),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: checked
                                        ? AppColors.primaryDark
                                        : AppColors.border,
                                  ),
                                ),
                                child: Icon(
                                  checked ? Icons.check : Icons.add,
                                  size: 16,
                                  color: checked
                                      ? Colors.white
                                      : AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.subText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                  height: 1.2,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                formatMnt(item.price),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStepFourMessage() {
    final previewName = recipientNameCtrl.text.trim();
    final previewMsg = messageCtrl.text.trim();

    return ListView(
      key: const ValueKey('step-3'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        const _StepHeader(
          eyebrow: 'АЛХАМ 4 / 5',
          title: 'Мэндчилгээ & Open When захиа',
          subtitle: 'Бэлгийн карт дээр бичигдэх сэтгэлийн үгээ урьдчилан хараарай.',
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFFBF4), Color(0xFFFFF1EC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.secondary, width: 1.5),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    previewName.isEmpty
                        ? 'Хайрт $selectedRecipient,'
                        : 'Хайрт $previewName,',
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryDark,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                previewMsg.isEmpty
                    ? 'Таны бичих мэндчилгээний үг энд харагдана...'
                    : previewMsg,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                  color: previewMsg.isEmpty ? AppColors.subText : AppColors.text,
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Зөвхөн чамд · Giftly 💌',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.subText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: recipientNameCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Хүлээн авагчийн нэр (заавал биш)',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: messageCtrl,
          maxLines: 3,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Мэндчилгээний үг',
            hintText: 'Жишээ: Чамдаа хамгийн сайхан бүхнийг хүсье...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Бэлэн загвараас сонгох:',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.subText,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _greetingTemplates.map((tpl) {
            return ActionChip(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
              label: Text(
                tpl,
                style: const TextStyle(fontSize: 11.5, color: AppColors.text),
              ),
              onPressed: () => setState(() => messageCtrl.text = tpl),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFCE9E6), Color(0xFFFFF6E5)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF3D1CC)),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: AppColors.primaryDark,
            title: const Text(
              'Open When · 10 захиа нэмэх 💌',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.text,
              ),
            ),
            subtitle: const Text(
              'Онцгой мөч бүрт зориулсан 10 дугтуйтай захиа',
              style: TextStyle(fontSize: 11.5, color: AppColors.subText),
            ),
            value: showTenLetters,
            onChanged: (val) => setState(() => showTenLetters = val),
          ),
        ),
        if (showTenLetters) ...[
          const SizedBox(height: 12),
          ...List.generate(10, (idx) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: letterCtrls[idx],
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Захиа #${idx + 1} · ${_openWhenPrompts[idx]}',
                  prefixIcon: const Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildStepFiveReview() {
    final chosen = _chosenItems;
    final letterCount =
        letterCtrls.where((c) => c.text.trim().isNotEmpty).length;

    return ListView(
      key: const ValueKey('step-4'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        const _StepHeader(
          eyebrow: 'АЛХАМ 5 / 5',
          title: 'Таны бэлгийн багц бэлэн',
          subtitle: 'Сонголтуудаа хянаад сагсандаа нэмээрэй.',
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9E1B24), Color(0xFF6B111A)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
                ),
                child: Row(
                  children: [
                    Text(
                      _recipientEmoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$selectedRecipient зориулсан багц',
                            style: const TextStyle(
                              fontFamily: 'serif',
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Төсөв: $selectedBudget',
                            style: const TextStyle(
                              color: AppColors.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatMnt(totalPrice),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Сонгосон сав, баглаа боодол',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.subText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: selectedBox.image.isEmpty
                                ? Container(
                                    color: AppColors.lightPink,
                                    child: const Icon(
                                      Icons.inventory_2_outlined,
                                      color: AppColors.primaryDark,
                                    ),
                                  )
                                : Image.network(
                                    selectedBox.image,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: AppColors.lightPink,
                                      child: const Icon(
                                        Icons.inventory_2_outlined,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            selectedBox.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        Text(
                          formatMnt(selectedBox.price),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Доторх бэлгүүд (${chosen.length})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.subText,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() => currentStep = 2),
                          child: const Text('Өөрчлөх'),
                        ),
                      ],
                    ),
                    if (chosen.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Нэмэлт бэлэг сонгоогүй байна.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.subText,
                          ),
                        ),
                      )
                    else
                      ...chosen.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: AppColors.primaryDark,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                formatMnt(item.price),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (recipientNameCtrl.text.trim().isNotEmpty ||
                        messageCtrl.text.trim().isNotEmpty ||
                        letterCount > 0) ...[
                      const Divider(height: 24),
                      const Text(
                        'Мэндчилгээ & Захиа',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.subText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (recipientNameCtrl.text.trim().isNotEmpty)
                        Text(
                          'Хүлээн авагч: ${recipientNameCtrl.text.trim()}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (messageCtrl.text.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '“${messageCtrl.text.trim()}”',
                            style: const TextStyle(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      if (letterCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '💌 Open When: $letterCount захиа бичигдсэн',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveStudioBanner extends StatelessWidget {
  const _LiveStudioBanner({
    required this.currentStep,
    required this.stepTitles,
    required this.recipientEmoji,
    required this.recipient,
    required this.boxName,
    required this.itemCount,
    required this.totalPrice,
    required this.budgetTarget,
    required this.onTapStep,
  });

  final int currentStep;
  final List<String> stepTitles;
  final String recipientEmoji;
  final String recipient;
  final String boxName;
  final int itemCount;
  final int totalPrice;
  final int budgetTarget;
  final ValueChanged<int> onTapStep;

  @override
  Widget build(BuildContext context) {
    final progress = (totalPrice / budgetTarget).clamp(0.0, 1.0);
    final overBudget = totalPrice > budgetTarget;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(stepTitles.length, (idx) {
              final active = idx == currentStep;
              final done = idx < currentStep;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTapStep(idx),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (idx > 0)
                            Expanded(
                              child: Container(
                                height: 2,
                                color: idx <= currentStep
                                    ? AppColors.primaryDark
                                    : AppColors.border,
                              ),
                            ),
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active || done
                                  ? AppColors.primaryDark
                                  : AppColors.background,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: active || done
                                    ? AppColors.primaryDark
                                    : AppColors.border,
                              ),
                            ),
                            child: done
                                ? const Icon(
                                    Icons.check,
                                    size: 13,
                                    color: Colors.white,
                                  )
                                : Text(
                                    '${idx + 1}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: active
                                          ? Colors.white
                                          : AppColors.subText,
                                    ),
                                  ),
                          ),
                          if (idx < stepTitles.length - 1)
                            Expanded(
                              child: Container(
                                height: 2,
                                color: idx < currentStep
                                    ? AppColors.primaryDark
                                    : AppColors.border,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stepTitles[idx],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              active ? FontWeight.w800 : FontWeight.w600,
                          color:
                              active ? AppColors.primaryDark : AppColors.subText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      '$recipientEmoji $boxName • $itemCount бэлэг',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${formatMnt(totalPrice)} / ${formatMnt(budgetTarget)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: overBudget
                            ? AppColors.primary
                            : AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: AppColors.lightPink,
                    color: overBudget
                        ? AppColors.primary
                        : AppColors.secondary,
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

class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12.5, color: AppColors.subText),
          ),
        ],
      );
}

class _StickySummaryBar extends StatelessWidget {
  const _StickySummaryBar({
    required this.totalPrice,
    required this.itemCount,
    required this.currentStep,
    required this.totalSteps,
    required this.isSaving,
    required this.onBack,
    required this.onNext,
  });

  final int totalPrice;
  final int itemCount;
  final int currentStep;
  final int totalSteps;
  final bool isSaving;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isLast = currentStep == totalSteps - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Хайрцаг + $itemCount бэлэг',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.subText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  formatMnt(totalPrice),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          if (onBack != null) ...[
            OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.text,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Буцах'),
            ),
            const SizedBox(width: 8),
          ],
          FilledButton(
            onPressed: isSaving ? null : onNext,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isLast ? 'Сагслах ✓' : 'Дараах →',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
          ),
        ],
      ),
    );
  }
}
