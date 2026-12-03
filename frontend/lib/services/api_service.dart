import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/gift_models.dart';

class ApiService {
  static String? authToken;
  static AuthResult? currentUser;

  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static Future<List<dynamic>> _getList(
    String path, [
    Map<String, String>? query,
  ]) async {
    final uri = Uri.parse('$baseUrl/$path/').replace(queryParameters: query);
    final response = await http
        .get(
          uri,
          headers: {if (authToken != null) 'Authorization': 'Token $authToken'},
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw ApiException('Сервер ${response.statusCode} алдаа буцаалаа.');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['results'] is List)
      return decoded['results'] as List;
    throw const ApiException('Серверээс ирсэн өгөгдлийн формат буруу байна.');
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/$path/'),
          headers: {
            'Content-Type': 'application/json',
            if (authToken != null) 'Authorization': 'Token $authToken',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'Хадгалж чадсангүй (${response.statusCode}): ${utf8.decode(response.bodyBytes)}',
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  static Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final result = await _post('auth/register', {
      'username': username,
      'email': email,
      'password': password,
    });
    final auth = AuthResult.fromJson(result);
    authToken = auth.token;
    currentUser = auth;
    return auth;
  }

  static Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final result = await _post('auth/login', {
      'username': username,
      'password': password,
    });
    final auth = AuthResult.fromJson(result);
    authToken = auth.token;
    currentUser = auth;
    return auth;
  }

  static Future<void> logout() async {
    final token = authToken;
    try {
      if (token != null) {
        await http
            .post(
              Uri.parse('$baseUrl/auth/logout/'),
              headers: {'Authorization': 'Token $token'},
            )
            .timeout(const Duration(seconds: 12));
      }
    } finally {
      authToken = null;
      currentUser = null;
    }
  }

  static Future<List<GiftProduct>> getProducts({
    String? search,
    String? name,
    String? category,
    String? recipient,
    String? type,
    String? occasion,
    String? budgetRange,
    bool? monita,
    int? minPrice,
    int? maxPrice,
  }) async {
    final query = <String, String>{
      if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      if (name?.trim().isNotEmpty ?? false) 'name': name!.trim(),
      if (category?.isNotEmpty ?? false) 'category': category!,
      if (recipient?.isNotEmpty ?? false) 'recipient': recipient!,
      if (type?.isNotEmpty ?? false) 'type': type!,
      if (occasion?.isNotEmpty ?? false) 'occasion': occasion!,
      if (budgetRange?.isNotEmpty ?? false) 'budget_range': budgetRange!,
      if (monita == true) 'monita': 'true',
      if (minPrice != null) 'min_price': '$minPrice',
      if (maxPrice != null) 'max_price': '$maxPrice',
    };
    final rows = await _getList('products', query.isEmpty ? null : query);
    return rows
        .map(
          (row) => GiftProduct.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  static Future<List<LookupItem>> getCategories() async =>
      _getList('categories').then(
        (rows) => rows
            .map(
              (row) =>
                  LookupItem.fromJson(Map<String, dynamic>.from(row as Map)),
            )
            .toList(),
      );

  static Future<List<LookupItem>> getOccasions() async =>
      _getList('occasions').then(
        (rows) => rows
            .map(
              (row) =>
                  LookupItem.fromJson(Map<String, dynamic>.from(row as Map)),
            )
            .toList(),
      );

  static Future<List<BudgetItem>> getBudgets() async =>
      _getList('budgets').then(
        (rows) => rows
            .map(
              (row) =>
                  BudgetItem.fromJson(Map<String, dynamic>.from(row as Map)),
            )
            .toList(),
      );

  static Future<List<OrderRecord>> getOrders() async => _getList('orders').then(
    (rows) => rows
        .map(
          (row) => OrderRecord.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList(),
  );

  static Future<List<GiftBoxRecord>> getGiftBoxes() async =>
      _getList('giftboxes').then(
        (rows) => rows
            .map(
              (row) =>
                  GiftBoxRecord.fromJson(Map<String, dynamic>.from(row as Map)),
            )
            .toList(),
      );

  static Future<int?> createGiftBox({
    required String recipient,
    required String budget,
    required String boxId,
    required List<String> itemIds,
    required String greetingMessage,
    required List<String> openWhenNotes,
  }) async {
    final result = await _post('giftboxes', {
      'recipient': recipient,
      'budget': budget,
      'box': int.tryParse(boxId),
      'items': itemIds.map(int.tryParse).whereType<int>().toList(),
      'greeting_message': greetingMessage,
      'open_when_notes': openWhenNotes,
    });
    return result['id'] as int?;
  }

  static Future<bool> createOrder({
    required String phone,
    required String address,
    required List<CartEntry> items,
  }) async {
    await _post('orders', {
      'phone': phone,
      'address': address,
      'items': items
          .map(
            (item) => {
              'product': int.tryParse(item.productId ?? ''),
              'gift_box': int.tryParse(item.giftBoxId ?? ''),
              'title': item.title,
              'unit_price': item.price,
              'quantity': item.quantity,
            },
          )
          .toList(),
    });
    return true;
  }
}

class LookupItem {
  const LookupItem({
    required this.id,
    required this.name,
    this.slug = '',
    this.productCount = 0,
  });
  final int id;
  final String name;
  final String slug;
  final int productCount;
  factory LookupItem.fromJson(Map<String, dynamic> json) => LookupItem(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
    productCount: json['product_count'] as int? ?? 0,
  );
}

class AuthResult {
  const AuthResult({
    required this.token,
    required this.username,
    required this.email,
  });
  final String token;
  final String username;
  final String email;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final user = Map<String, dynamic>.from(json['user'] as Map);
    return AuthResult(
      token: json['token'] as String,
      username: user['username'] as String? ?? '',
      email: user['email'] as String? ?? '',
    );
  }
}

class BudgetItem {
  const BudgetItem({
    required this.id,
    required this.name,
    required this.minPrice,
    this.maxPrice,
  });
  final int id;
  final String name;
  final int minPrice;
  final int? maxPrice;
  factory BudgetItem.fromJson(Map<String, dynamic> json) => BudgetItem(
    id: json['id'] as int,
    name: json['name'] as String,
    minPrice: json['min_price'] as int? ?? 0,
    maxPrice: json['max_price'] as int?,
  );
}

class OrderRecord {
  const OrderRecord({
    required this.id,
    required this.phone,
    required this.address,
    required this.total,
    required this.status,
    required this.itemCount,
  });
  final int id;
  final String phone;
  final String address;
  final int total;
  final String status;
  final int itemCount;
  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List? ?? const []);
    return OrderRecord(
      id: json['id'] as int,
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      total: json['total_amount'] as int? ?? 0,
      status: json['status'] as String? ?? '',
      itemCount: items.fold<int>(
        0,
        (sum, row) => sum + ((row['quantity'] as int?) ?? 0),
      ),
    );
  }
}

class GiftBoxRecord {
  const GiftBoxRecord({
    required this.id,
    required this.recipient,
    required this.budget,
    required this.totalPrice,
    required this.createdAt,
  });
  final int id;
  final String recipient;
  final String budget;
  final int totalPrice;
  final String createdAt;
  factory GiftBoxRecord.fromJson(Map<String, dynamic> json) => GiftBoxRecord(
    id: json['id'] as int,
    recipient: json['recipient'] as String? ?? '',
    budget: json['budget'] as String? ?? '',
    totalPrice: json['total_price'] as int? ?? 0,
    createdAt: json['created_at'] as String? ?? '',
  );
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
