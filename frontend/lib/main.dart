import 'package:flutter/material.dart';

import 'models/gift_models.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/gift_builder_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'services/api_service.dart';
import 'widgets/auth_sheet.dart';

void main() => runApp(const GiftlyApp());

class AppColors {
  static const Color primary = Color(0xFFB52B35);
  static const Color primaryDark = Color(0xFF941D27);
  static const Color burgundy = Color(0xFF6B111A);
  static const Color secondary = Color(0xFFF1C65B);
  static const Color goldSoft = Color(0xFFFFF6E5);
  static const Color background = Color(0xFFFFF8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color lightPink = Color(0xFFFCE9E6);
  static const Color blush = Color(0xFFFFF1EC);
  static const Color text = Color(0xFF3C171B);
  static const Color subText = Color(0xFF8D7472);
  static const Color border = Color(0xFFF0E2DE);

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF3C171B).withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}

class GiftlyApp extends StatelessWidget {
  const GiftlyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Giftly — Зөвхөн түүнд',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primaryDark,
            secondary: AppColors.secondary,
            surface: AppColors.surface,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.text,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            centerTitle: false,
            titleTextStyle: TextStyle(
              fontFamily: 'serif',
              color: AppColors.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          cardTheme: CardThemeData(
            color: AppColors.surface,
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            hintStyle: const TextStyle(color: AppColors.subText, fontSize: 13),
            labelStyle: const TextStyle(color: AppColors.subText),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.lightPink,
            elevation: 8,
            height: 68,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final active = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 11,
                color: active ? AppColors.primaryDark : AppColors.subText,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              );
            }),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        home: const GiftlyShell(),
      );
}

class GiftlyShell extends StatefulWidget {
  const GiftlyShell({super.key});
  @override
  State<GiftlyShell> createState() => _GiftlyShellState();
}

class _GiftlyShellState extends State<GiftlyShell> {
  int selectedIndex = 0;
  String? builderRecipient;
  String? builderBudget;
  bool builderOpenTenLetters = false;
  int builderSession = 0;

  CatalogFilter catalogFilter = const CatalogFilter();
  final List<CartEntry> cart = [];
  final Map<String, GiftProduct> favorites = {};

  Future<bool> _ensureAuthenticated({
    required String title,
    required String subtitle,
  }) async {
    if (ApiService.currentUser != null) return true;
    final ok = await showAuthBottomSheet(
      context,
      title: title,
      subtitle: subtitle,
    );
    if (ok && mounted) {
      setState(() {});
    }
    return ok && ApiService.currentUser != null;
  }

  void _toggleFavorite(GiftProduct product) {
    setState(() {
      if (favorites.containsKey(product.id)) {
        favorites.remove(product.id);
      } else {
        favorites[product.id] = product;
      }
    });
  }

