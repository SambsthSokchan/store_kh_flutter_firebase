import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_models.dart';

/// Multi-store Firestore repositories scoped by `storeId`.
class StoreRepository {
  StoreRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _storeDoc(String storeId) =>
      _db.collection('stores').doc(storeId);

  Stream<StoreSettings?> watchStore(String storeId) {
    return _storeDoc(storeId)
        .snapshots()
        .map((doc) => doc.exists ? StoreSettings.fromDoc(doc) : null);
  }

  Future<void> saveStoreSettings(StoreSettings settings) {
    return _storeDoc(settings.id)
        .set(settings.toMap(), SetOptions(merge: true));
  }
}

class ProductRepository {
  ProductRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _products(String storeId) =>
      _db.collection('stores').doc(storeId).collection('products');

  Stream<List<ProductModel>> watchProducts(String storeId) {
    return _products(storeId)
        .snapshots()
        .map((snap) => snap.docs.map(ProductModel.fromDoc).toList());
  }

  Future<void> upsertProduct(String storeId, ProductModel product) {
    return _products(storeId)
        .doc(product.id)
        .set(product.toMap(), SetOptions(merge: true));
  }

  /// Atomically adjusts stock and appends an immutable `stock_ledger` entry.
  Future<void> adjustStock({
    required String storeId,
    required String productId,
    required int deltaQty,
    required String movementType,
    required String actorRole,
    String? note,
  }) async {
    final productRef = _products(storeId).doc(productId);
    final ledgerRef = productRef.collection('stock_ledger').doc();

    await _db.runTransaction((tx) async {
      final snap = await tx.get(productRef);
      final current = (snap.data()?['stockQty'] as int?) ?? 0;
      tx.update(productRef, {'stockQty': current + deltaQty});
      tx.set(ledgerRef, {
        'deltaQty': deltaQty,
        'movementType': movementType,
        'actorRole': actorRole,
        if (note != null && note.isNotEmpty) 'note': note,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}

class OrderRepository {
  OrderRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _orders(String storeId) =>
      _db.collection('stores').doc(storeId).collection('orders');

  Stream<List<OrderModel>> watchOrders(String storeId) {
    return _orders(storeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(OrderModel.fromDoc).toList());
  }

  Future<void> createOrder(String storeId, OrderModel order) {
    return _orders(storeId).doc(order.id).set(order.toMap());
  }

  Future<void> updatePaymentStatus(
    String storeId,
    String orderId,
    String status,
  ) {
    return _orders(storeId).doc(orderId).update({'status': status});
  }

  Future<void> updatePackingStatus(
    String storeId,
    String orderId,
    String packingStatus,
  ) {
    return _orders(storeId)
        .doc(orderId)
        .update({'packingStatus': packingStatus});
  }
}

class CustomerRepository {
  CustomerRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _customers(String storeId) =>
      _db.collection('stores').doc(storeId).collection('customers');

  Future<void> upsertCustomer({
    required String storeId,
    required String customerId,
    required String name,
    required String phone,
    String? address,
    double unpaidCodUsd = 0,
  }) {
    return _customers(storeId).doc(customerId).set({
      'name': name,
      'phone': phone,
      'address': ?address,
      'unpaidCodUsd': unpaidCodUsd,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCustomers(String storeId) {
    return _customers(storeId).snapshots();
  }
}

class OperationsRepository {
  OperationsRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<void> submitStockAudit({
    required String storeId,
    required int totalSkus,
    required int matchedSkus,
    required int discrepantSkus,
    String? note,
  }) {
    return _db.collection('stores').doc(storeId).collection('audits').add({
      'totalSkus': totalSkus,
      'matchedSkus': matchedSkus,
      'discrepantSkus': discrepantSkus,
      if (note != null && note.isNotEmpty) 'note': note,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> submitShiftHandover({
    required String storeId,
    required String staffUid,
    required double cashUsd,
    required double khqrUsd,
    required double codUsd,
    String? note,
  }) {
    return _db
        .collection('stores')
        .doc(storeId)
        .collection('shift_handovers')
        .add({
          'staffUid': staffUid,
          'cashUsd': cashUsd,
          'khqrUsd': khqrUsd,
          'codUsd': codUsd,
          if (note != null && note.isNotEmpty) 'note': note,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }
}

class SuperAdminRepository {
  SuperAdminRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<StoreSettings>> watchAllStores() {
    return _db.collection('stores').snapshots().map(
          (snap) => snap.docs.map(StoreSettings.fromDoc).toList(),
        );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUpgradeRequests() {
    return _db.collection('upgrade_requests').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchPromos() {
    return _db.collection('promos').snapshots();
  }

  Future<void> updateStorePlanStatus({
    required String storeId,
    required String planStatus,
  }) {
    return _db.collection('stores').doc(storeId).update({
      'planStatus': planStatus,
    });
  }

  Future<void> sendAnnouncement(String message) {
    return _db.collection('announcements').add({
      'message': message.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createPromo({
    required String code,
    required String discountType,
    required num value,
    required String plan,
    required int maxUses,
    required DateTime expiresAt,
  }) {
    return _db.collection('promos').doc(code).set({
      'code': code,
      'discountType': discountType,
      'value': value,
      'plan': plan,
      'maxUses': maxUses,
      'usedCount': 0,
      'active': true,
      'expiresAt': Timestamp.fromDate(expiresAt),
    });
  }

  Future<void> reviewUpgradeRequest({
    required String reqId,
    required String storeId,
    required bool approve,
    required String plan,
    String? rejectReason,
  }) async {
    final batch = _db.batch();
    final reqRef = _db.collection('upgrade_requests').doc(reqId);
    batch.update(reqRef, {
      'status': approve ? 'approved' : 'rejected',
      'rejectReason': ?rejectReason,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
    if (approve) {
      batch.update(_db.collection('stores').doc(storeId), {'planStatus': plan});
    }
    await batch.commit();
  }
}
