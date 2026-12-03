class GiftProduct {
  final String id;
  final String name;
  final String category;
  final String description;
  final int price;
  final String image;
  final bool isBox;
  final bool isGiftItem;
  final bool isMonita;
  final String? recipient;
  final String? occasion;
  final String? budgetRange;
  final int stock;

  const GiftProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    this.description = '',
    this.isBox = false,
    this.isGiftItem = true,
    this.isMonita = false,
    this.recipient,
    this.occasion,
    this.budgetRange,
    this.stock = 10,
  });

  factory GiftProduct.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final rawStock = json['stock'];
    return GiftProduct(
      id: '${json['id']}',
      name: json['name'] as String? ?? 'Бэлгийн бүтээгдэхүүн',
      category: json['category_name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: rawPrice is num
          ? rawPrice.round()
          : int.tryParse('$rawPrice') ?? 0,
      image: json['image_url'] as String? ?? '',
      isBox: json['is_box'] as bool? ?? false,
      isGiftItem: json['is_gift_item'] as bool? ?? true,
      isMonita: json['is_monita'] as bool? ?? false,
      recipient: json['recipient'] as String?,
      occasion: json['occasion_name'] as String?,
      budgetRange: json['budget_range_name'] as String?,
      stock: rawStock is num ? rawStock.toInt() : int.tryParse('$rawStock') ?? 10,
    );
  }
}

class CustomGiftDraft {
  final String recipient;
  final String budget;
  final String boxId;
  final List<String> itemIds;
  final String greetingMessage;
  final List<String> openWhenNotes;

  const CustomGiftDraft({
    required this.recipient,
    required this.budget,
    required this.boxId,
    required this.itemIds,
    required this.greetingMessage,
    required this.openWhenNotes,
  });
}

class CartEntry {
  final String title;
  final String subtitle;
  final int price;
  final String image;
  final String? productId;
  String? giftBoxId;
  final CustomGiftDraft? customDraft;
  int quantity;

  CartEntry({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.image,
    this.productId,
    this.giftBoxId,
    this.customDraft,
    this.quantity = 1,
  });

  int get total => price * quantity;
}

class CatalogFilter {
  final String? search;
  final String? category;
  final String? recipient;
  final String? type;
  final int? minPrice;
  final int? maxPrice;
  final String? budgetLabel;
  final int version;

  const CatalogFilter({
    this.search,
    this.category,
    this.recipient,
    this.type,
    this.minPrice,
    this.maxPrice,
    this.budgetLabel,
    this.version = 0,
  });

  CatalogFilter copyWith({
    String? search,
    String? category,
    String? recipient,
    String? type,
    int? minPrice,
    int? maxPrice,
    String? budgetLabel,
    bool clearCategory = false,
    bool clearRecipient = false,
    bool clearType = false,
    bool clearBudget = false,
    bool clearSearch = false,
  }) {
    return CatalogFilter(
      search: clearSearch ? null : (search ?? this.search),
      category: clearCategory ? null : (category ?? this.category),
      recipient: clearRecipient ? null : (recipient ?? this.recipient),
      type: clearType ? null : (type ?? this.type),
      minPrice: clearBudget ? null : (minPrice ?? this.minPrice),
      maxPrice: clearBudget ? null : (maxPrice ?? this.maxPrice),
      budgetLabel: clearBudget ? null : (budgetLabel ?? this.budgetLabel),
      version: version + 1,
    );
  }
}

String formatMnt(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(str[i]);
  }
  return '${buffer.toString()} ₮';
}