  Future<void> _addToCart(GiftProduct product, {int quantity = 1}) async {
    final authed = await _ensureAuthenticated(
      title: 'Сагсанд нэмэхийн тулд нэвтэрнэ үү',
      subtitle: 'Нэвтэрсний дараа таалагдсан бэлгээ шууд сагслаж захиалах боломжтой.',
    );
    if (!authed || !mounted) return;

    final index = cart.indexWhere(
      (e) =>
          e.productId == product.id &&
          e.giftBoxId == null &&
          e.customDraft == null,
    );
    setState(() {
      if (index >= 0) {
        cart[index].quantity += quantity;
      } else {
        cart.add(
          CartEntry(
            title: product.name,
            subtitle: product.category.isEmpty ? 'Бэлэг' : product.category,
            price: product.price,
            image: product.image,
            productId: product.id,
            quantity: quantity,
          ),
        );
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} сагсанд нэмэгдлээ'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Сагс үзэх',
          textColor: AppColors.secondary,
          onPressed: () => setState(() => selectedIndex = 3),
        ),
      ),
    );
  }

  void _addBundleToCart(CartEntry entry) {
    setState(() {
      cart.add(entry);
      selectedIndex = 3;
    });
  }

  void _updateCartQuantity(int index, int delta) {
    setState(() {
      final next = cart[index].quantity + delta;
      if (next <= 0) {
        cart.removeAt(index);
      } else {
        cart[index].quantity = next;
      }
    });
  }

  void _removeCartItem(int index) {
    setState(() => cart.removeAt(index));
  }

  void _clearCart() => setState(() => cart.clear());

  void _openCatalogWith(CatalogFilter filter) {
    setState(() {
      catalogFilter = filter.copyWith();
      selectedIndex = 1;
    });
  }

  Future<void> _openBuilder({
    String? recipient,
    String? budget,
    bool openTenLetters = false,
  }) async {
    final authed = await _ensureAuthenticated(
      title: 'Бэлгээ угсрахын тулд нэвтэрнэ үү',
      subtitle: 'Өөрийнхөөрөө бэлгийн багц бүрдүүлж хадгалахын тулд нэвтэрнэ үү.',
    );
    if (!authed || !mounted) return;

    setState(() {
      builderRecipient = recipient;
      builderBudget = budget;
      builderOpenTenLetters = openTenLetters;
      builderSession++;
      selectedIndex = 2;
    });
  }

  Future<void> _openCart() async {
    final authed = await _ensureAuthenticated(
      title: 'Миний сагс руу орох',
      subtitle: 'Сагс болон захиалгаа харахын тулд Giftly-д нэвтэрнэ үү.',
    );
    if (!authed || !mounted) return;
    setState(() => selectedIndex = 3);
  }

  Future<void> _selectDestination(int index) async {
    if (index == 2) {
      await _openBuilder();
      return;
    }
    if (index == 3) {
      await _openCart();
      return;
    }
    setState(() => selectedIndex = index);
  }

  void _handleAuthChanged() {
    setState(() {
      if (ApiService.currentUser == null) {
        cart.clear();
        if (selectedIndex == 2 || selectedIndex == 3) {
          selectedIndex = 0;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalCartQty = cart.fold<int>(0, (s, e) => s + e.quantity);

    final pages = <Widget>[
      HomeScreen(
        favoriteIds: favorites.keys.toSet(),
        cartCount: totalCartQty,
        onToggleFavorite: _toggleFavorite,
        onAddToCart: (p, [qty = 1]) => _addToCart(p, quantity: qty),
        onOpenCatalog: ([filter]) =>
            _openCatalogWith(filter ?? const CatalogFilter()),
        onOpenBuilder: ({
          String? recipient,
          String? budget,
          bool openTenLetters = false,
        }) =>
            _openBuilder(
          recipient: recipient,
          budget: budget,
          openTenLetters: openTenLetters,
        ),
        onOpenCart: _openCart,
      ),
      CatalogScreen(
        filter: catalogFilter,
        favoriteIds: favorites.keys.toSet(),
        onToggleFavorite: _toggleFavorite,
        onAddToCart: (p, [qty = 1]) => _addToCart(p, quantity: qty),
        onOpenBuilder: () => _openBuilder(),
      ),
      GiftBuilderHost(
        key: ValueKey('${builderSession}_${ApiService.currentUser?.username ?? "guest"}'),
        initialRecipient: builderRecipient,
        initialBudget: builderBudget,
        openTenLettersMode: builderOpenTenLetters,
        onAddBundleToCart: _addBundleToCart,
        onRequireLogin: () => _ensureAuthenticated(
          title: 'Бэлгээ угсрахын тулд нэвтэрнэ үү',
          subtitle: 'Нэвтэрсний дараа бэлгийн багцаа угсарч сагслах боломжтой.',
        ),
      ),
      CartScreen(
        items: cart,
        onUpdateQuantity: _updateCartQuantity,
        onRemoveItem: _removeCartItem,
        onClearCart: _clearCart,
        onOpenCatalog: () => setState(() => selectedIndex = 1),
        onOpenBuilder: () => _openBuilder(),
        onOrderCompleted: () => setState(() => selectedIndex = 4),
      ),
      ProfileScreen(
        favorites: favorites.values.toList(),
        onToggleFavorite: _toggleFavorite,
        onAddToCart: (p, [qty = 1]) => _addToCart(p, quantity: qty),
        onAuthChanged: _handleAuthChanged,
      ),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryDark),
        label: 'Нүүр',
      ),
      const NavigationDestination(
        icon: Icon(Icons.storefront_outlined),
        selectedIcon: Icon(Icons.storefront_rounded, color: AppColors.primaryDark),
        label: 'Дэлгүүр',
      ),
      const NavigationDestination(
        icon: Icon(Icons.auto_awesome_outlined),
        selectedIcon: Icon(Icons.auto_awesome_rounded, color: AppColors.primaryDark),
        label: 'Бэлдэх',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: totalCartQty > 0,
          backgroundColor: AppColors.primaryDark,
          label: Text('$totalCartQty'),
          child: const Icon(Icons.shopping_bag_outlined),
        ),
        selectedIcon: Badge(
          isLabelVisible: totalCartQty > 0,
          backgroundColor: AppColors.primaryDark,
          label: Text('$totalCartQty'),
          child: const Icon(Icons.shopping_bag_rounded, color: AppColors.primaryDark),
        ),
        label: 'Сагс',
      ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline_rounded),
        selectedIcon: const Icon(Icons.person_rounded, color: AppColors.primaryDark),
        label: ApiService.currentUser == null
            ? 'Миний'
            : ApiService.currentUser!.username,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: _selectDestination,
        destinations: destinations,
      ),
    );
  }
}

