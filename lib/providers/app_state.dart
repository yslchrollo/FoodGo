import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart' show Firebase, FirebaseApp;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/vendor_model.dart';
import '../services/firebase_service.dart';
import '../services/seed_data.dart';

class AppState extends ChangeNotifier {
  AppUser? _currentUser;
  final List<AppUser> _users = List.from(SeedData.users);
  final List<Vendor> _vendors = List.from(SeedData.vendors);
  final List<FoodProduct> _products = List.from(SeedData.products);
  final List<FoodOrder> _orders = List.from(SeedData.orders);
  final List<CartItem> _cart = [];

  bool _isLoading = false;
  String? _errorMessage;

  StreamSubscription? _vendorsSub;
  StreamSubscription? _productsSub;
  StreamSubscription? _ordersSub;
  StreamSubscription? _usersSub;

  AppUser? get currentUser => _currentUser;
  List<AppUser> get users => List.unmodifiable(_users);
  List<Vendor> get vendors => List.unmodifiable(_vendors);
  List<Vendor> get activeVendors =>
      List.unmodifiable(_vendors.where((v) => v.isActive));
  List<FoodProduct> get products => List.unmodifiable(_products);
  List<FoodProduct> get activeProducts {
    final activeIds = _vendors.where((v) => v.isActive).map((v) => v.id).toSet();
    return List.unmodifiable(
      _products.where((p) => activeIds.contains(p.vendorId)),
    );
  }

  List<FoodOrder> get orders => List.unmodifiable(_orders);
  List<CartItem> get cart => List.unmodifiable(_cart);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isFirebaseConnected => FirebaseService.isConnected;

  bool get isCurrentStudentVerified {
    if (_currentUser == null) return false;
    if (_currentUser!.role != UserRole.customer) return true;
    return _currentUser!.isEmailVerified;
  }

  double get cartTotal =>
      _cart.fold(0.0, (sum, item) => sum + item.subtotal);

  int get cartItemCount =>
      _cart.fold(0, (sum, item) => sum + item.quantity);

