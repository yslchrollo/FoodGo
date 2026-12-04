import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:foodgo/core/constants/school_locations.dart';
import 'package:foodgo/core/theme/app_theme.dart';
import 'package:foodgo/models/order_model.dart';
import 'package:foodgo/models/user_model.dart';
import 'package:foodgo/providers/app_state.dart';
import 'package:foodgo/screens/auth/login_screen.dart';
import 'package:foodgo/screens/customer/cart_screen.dart';
import 'package:foodgo/screens/customer/checkout_screen.dart';

Widget _wrapWithApp(AppState state, Widget child) {
  return ChangeNotifierProvider<AppState>.value(
    value: state,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: child,
    ),
  );
}

void main() {
  group('FoodGo Core & Enhancement Tests', () {
    test('FG-BRW001 & FG-BRW002 & FG-BRW003: Realistic vendors & products exist', () {
      final state = AppState();
      expect(state.products.isNotEmpty, isTrue);
      expect(state.activeVendors.length, greaterThanOrEqualTo(3));
      expect(
        state.vendors.any((v) => v.name.toLowerCase().contains('sample')),
        isFalse,
      );

      final riceMeals = state.activeProducts.where((p) => p.category == 'Rice Meals');
      expect(riceMeals.isNotEmpty, isTrue);

      final vendor1Products = state.productsByVendor('vendor_01');
      expect(vendor1Products.isNotEmpty, isTrue);
      expect(
        vendor1Products.every((p) => p.vendorId == 'vendor_01'),
        isTrue,
      );
    });

    test('FG-CRT001, FG-CRT002, FG-CRT003: Cart add, update quantity, remove item', () {
      final state = AppState();
      final product = state.products.first;

      state.addToCart(product, quantity: 1);
      expect(state.cart.length, 1);
      expect(state.cartTotal, product.price);

      state.updateCartQuantity(product.id, 3);
      expect(state.cart.first.quantity, 3);
      expect(state.cartTotal, product.price * 3);

      state.removeFromCart(product.id);
      expect(state.cart.isEmpty, isTrue);
      expect(state.cartTotal, 0.0);
    });

    testWidgets('FG-CRT004: Empty cart blocks checkout', (tester) async {
      final state = AppState();
      await tester.runAsync(() => state.login(
            email: 'r.rodrigo@umindanao.edu.ph',
            password: 'password123',
            expectedRole: UserRole.customer,
          ));

      await tester.pumpWidget(_wrapWithApp(state, const CartScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Proceed to Checkout'), findsNothing);
    });

    testWidgets('FG-ORD002: Empty required fields prevented at checkout', (tester) async {
      tester.view.physicalSize = const Size(1080, 2160);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final state = AppState();
      await tester.runAsync(() => state.login(
            email: 'r.rodrigo@umindanao.edu.ph',
            password: 'password123',
            expectedRole: UserRole.customer,
          ));
      state.addToCart(state.products.first);

      await tester.pumpWidget(_wrapWithApp(state, const CheckoutScreen()));
      await tester.pumpAndSettle();

      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, '');
      await tester.tap(find.text('Confirm Order'));
      await tester.pumpAndSettle();

      expect(find.text('Customer name is required'), findsOneWidget);
    });

    test('FG-ORD001..FG-PAY001: Full order lifecycle for verified student', () async {
      final state = AppState();
      await state.login(
        email: 'r.rodrigo@umindanao.edu.ph',
        password: 'password123',
        expectedRole: UserRole.customer,
      );

      final product = state.products.first;
      state.addToCart(product, quantity: 2);

      final location = SchoolConstants.deliveryLocations.first.name;
      final order = await state.placeOrder(
        customerName: 'Red Xavier Rodrigo',
        customerPhone: '09171234567',
        deliveryLocation: location,
      );

      expect(order, isNotNull);
      expect(order!.status, OrderStatus.pending);
      expect(order.deliveryLocation, location);
      expect(order.paymentMethod, 'Cash on Delivery / Pickup');
      expect(state.cart.isEmpty, isTrue);

      await state.login(
        email: 'matinagrill@foodgo.edu.ph',
        password: 'password123',
        expectedRole: UserRole.vendor,
      );
      await state.updateOrderStatus(order.id, OrderStatus.preparing);
      expect(
        state.orders.firstWhere((o) => o.id == order.id).status,
        OrderStatus.preparing,
      );

      await state.updateOrderStatus(order.id, OrderStatus.delivered);
      expect(
        state.orders.firstWhere((o) => o.id == order.id).status,
        OrderStatus.delivered,
      );
    });

    test('Student email verification blocks unverified ordering & prevents duplicate ID', () async {
      final state = AppState();

      // Rejects non-Gmail / non-edu email
      final badDomain = await state.registerCustomer(
        name: 'Juan Dela Cruz',
        email: 'juan@randomsite.xyz',
        phone: '09171112222',
        schoolId: '998877',
        password: 'password123',
      );
      expect(badDomain, isFalse);

      // Accepts Gmail and starts unverified
      final ok = await state.registerCustomer(
        name: 'Juan Dela Cruz',
        email: 'juan.delacruz@gmail.com',
        phone: '09171112222',
        schoolId: '998877',
        password: 'password123',
      );
      expect(ok, isTrue);
      expect(state.isCurrentStudentVerified, isFalse);

      // Unverified student cannot place order
      state.addToCart(state.products.first);
      final blockedOrder = await state.placeOrder(
        customerName: 'Juan Dela Cruz',
        customerPhone: '09171112222',
        deliveryLocation: SchoolConstants.deliveryLocations.first.name,
      );
      expect(blockedOrder, isNull);

      // After verification, order succeeds
      await state.refreshEmailVerification(confirmLocal: true);
      expect(state.isCurrentStudentVerified, isTrue);
      final verifiedOrder = await state.placeOrder(
        customerName: 'Juan Dela Cruz',
        customerPhone: '09171112222',
        deliveryLocation: SchoolConstants.deliveryLocations.first.name,
      );
      expect(verifiedOrder, isNotNull);

      // Duplicate school ID is rejected
      await state.logout();
      final dupId = await state.registerCustomer(
        name: 'Another User',
        email: 'another.user@gmail.com',
        phone: '09173334444',
        schoolId: '998877',
        password: 'password123',
      );
      expect(dupId, isFalse);
    });

    test('Admin-controlled vendor registration & RBAC', () async {
      final state = AppState();

      // Student cannot register a vendor
      await state.login(
        email: 'r.rodrigo@umindanao.edu.ph',
        password: 'password123',
        expectedRole: UserRole.customer,
      );
      final studentAttempt = await state.registerVendor(
        vendorName: 'Unauthorized Stall',
        description: 'Should fail',
        stallLocation: 'Canteen',
        categories: ['Snacks'],
        imagePath: 'assets/images/fries_snack.jpg',
        prepTimeMinutes: 10,
        operatorName: 'Test',
        operatorEmail: 'unauth@foodgo.edu.ph',
        operatorPhone: '09170001111',
        password: 'password123',
      );
      expect(studentAttempt, isFalse);

      // Admin registers a new vendor
      await state.login(
        email: 'admin@foodgo.edu.ph',
        password: 'password123',
        expectedRole: UserRole.admin,
      );
      final adminCreated = await state.registerVendor(
        vendorName: 'UMindanao Kiosk Cafe',
        description: 'Freshly brewed coffee and pastries.',
        stallLocation: 'Library Wing - Stall D1',
        categories: ['Snacks', 'Drinks'],
        imagePath: 'assets/images/iced_tea.jpg',
        prepTimeMinutes: 8,
        operatorName: 'Marco Villanueva',
        operatorEmail: 'kioskcafe@foodgo.edu.ph',
        operatorPhone: '09175556666',
        password: 'password123',
      );
      expect(adminCreated, isTrue);
      final createdVendor = state.vendors.firstWhere(
        (v) => v.name == 'UMindanao Kiosk Cafe',
      );
      expect(state.activeVendors.any((v) => v.id == createdVendor.id), isTrue);

      // Deactivating hides vendor from student activeVendors
      await state.toggleVendorActive(createdVendor.id, false);
      expect(state.activeVendors.any((v) => v.id == createdVendor.id), isFalse);
    });

    testWidgets('LoginScreen hides demo credentials and shows 3 portals', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_wrapWithApp(state, const LoginScreen()));
      await tester.pumpAndSettle();

      expect(find.text('FoodGo'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Vendor'), findsOneWidget);
      expect(find.text('Administrator'), findsOneWidget);
      expect(find.text('Demo Credentials'), findsNothing);
    });
  });
}
