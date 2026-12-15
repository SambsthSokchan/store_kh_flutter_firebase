import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  superAdmin('super_admin'),
  owner('owner'),
  stockKeeper('stock_keeper'),
  salesStaff('sales_staff');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String? raw) {
    return UserRole.values.firstWhere(
      (r) => r.value == raw,
      orElse: () => UserRole.salesStaff,
    );
  }
}

class AppUserProfile {
  const AppUserProfile({
    required this.uid,
    required this.phone,
    required this.name,
    required this.role,
    this.email,
    this.storeId,
  });

  final String uid;
  final String phone;
  final String name;
  final UserRole role;
  final String? email;
  final String? storeId;

  factory AppUserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUserProfile(
      uid: doc.id,
      phone: (data['phone'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      role: UserRole.fromString(data['role'] as String?),
      email: data['email'] as String?,
      storeId: data['storeId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'phone': phone,
        'name': name,
        'role': role.value,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (storeId != null) 'storeId': storeId,
      };
}

class StoreSettings {
  const StoreSettings({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.businessType = 'មីនីម៉ាត និងគ្រឿងទេស',
    this.exchangeRate = 4100,
    this.khqrUrl,
    this.planStatus = 'trial',
    this.telegramChatId,
    this.storeCode,
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final String businessType;
  final double exchangeRate;
  final String? khqrUrl;
  final String planStatus;
  final String? telegramChatId;
  final String? storeCode;

  factory StoreSettings.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return StoreSettings(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      address: (data['address'] as String?) ?? '',
      businessType: (data['businessType'] as String?) ?? '',
      exchangeRate: ((data['exchangeRate'] as num?) ?? 4100).toDouble(),
      khqrUrl: data['khqrUrl'] as String?,
      planStatus: (data['planStatus'] as String?) ?? 'trial',
      telegramChatId: data['telegramChatId'] as String?,
      storeCode: data['storeCode'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'address': address,
        'businessType': businessType,
        'exchangeRate': exchangeRate,
        if (khqrUrl != null) 'khqrUrl': khqrUrl,
        'planStatus': planStatus,
        if (telegramChatId != null) 'telegramChatId': telegramChatId,
        if (storeCode != null && storeCode!.isNotEmpty) 'storeCode': storeCode,
      };
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.sellPriceUsd,
    required this.costPriceUsd,
    required this.stockQty,
    this.lowStockThreshold = 5,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final double sellPriceUsd;
  final double costPriceUsd;
  final int stockQty;
  final int lowStockThreshold;
  final String? imageUrl;

  factory ProductModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ProductModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      sku: (data['sku'] as String?) ?? '',
      category: (data['category'] as String?) ?? '',
      sellPriceUsd: ((data['sellPriceUsd'] as num?) ?? 0).toDouble(),
      costPriceUsd: ((data['costPriceUsd'] as num?) ?? 0).toDouble(),
      stockQty: (data['stockQty'] as int?) ?? 0,
      lowStockThreshold: (data['lowStockThreshold'] as int?) ?? 5,
      imageUrl: data['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'sku': sku,
        'category': category,
        'sellPriceUsd': sellPriceUsd,
        'costPriceUsd': costPriceUsd,
        'stockQty': stockQty,
        'lowStockThreshold': lowStockThreshold,
        if (imageUrl != null) 'imageUrl': imageUrl,
      };
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.qty,
    required this.unitPriceUsd,
  });

  final String productId;
  final String name;
  final int qty;
  final double unitPriceUsd;

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        productId: (map['productId'] as String?) ?? '',
        name: (map['name'] as String?) ?? '',
        qty: (map['qty'] as int?) ?? 0,
        unitPriceUsd: ((map['unitPriceUsd'] as num?) ?? 0).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'qty': qty,
        'unitPriceUsd': unitPriceUsd,
      };
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.invoiceNumber,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.totalUsd,
    required this.paymentMethod,
    required this.status,
    required this.packingStatus,
    this.slipUrl,
    this.createdAt,
  });

  final String id;
  final String invoiceNumber;
  final String customerName;
  final String customerPhone;
  final List<OrderItem> items;
  final double totalUsd;
  final String paymentMethod; // Cash, KHQR, COD
  final String status; // paid, unpaid, void
  final String packingStatus; // pending, packed
  final String? slipUrl;
  final DateTime? createdAt;

  factory OrderModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawItems = (data['items'] as List<dynamic>?) ?? const [];
    return OrderModel(
      id: doc.id,
      invoiceNumber: (data['invoiceNumber'] as String?) ?? doc.id,
      customerName: (data['customerName'] as String?) ?? '',
      customerPhone: (data['customerPhone'] as String?) ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.fromMap)
          .toList(),
      totalUsd: ((data['totalUsd'] as num?) ?? 0).toDouble(),
      paymentMethod: (data['paymentMethod'] as String?) ?? 'Cash',
      status: (data['status'] as String?) ?? 'unpaid',
      packingStatus: (data['packingStatus'] as String?) ?? 'pending',
      slipUrl: data['slipUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'invoiceNumber': invoiceNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'items': items.map((e) => e.toMap()).toList(),
        'totalUsd': totalUsd,
        'paymentMethod': paymentMethod,
        'status': status,
        'packingStatus': packingStatus,
        if (slipUrl != null) 'slipUrl': slipUrl,
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };
}
