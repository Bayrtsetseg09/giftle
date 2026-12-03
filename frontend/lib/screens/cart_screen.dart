import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../main.dart';
import '../models/gift_models.dart';
import '../services/api_service.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/giftly_wordmark.dart';

class CartScreen extends StatefulWidget {
  final List<CartEntry> items;
  final void Function(int index, int delta) onUpdateQuantity;
  final ValueChanged<int> onRemoveItem;
  final VoidCallback onClearCart;
  final VoidCallback onOpenCatalog;
  final VoidCallback onOpenBuilder;
  final VoidCallback onOrderCompleted;

  const CartScreen({
    super.key,
    required this.items,
    required this.onUpdateQuantity,
    required this.onRemoveItem,
    required this.onClearCart,
    required this.onOpenCatalog,
    required this.onOpenBuilder,
    required this.onOrderCompleted,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  bool isSubmitting = false;

  @override
  void dispose() {
    addressCtrl.dispose();
    phoneCtrl.dispose();
    super.dispose();
  }

  int get grandTotal =>
      widget.items.fold<int>(0, (sum, item) => sum + item.total);

  Future<void> _checkout() async {
    if (widget.items.isEmpty) return;
    if (phoneCtrl.text.trim().isEmpty || addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Хүргэлтийн хаяг болон утасны дугаараа оруулна уу.'),
        ),
      );
      return;
    }

    if (ApiService.currentUser == null) {
      final loggedIn = await showAuthBottomSheet(context);
      if (!loggedIn || !mounted) return;
    }

    setState(() => isSubmitting = true);
    try {
      for (final entry in widget.items) {
        if (entry.giftBoxId == null && entry.customDraft != null) {
          final draft = entry.customDraft!;
          final savedId = await ApiService.createGiftBox(
            recipient: draft.recipient,
            budget: draft.budget,
            boxId: draft.boxId,
            itemIds: draft.itemIds,
            greetingMessage: draft.greetingMessage,
            openWhenNotes: draft.openWhenNotes,
          );
          if (savedId != null) entry.giftBoxId = '$savedId';
        }
      }

      await ApiService.createOrder(
        phone: phoneCtrl.text.trim(),
        address: addressCtrl.text.trim(),
        items: widget.items,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Захиалгыг илгээж чадсангүй: $error'),
          ),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }

    widget.onClearCart();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/animations/gift_open.json',
              width: 130,
              height: 118,
              repeat: false,
            ),
            const Text(
              'Захиалга бүртгэгдлээ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Таны бэлгийн захиалга амжилттай бүртгэгдлээ.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.subText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onOrderCompleted();
            },
            child: const Text('Захиалга харах'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const GiftlyAppBarTitle(title: 'Миний сагс'),
        backgroundColor: AppColors.background,
        actions: [
          if (widget.items.isNotEmpty)
            TextButton(
              onPressed: widget.onClearCart,
              child: const Text('Цэвэрлэх'),
            ),
        ],
      ),
      body: widget.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: const BoxDecoration(
                        color: AppColors.lightPink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 36,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Сагс одоогоор хоосон байна',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Бэлэн багцаас сонгох эсвэл өөрийнхөөрөө бэлгийн хайрцаг угсраарай.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.subText),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: widget.onOpenCatalog,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryDark,
                            side: const BorderSide(color: AppColors.primaryDark),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          child: const Text('Дэлгүүр үзэх'),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: widget.onOpenBuilder,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          child: const Text('Бэлэг бэлдэх'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    children: [
                      ...List.generate(widget.items.length, (idx) {
                        final entry = widget.items[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    width: 68,
                                    height: 68,
                                    child: entry.image.isEmpty
                                        ? Container(
                                            color: AppColors.lightPink,
                                            child: const Icon(
                                              Icons.card_giftcard_rounded,
                                              color: AppColors.primaryDark,
                                            ),
                                          )
                                        : Image.network(
                                            entry.image,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Container(
                                              color: AppColors.lightPink,
                                              child: const Icon(
                                                Icons.card_giftcard_rounded,
                                                color: AppColors.primaryDark,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              entry.title,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13.5,
                                                color: AppColors.text,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                widget.onRemoveItem(idx),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 19,
                                              color: AppColors.subText,
                                            ),
                                            visualDensity: VisualDensity.compact,
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        entry.subtitle,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.subText,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            formatMnt(entry.total),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 14.5,
                                              color: AppColors.primaryDark,
                                            ),
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.background,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: AppColors.border,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                InkWell(
                                                  onTap: () =>
                                                      widget.onUpdateQuantity(
                                                    idx,
                                                    -1,
                                                  ),
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(6),
                                                    child: Icon(
                                                      Icons.remove,
                                                      size: 15,
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                  ),
                                                  child: Text(
                                                    '${entry.quantity}',
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w800,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: () =>
                                                      widget.onUpdateQuantity(
                                                    idx,
                                                    1,
                                                  ),
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(6),
                                                    child: Icon(
                                                      Icons.add,
                                                      size: 15,
                                                    ),
                                                  ),
                                                ),
                                              ],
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
                      }),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Хүргэлтийн мэдээлэл',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Утасны дугаар',
                                  prefixIcon: Icon(Icons.phone_outlined),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: addressCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Хүргэлтийн дэлгэрэнгүй хаяг',
                                  prefixIcon: Icon(Icons.location_on_outlined),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Нийт төлөх дүн',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.subText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              formatMnt(grandTotal),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: isSubmitting ? null : _checkout,
                        icon: isSubmitting
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline, size: 19),
                        label: Text(
                          isSubmitting ? 'Илгээж байна...' : 'Захиалах',
                          style: const TextStyle(fontWeight: FontWeight.w800),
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