  List<FoodOrder> get customerOrders {
    if (_currentUser == null) return [];
    final list = _orders
        .where((o) => o.customerId == _currentUser!.id)
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Vendor? get currentVendor {
    if (_currentUser == null) return null;
    if (_currentUser!.vendorId != null) {
      try {
        return _vendors.firstWhere((v) => v.id == _currentUser!.vendorId);
      } catch (_) {}
    }
    try {
      return _vendors.firstWhere((v) => v.ownerUserId == _currentUser!.id);
    } catch (_) {
      return null;
    }
  }

  List<FoodProduct> productsByVendor(String vendorId) {
    return _products.where((p) => p.vendorId == vendorId).toList();
  }

  List<FoodOrder> ordersByVendor(String vendorId) {
    final list = _orders.where((o) => o.vendorId == vendorId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  static bool isAllowedStudentEmail(String email) {
    final lower = email.trim().toLowerCase();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(lower)) return false;
    return lower.endsWith('@gmail.com') ||
        lower.endsWith('@umindanao.edu.ph') ||
        lower.endsWith('.edu') ||
        lower.endsWith('.edu.ph');
  }

  Future<bool> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cleanEmail = email.trim().toLowerCase();
      if (FirebaseService.isConnected) {
        final cred = await FirebaseService.auth!.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        await cred.user?.reload();
        final refreshedAuthUser = FirebaseService.auth!.currentUser;
        final doc = await FirebaseService.firestore!
            .collection('users')
            .doc(cred.user!.uid)
            .get();
        if (!doc.exists) {
          await FirebaseService.auth!.signOut();
          _errorMessage = 'User profile not found in Firestore.';
          _setLoading(false);
          return false;
        }
        var user = AppUser.fromMap(doc.data()!, doc.id);
        if (user.role != expectedRole) {
          await FirebaseService.auth!.signOut();
          _errorMessage =
              'This account is registered as ${user.role.label}, not ${expectedRole.label}.';
          _setLoading(false);
          return false;
        }
        if (!user.isActive) {
          await FirebaseService.auth!.signOut();
          _errorMessage = 'This account has been deactivated by an administrator.';
          _setLoading(false);
          return false;
        }
        if (refreshedAuthUser != null &&
            refreshedAuthUser.emailVerified &&
            !user.isEmailVerified) {
          user = user.copyWith(isEmailVerified: true);
          await FirebaseService.firestore!
              .collection('users')
              .doc(user.id)
              .update({'isEmailVerified': true});
        }
        _currentUser = user;
        await _syncFromFirestore();
        if (user.role == UserRole.vendor && !(currentVendor?.isActive ?? true)) {
          await FirebaseService.auth!.signOut();
          _currentUser = null;
          _errorMessage =
              'This vendor stall has been deactivated by an administrator.';
          _setLoading(false);
          return false;
        }
        _setLoading(false);
        return true;
      }

      // Local mode authentication
      await Future.delayed(const Duration(milliseconds: 250));
      final matched = _users.where(
        (u) => u.email.toLowerCase() == cleanEmail && u.role == expectedRole,
      );
      if (matched.isEmpty || password.length < 6) {
        _errorMessage = 'Invalid email, password, or portal selection.';
        _setLoading(false);
        return false;
      }
      final user = matched.first;
      if (!user.isActive) {
        _errorMessage = 'This account has been deactivated by an administrator.';
        _setLoading(false);
        return false;
      }
      if (user.role == UserRole.vendor) {
        final vendor = _vendors.where((v) => v.id == user.vendorId).firstOrNull;
        if (vendor == null || !vendor.isActive) {
          _errorMessage =
              'This vendor stall is inactive. Please contact the campus administrator.';
          _setLoading(false);
          return false;
        }
      }
      _currentUser = user;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Authentication failed.';
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> registerCustomer({
    required String name,
    required String email,
    required String phone,
    required String schoolId,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cleanEmail = email.trim().toLowerCase();
      final cleanSchoolId = schoolId.trim();

      if (!isAllowedStudentEmail(cleanEmail)) {
        _errorMessage =
            'Please use a valid @gmail.com or university email (.edu / .edu.ph).';
        _setLoading(false);
        return false;
      }
      if (_users.any((u) => u.email.toLowerCase() == cleanEmail)) {
        _errorMessage = 'An account with this email already exists.';
        _setLoading(false);
        return false;
      }
      if (_users.any(
        (u) =>
            u.role == UserRole.customer &&
            u.schoolId.toLowerCase() == cleanSchoolId.toLowerCase(),
      )) {
        _errorMessage =
            'This Student / Employee ID is already registered to another account.';
        _setLoading(false);
        return false;
      }

      if (FirebaseService.isConnected) {
        final existingBySchoolId = await FirebaseService.firestore!
            .collection('users')
            .where('schoolId', isEqualTo: cleanSchoolId)
            .limit(1)
            .get();
        if (existingBySchoolId.docs.isNotEmpty) {
          _errorMessage =
              'This Student / Employee ID is already registered to another account.';
          _setLoading(false);
          return false;
        }

        final cred = await FirebaseService.auth!.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        await cred.user?.sendEmailVerification();

        final newUser = AppUser(
          id: cred.user!.uid,
          name: name.trim(),
          email: cleanEmail,
          phone: phone.trim(),
          role: UserRole.customer,
          schoolId: cleanSchoolId,
          isEmailVerified: cred.user?.emailVerified ?? false,
          createdAt: DateTime.now(),
        );
        await FirebaseService.firestore!
            .collection('users')
            .doc(newUser.id)
            .set(newUser.toMap());
        _currentUser = newUser;
        _users.add(newUser);
        await _syncFromFirestore();
        _setLoading(false);
        return true;
      }

      await Future.delayed(const Duration(milliseconds: 250));
      final newUser = AppUser(
        id: 'cust_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: cleanEmail,
        phone: phone.trim(),
        role: UserRole.customer,
        schoolId: cleanSchoolId,
        isEmailVerified: false,
        createdAt: DateTime.now(),
      );
      _users.add(newUser);
      _currentUser = newUser;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Registration failed.';
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> resendVerificationEmail() async {
    if (_currentUser == null) return false;
    try {
      if (FirebaseService.isConnected) {
        final authUser = FirebaseService.auth?.currentUser;
        if (authUser == null) return false;
        await authUser.sendEmailVerification();
        return true;
      }
      await Future.delayed(const Duration(milliseconds: 200));
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> refreshEmailVerification({bool confirmLocal = false}) async {
    if (_currentUser == null) return false;
    if (FirebaseService.isConnected) {
      final authUser = FirebaseService.auth?.currentUser;
      if (authUser == null) return false;
      await authUser.reload();
      final verified = FirebaseService.auth?.currentUser?.emailVerified ?? false;
      if (verified && !_currentUser!.isEmailVerified) {
        _currentUser = _currentUser!.copyWith(isEmailVerified: true);
        final idx = _users.indexWhere((u) => u.id == _currentUser!.id);
        if (idx >= 0) _users[idx] = _currentUser!;
        await FirebaseService.firestore!
            .collection('users')
            .doc(_currentUser!.id)
            .update({'isEmailVerified': true});
        notifyListeners();
      }
      return verified;
    }

    if (confirmLocal) {
      _currentUser = _currentUser!.copyWith(isEmailVerified: true);
      final idx = _users.indexWhere((u) => u.id == _currentUser!.id);
      if (idx >= 0) _users[idx] = _currentUser!;
      notifyListeners();
    }
    return _currentUser!.isEmailVerified;
  }

  Future<void> logout() async {
    await _cancelRealtimeListeners();
    if (FirebaseService.isConnected) {
      await FirebaseService.auth?.signOut();
    }
    _currentUser = null;
    _cart.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelRealtimeListeners();
    super.dispose();
  }

  // Cart Operations
  void addToCart(FoodProduct product, {int quantity = 1}) {
    if (!product.isAvailable) return;
    final vendor = _vendors.where((v) => v.id == product.vendorId).firstOrNull;
    if (vendor != null && !vendor.isActive) return;

    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _cart[index] = _cart[index].copyWith(
        quantity: _cart[index].quantity + quantity,
      );
    } else {
      _cart.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void updateCartQuantity(String productId, int newQuantity) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    if (newQuantity <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(quantity: newQuantity);
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // Order Operations
  Future<FoodOrder?> placeOrder({
    required String customerName,
    required String customerPhone,
    required String deliveryLocation,
    String deliveryNotes = '',
  }) async {
    _errorMessage = null;
    if (_cart.isEmpty || _currentUser == null) return null;
    if (_currentUser!.role == UserRole.customer &&
        !_currentUser!.isEmailVerified) {
      _errorMessage =
          'Please verify your email address before placing an order.';
      notifyListeners();
      return null;
    }

    final firstProduct = _cart.first.product;
    final now = DateTime.now();
    final orderId = 'FG-${1000 + _orders.length + 1}';

    final order = FoodOrder(
      id: orderId,
      customerId: _currentUser!.id,
      customerName: customerName.trim(),
      customerPhone: customerPhone.trim(),
      vendorId: firstProduct.vendorId,
      vendorName: firstProduct.vendorName,
      deliveryLocation: deliveryLocation,
      deliveryNotes: deliveryNotes.trim(),
      items: _cart
          .map(
            (c) => OrderItem(
              productId: c.product.id,
              productName: c.product.name,
              price: c.product.price,
              quantity: c.quantity,
              imagePath: c.product.imagePath,
            ),
          )
          .toList(),
      totalAmount: cartTotal,
      status: OrderStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    if (FirebaseService.isConnected) {
      await FirebaseService.firestore!
          .collection('orders')
          .doc(order.id)
          .set(order.toMap());
    }

    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    return order;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    if (_currentUser == null ||
        (_currentUser!.role != UserRole.vendor &&
            _currentUser!.role != UserRole.admin)) {
      return;
    }
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index < 0) return;
    final updated = _orders[index].copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );
    _orders[index] = updated;
    notifyListeners();

    if (FirebaseService.isConnected) {
      await FirebaseService.firestore!.collection('orders').doc(orderId).update({
        'status': newStatus.label,
        'updatedAt': updated.updatedAt.toIso8601String(),
      });
    }
  }

  // Vendor Product Management
  Future<void> addProduct({
    required String vendorId,
    required String vendorName,
    required String name,
    required String description,
    required double price,
    required String category,
    required String imagePath,
    required bool isAvailable,
  }) async {
    if (_currentUser == null ||
        (_currentUser!.role != UserRole.vendor &&
            _currentUser!.role != UserRole.admin)) {
      return;
    }
    final product = FoodProduct(
      id: 'prod_${DateTime.now().millisecondsSinceEpoch}',
      vendorId: vendorId,
      vendorName: vendorName,
      name: name.trim(),
      description: description.trim(),
      price: price,
      category: category,
      imagePath: imagePath,
      isAvailable: isAvailable,
      createdAt: DateTime.now(),
    );

    if (FirebaseService.isConnected) {
      await FirebaseService.firestore!
          .collection('products')
          .doc(product.id)
          .set(product.toMap());
    }

    _products.insert(0, product);
    notifyListeners();
  }

  Future<void> updateProduct(FoodProduct updated) async {
    if (_currentUser == null ||
        (_currentUser!.role != UserRole.vendor &&
            _currentUser!.role != UserRole.admin)) {
      return;
    }
    final index = _products.indexWhere((p) => p.id == updated.id);
    if (index < 0) return;
    _products[index] = updated;
    notifyListeners();

    if (FirebaseService.isConnected) {
      await FirebaseService.firestore!
          .collection('products')
          .doc(updated.id)
          .update(updated.toMap());
    }
  }

  Future<void> deleteProduct(String productId) async {
    if (_currentUser == null ||
        (_currentUser!.role != UserRole.vendor &&
            _currentUser!.role != UserRole.admin)) {
      return;
    }
    _products.removeWhere((p) => p.id == productId);
    notifyListeners();

    if (FirebaseService.isConnected) {
      await FirebaseService.firestore!
          .collection('products')
          .doc(productId)
          .delete();
    }
  }

  Future<void> toggleVendorOpen(String vendorId, bool isOpen) async {
    if (_currentUser == null ||
        (_currentUser!.role != UserRole.vendor &&
            _currentUser!.role != UserRole.admin)) {
      return;
    }
    final index = _vendors.indexWhere((v) => v.id == vendorId);
    if (index < 0) return;
    _vendors[index] = _vendors[index].copyWith(isOpen: isOpen);
    notifyListeners();

    if (FirebaseService.isConnected) {
      await FirebaseService.firestore!
          .collection('vendors')
          .doc(vendorId)
          .update({'isOpen': isOpen});
    }
  }

  // Admin-Controlled Vendor & User Management
  Future<bool> registerVendor({
    required String vendorName,
    required String description,
    required String stallLocation,
    required List<String> categories,
    required String imagePath,
    required int prepTimeMinutes,
    required String operatorName,
    required String operatorEmail,
    required String operatorPhone,
    required String password,
  }) async {
    if (_currentUser?.role != UserRole.admin) {
      _errorMessage = 'Only administrators can register new vendors.';
      return false;
    }
    _setLoading(true);
    _errorMessage = null;
    try {
      final cleanName = vendorName.trim();
      final cleanEmail = operatorEmail.trim().toLowerCase();

      if (_vendors.any(
        (v) => v.name.toLowerCase() == cleanName.toLowerCase(),
      )) {
        _errorMessage = 'A vendor with this stall name already exists.';
        _setLoading(false);
        return false;
      }
      if (_users.any((u) => u.email.toLowerCase() == cleanEmail)) {
        _errorMessage = 'An account with this email already exists.';
        _setLoading(false);
        return false;
      }

      final vendorId = 'vendor_${DateTime.now().millisecondsSinceEpoch}';
      var ownerUserId = 'vend_user_${DateTime.now().millisecondsSinceEpoch}';

      if (FirebaseService.isConnected) {
        // Use a secondary FirebaseApp so the admin stays signed in
        FirebaseApp? helperApp;
        try {
          helperApp = Firebase.app('adminHelper');
        } catch (_) {
          helperApp = await Firebase.initializeApp(
            name: 'adminHelper',
            options: Firebase.app().options,
          );
        }
        final helperAuth = FirebaseAuth.instanceFor(app: helperApp);
        final cred = await helperAuth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        ownerUserId = cred.user!.uid;
        await helperAuth.signOut();
      }

      final vendorUser = AppUser(
        id: ownerUserId,
        name: operatorName.trim(),
        email: cleanEmail,
        phone: operatorPhone.trim(),
        role: UserRole.vendor,
        vendorId: vendorId,
        isActive: true,
        isEmailVerified: true,
        createdAt: DateTime.now(),
      );

      final vendor = Vendor(
        id: vendorId,
        name: cleanName,
        description: description.trim(),
        stallLocation: stallLocation.trim(),
        imagePath: imagePath,
        categories: categories,
        isOpen: true,
        isActive: true,
        prepTimeMinutes: prepTimeMinutes,
        ownerUserId: ownerUserId,
        contactEmail: cleanEmail,
      );

      if (FirebaseService.isConnected) {
        final db = FirebaseService.firestore!;
        await db.collection('users').doc(vendorUser.id).set(vendorUser.toMap());
        await db.collection('vendors').doc(vendor.id).set(vendor.toMap());
      }

      _users.add(vendorUser);
      _vendors.add(vendor);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Failed to register vendor account.';
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateVendor(Vendor updated) async {
    if (_currentUser?.role != UserRole.admin) return false;
    final index = _vendors.indexWhere((v) => v.id == updated.id);
    if (index < 0) return false;
    final oldName = _vendors[index].name;
    _vendors[index] = updated;

    // Sync vendorName on products if renamed
    if (oldName != updated.name) {
      for (var i = 0; i < _products.length; i++) {
        if (_products[i].vendorId == updated.id) {
          _products[i] = _products[i].copyWith(vendorName: updated.name);
        }
      }
    }
    notifyListeners();

    if (FirebaseService.isConnected) {
      final db = FirebaseService.firestore!;
      await db.collection('vendors').doc(updated.id).update(updated.toMap());
      if (oldName != updated.name) {
        final prodSnap = await db
            .collection('products')
            .where('vendorId', isEqualTo: updated.id)
            .get();
        for (final doc in prodSnap.docs) {
          await doc.reference.update({'vendorName': updated.name});
        }
      }
    }
    return true;
  }

  Future<void> toggleVendorActive(String vendorId, bool isActive) async {
    if (_currentUser?.role != UserRole.admin) return;
    final index = _vendors.indexWhere((v) => v.id == vendorId);
    if (index < 0) return;
    _vendors[index] = _vendors[index].copyWith(isActive: isActive);

    final ownerId = _vendors[index].ownerUserId;
    final userIndex = _users.indexWhere((u) => u.id == ownerId);
    if (userIndex >= 0) {
      _users[userIndex] = _users[userIndex].copyWith(isActive: isActive);
    }
    notifyListeners();

    if (FirebaseService.isConnected) {
      final db = FirebaseService.firestore!;
      await db.collection('vendors').doc(vendorId).update({'isActive': isActive});
      if (ownerId.isNotEmpty) {
        await db.collection('users').doc(ownerId).update({'isActive': isActive});
      }
    }
  }

  Future<void> deleteVendor(String vendorId) async {
    if (_currentUser?.role != UserRole.admin) return;
    final vendor = _vendors.where((v) => v.id == vendorId).firstOrNull;
    _vendors.removeWhere((v) => v.id == vendorId);
    _products.removeWhere((p) => p.vendorId == vendorId);
    notifyListeners();

    if (FirebaseService.isConnected) {
      final db = FirebaseService.firestore!;
      await db.collection('vendors').doc(vendorId).delete();
      final prodSnap = await db
          .collection('products')
          .where('vendorId', isEqualTo: vendorId)
          .get();
      for (final doc in prodSnap.docs) {
        await doc.reference.delete();
      }
      if (vendor != null && vendor.ownerUserId.isNotEmpty) {
        await db
            .collection('users')
            .doc(vendor.ownerUserId)
            .update({'isActive': false});
      }
    }
  }

  Future<void> toggleUserActive(String userId, bool isActive) async {
    if (_currentUser?.role != UserRole.admin) return;
    final index = _users.indexWhere((u) => u.id == userId);
    if (index < 0) return;
    _users[index] = _users[index].copyWith(isActive: isActive);
    notifyListeners();

    if (FirebaseService.isConnected) {
      await FirebaseService.firestore!
          .collection('users')
          .doc(userId)
          .update({'isActive': isActive});
    }
  }

  Future<String?> uploadImageBytes({
    required Uint8List bytes,
    required String folder,
    required String fileName,
  }) async {
    final storage = FirebaseService.storage;
    if (storage == null) {
      _errorMessage =
          'Firebase Storage is not configured. Using local asset or image URL instead.';
      return null;
    }
    try {
      final ref = storage.ref().child('$folder/$fileName');
      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await ref.getDownloadURL();
    } catch (e) {
      _errorMessage = 'Image upload failed: $e';
      return null;
    }
  }

  Future<void> _cancelRealtimeListeners() async {
    await _vendorsSub?.cancel();
    await _productsSub?.cancel();
    await _ordersSub?.cancel();
    await _usersSub?.cancel();
    _vendorsSub = null;
    _productsSub = null;
    _ordersSub = null;
    _usersSub = null;
  }

  Future<void> _syncFromFirestore() async {
    final db = FirebaseService.firestore;
    if (db == null) return;
    try {
      await _cancelRealtimeListeners();

      final vendorSnap = await db.collection('vendors').get();
      if (vendorSnap.docs.isNotEmpty) {
        _vendors
          ..clear()
          ..addAll(vendorSnap.docs.map((d) => Vendor.fromMap(d.data(), d.id)));
      }
      final productSnap = await db.collection('products').get();
      if (productSnap.docs.isNotEmpty) {
        _products
          ..clear()
          ..addAll(
            productSnap.docs.map((d) => FoodProduct.fromMap(d.data(), d.id)),
          );
      }
      final orderSnap = await db.collection('orders').get();
      if (orderSnap.docs.isNotEmpty) {
        _orders
          ..clear()
          ..addAll(orderSnap.docs.map((d) => FoodOrder.fromMap(d.data(), d.id)));
      }
      if (_currentUser?.role == UserRole.admin) {
        final userSnap = await db.collection('users').get();
        if (userSnap.docs.isNotEmpty) {
          _users
            ..clear()
            ..addAll(userSnap.docs.map((d) => AppUser.fromMap(d.data(), d.id)));
        }
      }
      notifyListeners();

      // Attach real-time Firestore listeners for live updates across portals.
      _vendorsSub = db.collection('vendors').snapshots().listen((snap) {
        if (snap.docs.isNotEmpty) {
          _vendors
            ..clear()
            ..addAll(snap.docs.map((d) => Vendor.fromMap(d.data(), d.id)));
          notifyListeners();
        }
      });
      _productsSub = db.collection('products').snapshots().listen((snap) {
        if (snap.docs.isNotEmpty) {
          _products
            ..clear()
            ..addAll(snap.docs.map((d) => FoodProduct.fromMap(d.data(), d.id)));
          notifyListeners();
        }
      });
      _ordersSub = db.collection('orders').snapshots().listen((snap) {
        if (snap.docs.isNotEmpty) {
          _orders
            ..clear()
            ..addAll(snap.docs.map((d) => FoodOrder.fromMap(d.data(), d.id)));
          notifyListeners();
        }
      });
      if (_currentUser?.role == UserRole.admin) {
        _usersSub = db.collection('users').snapshots().listen((snap) {
          if (snap.docs.isNotEmpty) {
            _users
              ..clear()
              ..addAll(snap.docs.map((d) => AppUser.fromMap(d.data(), d.id)));
            notifyListeners();
          }
        });
      }
    } catch (e) {
      debugPrint('Firestore sync warning: $e');
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