class GiftBuilderHost extends StatefulWidget {
  const GiftBuilderHost({
    super.key,
    required this.onAddBundleToCart,
    required this.onRequireLogin,
    this.initialRecipient,
    this.initialBudget,
    this.openTenLettersMode = false,
  });

  final void Function(CartEntry) onAddBundleToCart;
  final Future<bool> Function() onRequireLogin;
  final String? initialRecipient;
  final String? initialBudget;
  final bool openTenLettersMode;

  @override
  State<GiftBuilderHost> createState() => _GiftBuilderHostState();
}

class _GiftBuilderHostState extends State<GiftBuilderHost> {
  Future<List<List<GiftProduct>>>? future;

  @override
  void initState() {
    super.initState();
    if (ApiService.currentUser != null) {
      future = _load();
    }
  }

  Future<List<List<GiftProduct>>> _load() async {
    return Future.wait([
      ApiService.getProducts(type: 'box'),
      ApiService.getProducts(type: 'item'),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (ApiService.currentUser == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: AppColors.lightPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 32,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Бэлэг угсрах хэсэг',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Өөрийнхөөрөө бэлэг бэлдэж сагслахын тулд Giftly-д нэвтэрнэ үү.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.subText),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () async {
                      final ok = await widget.onRequireLogin();
                      if (ok && mounted) {
                        setState(() => future = _load());
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: const Text(
                      'Нэвтрэх / Бүртгүүлэх',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return FutureBuilder<List<List<GiftProduct>>>(
      future: future ??= _load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Бэлэг бэлдэх')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 44,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Бүтээгдэхүүн ачаалж чадсангүй. Серверээ асаагаад дахин оролдоорой.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => setState(() => future = _load()),
                      child: const Text('Дахин ачаалах'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final boxes = snapshot.data![0];
        final items = snapshot.data![1];
        if (boxes.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Бэлэг бэлдэх')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Бэлгийн хайрцаг одоогоор алга байна. Админ хэсгээс “Хайрцаг” төрлийн бүтээгдэхүүн нэмнэ үү.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return GiftBuilderScreen(
          boxes: boxes,
          giftItems: items,
          initialRecipient: widget.initialRecipient,
          initialBudget: widget.initialBudget,
          openTenLettersMode: widget.openTenLettersMode,
          onAddBundleToCart: widget.onAddBundleToCart,
        );
      },
    );
  }
}
