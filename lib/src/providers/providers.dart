import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';
import '../services/biometric_auth_service.dart';
import '../services/local_database_service.dart';
import '../services/settings_service.dart';
import '../data/category_icon_catalog.dart';

// ─── Theme ───────────────────────────────────────────────────────────────────
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);

  void setTheme(ThemeMode themeMode) {
    state = themeMode;
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

// ─── Global error notifier ───────────────────────────────────────────────────
/// A lightweight notifier that surfaces the latest error message from any
/// provider. Screens can watch [errorProvider] and show a SnackBar on change.
class AppErrorNotifier extends StateNotifier<String?> {
  AppErrorNotifier() : super(null);

  void report(Object error) => state = error.toString();
  void clear() => state = null;
}

final errorProvider = StateNotifierProvider<AppErrorNotifier, String?>(
  (ref) => AppErrorNotifier(),
);

// ─── Services ─────────────────────────────────────────────────────────────────
// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// Biometric authentication service provider
final biometricAuthServiceProvider = Provider<BiometricAuthService>((ref) {
  return BiometricAuthService();
});

// Local database service provider
final localDatabaseServiceProvider = Provider<LocalDatabaseService>((ref) {
  return LocalDatabaseService();
});

// Settings service provider
final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService();
});

// Connectivity/offline mode provider
final isOfflineModeProvider = StateProvider<bool>((ref) => false);

final transactionStreamProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getTransactions();
});

// Transaction providers
final transactionListProvider =
    StateNotifierProvider<TransactionListNotifier, List<Transaction>>(
  (ref) => TransactionListNotifier(ref.read(firestoreServiceProvider), ref),
);

class TransactionListNotifier extends StateNotifier<List<Transaction>> {
  final FirestoreService _firestoreService;
  final Ref _ref;

  TransactionListNotifier(this._firestoreService, this._ref) : super([]) {
    _loadTransactions();
  }

  void _loadTransactions() {
    _firestoreService.getTransactions().listen(
      (transactions) {
        state = transactions;
      },
      onError: (error) {
        _ref.read(errorProvider.notifier).report(error);
      },
    );
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _firestoreService.addTransaction(transaction);
      // State will be updated automatically via the stream
    } catch (e) {
      // Handle error - could show a snackbar
      // Error adding transaction: $e
    }
  }

  Future<void> removeTransaction(String id) async {
    try {
      await _firestoreService.deleteTransaction(id);
      // State will be updated automatically via the stream
    } catch (e) {
      // Error removing transaction: $e
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await _firestoreService.updateTransaction(transaction);
      // State will be updated automatically via the stream
    } catch (e) {
      // Error updating transaction: $e
    }
  }
}

final categoryListProvider =
    StateNotifierProvider<CategoryListNotifier, List<Category>>(
  (ref) => CategoryListNotifier(ref.read(firestoreServiceProvider)),
);

class CategoryListNotifier extends StateNotifier<List<Category>> {
  CategoryListNotifier(this._firestoreService)
      : super(_getDefaultCategories()) {
    _loadCategories();
  }

  final FirestoreService _firestoreService;
  StreamSubscription<List<Category>>? _subscription;

  static List<Category> _getDefaultCategories() {
    return [
      _defaultCategory('food', 'Food'),
      _defaultCategory('health', 'Health'),
      _defaultCategory('electronics', 'Electronics'),
      _defaultCategory('travel', 'Travel'),
      _defaultCategory('bills', 'Bills'),
      _defaultCategory('recharge', 'Recharge'),
      _defaultCategory('social', 'Social'),
      _defaultCategory('shopping', 'Shopping'),
      _defaultCategory('salary', 'Salary'),
      _defaultCategory('investment', 'Investment'),
      _defaultCategory('home', 'Home'),
    ];
  }

  static Category _defaultCategory(String id, String name) {
    final iconKey = CategoryIconCatalog.keyForCategoryId(id) ??
        CategoryIconCatalog.defaultIcon.key;
    return Category(
      id: id,
      name: name,
      icon: CategoryIconCatalog.iconForKey(iconKey),
      iconKey: iconKey,
    );
  }

