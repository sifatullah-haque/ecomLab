import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order.dart';
import '../models/product.dart';

class OrderProvider with ChangeNotifier {
  final List<Order> _orders = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  bool _settingsInitialized = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  OrderProvider() {
    // Delay initialization to ensure Firebase is fully ready
    Future.delayed(const Duration(milliseconds: 500), () {
      _initializeFirestore();
      _loadOrders();
    });
  }

  void _initializeFirestore() {
    if (!_settingsInitialized) {
      try {
        _firestore.settings = const Settings(
          persistenceEnabled: true,
          cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        );
        _settingsInitialized = true;
        debugPrint('Firestore settings initialized');
      } catch (e) {
        // Settings can only be set once, ignore if already set
        debugPrint('Firestore settings note: $e');
        _settingsInitialized = true;
      }
    }
  }

  Future<void> _testFirestoreConnection() async {
    try {
      // Simple test to verify Firestore is accessible
      await _firestore.collection('_test').limit(1).get();
      debugPrint('Firestore connection test successful');
    } catch (e) {
      debugPrint('Firestore connection test failed: $e');
      // Don't throw, just log - the actual query will show the real error
    }
  }

  Future<void> _loadOrders() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _orders.clear();
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _initializeFirestore();

      // Test Firestore connection first
      await _testFirestoreConnection();

      // First try with orderBy, if it fails due to missing index, try without
      List<QueryDocumentSnapshot> docs;
      try {
        final querySnapshot = await _firestore
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .orderBy('orderDate', descending: true)
            .get(const GetOptions(source: Source.serverAndCache));
        docs = querySnapshot.docs;
      } catch (e) {
        // If orderBy fails (missing index), try without orderBy and sort manually
        debugPrint('OrderBy failed, trying without: $e');
        final querySnapshot = await _firestore
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .get(const GetOptions(source: Source.serverAndCache));
        docs = querySnapshot.docs.toList();
        // Sort manually by orderDate descending
        docs.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>?;
          final bData = b.data() as Map<String, dynamic>?;
          final aDate =
              (aData?['orderDate'] as Timestamp?)?.toDate() ?? DateTime(1970);
          final bDate =
              (bData?['orderDate'] as Timestamp?)?.toDate() ?? DateTime(1970);
          return bDate.compareTo(aDate);
        });
      }

      _orders.clear();
      _orders.addAll(
        docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return Order.fromJson(data);
        }),
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading orders: $e');
      // Try to load from cache if server fails
      try {
        final querySnapshot = await _firestore
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .get(const GetOptions(source: Source.cache));

        final cacheDocs = querySnapshot.docs;
        // Sort manually by orderDate descending
        cacheDocs.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>?;
          final bData = b.data() as Map<String, dynamic>?;
          final aDate =
              (aData?['orderDate'] as Timestamp?)?.toDate() ?? DateTime(1970);
          final bDate =
              (bData?['orderDate'] as Timestamp?)?.toDate() ?? DateTime(1970);
          return bDate.compareTo(aDate);
        });

        _orders.clear();
        _orders.addAll(
          cacheDocs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id;
            return Order.fromJson(data);
          }),
        );
      } catch (cacheError) {
        debugPrint('Error loading from cache: $cacheError');
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addOrder(List<Product> products, double totalAmount) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    final orderId = DateTime.now().millisecondsSinceEpoch.toString();
    final order = Order(
      id: orderId,
      userId: user.uid,
      products: products,
      totalAmount: totalAmount,
      orderDate: DateTime.now(),
      status: 'Pending',
    );

    try {
      _initializeFirestore();

      // Add to local state first for immediate UI update
      _orders.insert(0, order);
      notifyListeners();

      // Then save to Firestore
      await _firestore.collection('orders').doc(orderId).set({
        'id': orderId,
        'userId': user.uid,
        'products': products.map((p) => p.toJson()).toList(),
        'totalAmount': totalAmount,
        'orderDate': Timestamp.fromDate(order.orderDate),
        'status': 'Pending',
      }, SetOptions(merge: false));
    } catch (e) {
      debugPrint('Error saving order: $e');
      // Remove from local state if save failed
      _orders.removeAt(0);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': status,
      });

      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index >= 0) {
        _orders[index] = Order(
          id: _orders[index].id,
          userId: _orders[index].userId,
          products: _orders[index].products,
          totalAmount: _orders[index].totalAmount,
          orderDate: _orders[index].orderDate,
          status: status,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating order status: $e');
      rethrow;
    }
  }

  void refreshOrders() {
    _loadOrders();
  }
}