  void _loadCategories() {
    _subscription = _firestoreService.getCategories().listen(
      (categories) {
        if (categories.isNotEmpty) {
          state = categories;
        }
      },
      onError: (error) {
        // Keep default categories on error — logged for awareness
        debugPrint('[CategoryListNotifier] Error loading categories: $error');
      },
    );
  }

  Future<void> addCategory(Category category) async {
    try {
      await _firestoreService.addCategory(category);
    } catch (e) {
      // Error adding category: $e
      rethrow;
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _firestoreService.updateCategory(category);
    } catch (e) {
      // Error updating category: $e
      rethrow;
    }
  }

  Future<void> removeCategory(String id) async {
    try {
      await _firestoreService.deleteCategory(id);
    } catch (e) {
      // Error removing category: $e
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

// Payment Method providers
final paymentMethodListProvider =
    StateNotifierProvider<PaymentMethodListNotifier, List<PaymentMethod>>(
  (ref) => PaymentMethodListNotifier(ref.read(firestoreServiceProvider)),
);

class PaymentMethodListNotifier extends StateNotifier<List<PaymentMethod>> {
  PaymentMethodListNotifier(this._firestoreService)
      : super(_getDefaultPaymentMethods()) {
    _loadPaymentMethods();
  }

  final FirestoreService _firestoreService;
  StreamSubscription<List<PaymentMethod>>? _subscription;

  static List<PaymentMethod> _getDefaultPaymentMethods() {
    return [
      PaymentMethod(id: 'cash', name: 'Cash', icon: Icons.money),
      PaymentMethod(id: 'upi', name: 'UPI', icon: Icons.account_balance_wallet),
      PaymentMethod(
          id: 'debit_card', name: 'Debit Card', icon: Icons.credit_card),
      PaymentMethod(
          id: 'credit_card',
          name: 'Credit Card',
          icon: Icons.credit_card_outlined),
      PaymentMethod(
          id: 'bank_transfer',
          name: 'Bank Transfer',
          icon: Icons.account_balance),
      PaymentMethod(id: 'cheque', name: 'Cheque', icon: Icons.receipt_long),
    ];
  }

  void _loadPaymentMethods() {
    _subscription = _firestoreService.getPaymentMethods().listen(
      (paymentMethods) {
        if (paymentMethods.isNotEmpty) {
          state = paymentMethods;
        }
      },
      onError: (error) {
        // Keep default payment methods on error — logged for awareness
        debugPrint('[PaymentMethodListNotifier] Error: $error');
      },
    );
  }

  Future<void> addPaymentMethod(PaymentMethod paymentMethod) async {
    try {
      await _firestoreService.addPaymentMethod(paymentMethod);
    } catch (e) {
      // Error adding payment method: $e
      rethrow;
    }
  }

  Future<void> updatePaymentMethod(PaymentMethod paymentMethod) async {
    try {
      await _firestoreService.updatePaymentMethod(paymentMethod);
    } catch (e) {
      // Error updating payment method: $e
      rethrow;
    }
  }

  Future<void> removePaymentMethod(String id) async {
    try {
      await _firestoreService.deletePaymentMethod(id);
    } catch (e) {
      // Error removing payment method: $e
      rethrow;
    }
  }

  Future<void> deleteAllTransactionsForPaymentMethod(
      String paymentMethodName) async {
    try {
      await _firestoreService
          .deleteAllTransactionsForPaymentMethod(paymentMethodName);
    } catch (e) {
      // Error deleting transactions for payment method: $e
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

// UPI App providers
final upiAppListProvider =
    StateNotifierProvider<UpiAppListNotifier, List<UpiApp>>(
  (ref) => UpiAppListNotifier(ref.read(firestoreServiceProvider)),
);

class UpiAppListNotifier extends StateNotifier<List<UpiApp>> {
  UpiAppListNotifier(this._firestoreService) : super(_getDefaultUpiApps()) {
    _loadUpiApps();
  }

  final FirestoreService _firestoreService;
  StreamSubscription<List<UpiApp>>? _subscription;

  static List<UpiApp> _getDefaultUpiApps() {
    return [
      UpiApp(id: 'gpay', name: 'Google Pay'),
      UpiApp(id: 'phonepe', name: 'PhonePe'),
      UpiApp(id: 'paytm', name: 'Paytm'),
      UpiApp(id: 'amazonpay', name: 'Amazon Pay'),
      UpiApp(id: 'slice', name: 'Slice'),
      UpiApp(id: 'bhim', name: 'BHIM UPI'),
    ];
  }

  void _loadUpiApps() {
    _subscription = _firestoreService.getUpiApps().listen(
      (upiApps) {
        if (upiApps.isNotEmpty) {
          state = upiApps;
        }
      },
      onError: (error) {
        // Keep default UPI apps on error — logged for awareness
        debugPrint('[UpiAppListNotifier] Error: $error');
      },
    );
  }

  Future<void> addUpiApp(UpiApp upiApp) async {
    try {
      await _firestoreService.addUpiApp(upiApp);
    } catch (e) {
      // Error adding UPI app: $e
      rethrow;
    }
  }

  Future<void> updateUpiApp(UpiApp upiApp) async {
    try {
      await _firestoreService.updateUpiApp(upiApp);
    } catch (e) {
      // Error updating UPI app: $e
      rethrow;
    }
  }

  Future<void> removeUpiApp(String id) async {
    try {
      await _firestoreService.deleteUpiApp(id);
    } catch (e) {
      // Error removing UPI app: $e
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final recordListProvider = StreamProvider<List<Record>>((ref) {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getRecords();
});

class RecordListNotifier extends StateNotifier<List<Record>> {
  final FirestoreService _firestoreService;

  RecordListNotifier(this._firestoreService) : super([]);

  Future<void> addRecord(Record record) async {
    try {
      await _firestoreService.addRecord(record);
    } catch (e) {
      throw Exception('Failed to add record: $e');
    }
  }

  Future<void> deleteRecord(String id) async {
    try {
      await _firestoreService.deleteRecord(id);
    } catch (e) {
      throw Exception('Failed to delete record: $e');
    }
  }

  Future<void> updateRecord(Record updatedRecord) async {
    try {
      await _firestoreService.updateRecord(updatedRecord);
    } catch (e) {
      throw Exception('Failed to update record: $e');
    }
  }
}

final recordListNotifierProvider =
    StateNotifierProvider<RecordListNotifier, List<Record>>(
  (ref) => RecordListNotifier(ref.read(firestoreServiceProvider)),
);

// AutoPay providers
final autoPayStreamProvider = StreamProvider<List<AutoPay>>((ref) {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getAutoPays();
});

final autoPayListProvider =
    StateNotifierProvider<AutoPayListNotifier, List<AutoPay>>(
  (ref) => AutoPayListNotifier(ref.read(firestoreServiceProvider)),
);

class AutoPayListNotifier extends StateNotifier<List<AutoPay>> {
  AutoPayListNotifier(this._firestoreService) : super([]) {
    _loadAutoPays();
  }

  final FirestoreService _firestoreService;
  StreamSubscription<List<AutoPay>>? _subscription;

  void _loadAutoPays() {
    _subscription = _firestoreService.getAutoPays().listen(
      (autoPays) {
        state = autoPays;
      },
      onError: (error) {
        debugPrint('[AutoPayListNotifier] Error loading autopays: $error');
      },
    );
  }

  Future<void> addAutoPay(AutoPay autoPay) async {
    try {
      await _firestoreService.addAutoPay(autoPay);
      // State will be updated automatically via the stream
    } catch (e) {
      // Error adding autopay: $e
      rethrow;
    }
  }

  Future<void> updateAutoPay(AutoPay autoPay) async {
    try {
      await _firestoreService.updateAutoPay(autoPay);
      // State will be updated automatically via the stream
    } catch (e) {
      // Error updating autopay: $e
      rethrow;
    }
  }

  Future<void> removeAutoPay(String id) async {
    try {
      await _firestoreService.deleteAutoPay(id);
      // State will be updated automatically via the stream
    } catch (e) {
      // Error removing autopay: $e
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

// ─── Currency ────────────────────────────────────────────────────────────────
/// Single reactive source of truth for the app's currency symbol.
/// Uses FutureProvider since SettingsService.getCurrencySymbol() is async.
final currencySymbolProvider = FutureProvider.autoDispose<String>((ref) async {
  final settings = ref.watch(settingsServiceProvider);
  return settings.getCurrencySymbol();
});
