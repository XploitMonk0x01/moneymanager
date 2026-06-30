import 'package:flutter/material.dart';

class CategoryIconOption {
  final String key;
  final String label;
  final IconData icon;

  const CategoryIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });
}

class CategoryIconCatalog {
  static const defaultIcon = CategoryIconOption(
    key: 'category',
    label: 'Category',
    icon: Icons.category,
  );

  static const List<CategoryIconOption> options = [
    defaultIcon,
    CategoryIconOption(
        key: 'restaurant', label: 'Food', icon: Icons.restaurant),
    CategoryIconOption(
        key: 'fastfood', label: 'Fast Food', icon: Icons.fastfood),
    CategoryIconOption(
      key: 'groceries',
      label: 'Groceries',
      icon: Icons.local_grocery_store,
    ),
    CategoryIconOption(key: 'coffee', label: 'Cafe', icon: Icons.local_cafe),
    CategoryIconOption(
      key: 'car',
      label: 'Transport',
      icon: Icons.directions_car,
    ),
    CategoryIconOption(
      key: 'fuel',
      label: 'Fuel',
      icon: Icons.local_gas_station,
    ),
    CategoryIconOption(key: 'train', label: 'Train', icon: Icons.train),
    CategoryIconOption(key: 'flight', label: 'Travel', icon: Icons.flight),
    CategoryIconOption(
      key: 'shopping_bag',
      label: 'Shopping',
      icon: Icons.shopping_bag,
    ),
    CategoryIconOption(key: 'cart', label: 'Cart', icon: Icons.shopping_cart),
    CategoryIconOption(key: 'movie', label: 'Movie', icon: Icons.movie),
    CategoryIconOption(key: 'music', label: 'Music', icon: Icons.music_note),
    CategoryIconOption(key: 'game', label: 'Games', icon: Icons.sports_esports),
    CategoryIconOption(
        key: 'health', label: 'Health', icon: Icons.local_hospital),
    CategoryIconOption(
      key: 'medical',
      label: 'Medical',
      icon: Icons.medical_services,
    ),
    CategoryIconOption(
      key: 'fitness',
      label: 'Fitness',
      icon: Icons.fitness_center,
    ),
    CategoryIconOption(key: 'school', label: 'Education', icon: Icons.school),
    CategoryIconOption(key: 'book', label: 'Books', icon: Icons.book),
    CategoryIconOption(key: 'home', label: 'Home', icon: Icons.home),
    CategoryIconOption(key: 'rent', label: 'Rent', icon: Icons.home_work),
    CategoryIconOption(
      key: 'repair',
      label: 'Repair',
      icon: Icons.home_repair_service,
    ),
    CategoryIconOption(
        key: 'electricity', label: 'Electricity', icon: Icons.bolt),
    CategoryIconOption(key: 'water', label: 'Water', icon: Icons.water_drop),
    CategoryIconOption(
      key: 'gas',
      label: 'Gas',
      icon: Icons.local_fire_department,
    ),
    CategoryIconOption(key: 'wifi', label: 'Internet', icon: Icons.wifi),
    CategoryIconOption(
        key: 'receipt', label: 'Bills', icon: Icons.receipt_long),
    CategoryIconOption(
      key: 'subscription',
      label: 'Subscription',
      icon: Icons.subscriptions,
    ),
    CategoryIconOption(key: 'phone', label: 'Phone', icon: Icons.phone_android),
    CategoryIconOption(key: 'work', label: 'Salary', icon: Icons.work),
    CategoryIconOption(
        key: 'business', label: 'Business', icon: Icons.business),
    CategoryIconOption(
      key: 'investment',
      label: 'Investment',
      icon: Icons.trending_up,
    ),
    CategoryIconOption(key: 'money', label: 'Money', icon: Icons.money),
    CategoryIconOption(
      key: 'wallet',
      label: 'Wallet',
      icon: Icons.account_balance_wallet,
    ),
    CategoryIconOption(key: 'bank', label: 'Bank', icon: Icons.account_balance),
    CategoryIconOption(key: 'card', label: 'Card', icon: Icons.credit_card),
    CategoryIconOption(key: 'gift', label: 'Gift', icon: Icons.card_giftcard),
    CategoryIconOption(key: 'refund', label: 'Refund', icon: Icons.replay),
    CategoryIconOption(
        key: 'insurance', label: 'Insurance', icon: Icons.security),
    CategoryIconOption(key: 'tax', label: 'Tax', icon: Icons.gavel),
    CategoryIconOption(
      key: 'charity',
      label: 'Charity',
      icon: Icons.volunteer_activism,
    ),
    CategoryIconOption(key: 'people', label: 'Social', icon: Icons.people),
    CategoryIconOption(key: 'pet', label: 'Pet', icon: Icons.pets),
    CategoryIconOption(
        key: 'clothing', label: 'Clothing', icon: Icons.checkroom),
    CategoryIconOption(key: 'beauty', label: 'Beauty', icon: Icons.face),
    CategoryIconOption(
      key: 'computer',
      label: 'Electronics',
      icon: Icons.devices_other,
    ),
    CategoryIconOption(key: 'laptop', label: 'Laptop', icon: Icons.laptop),
    CategoryIconOption(key: 'build', label: 'Build', icon: Icons.build),
    CategoryIconOption(key: 'savings', label: 'Savings', icon: Icons.savings),
    CategoryIconOption(
      key: 'calendar',
      label: 'Calendar',
      icon: Icons.calendar_month,
    ),
    CategoryIconOption(key: 'more', label: 'Other', icon: Icons.more_horiz),
  ];

  static final Map<String, CategoryIconOption> _optionsByKey = {
    for (final option in options) option.key: option,
  };

  static final Map<String, String> _defaultCategoryIconKeys = {
    'salary': 'work',
    'business': 'business',
    'investment': 'investment',
    'bonus': 'gift',
    'freelance': 'laptop',
    'rental': 'rent',
    'dividend': 'money',
    'gift': 'gift',
    'refund': 'refund',
    'other_income': 'category',
    'food': 'restaurant',
    'groceries': 'groceries',
    'transport': 'car',
    'fuel': 'fuel',
    'shopping': 'shopping_bag',
    'entertainment': 'movie',
    'health': 'health',
    'education': 'school',
    'bills': 'receipt',
    'rent': 'rent',
    'insurance': 'insurance',
    'travel': 'flight',
    'clothing': 'clothing',
    'beauty': 'beauty',
    'fitness': 'fitness',
    'pet': 'pet',
    'gift_expense': 'gift',
    'charity': 'charity',
    'tax': 'tax',
    'fine': 'tax',
    'repair': 'build',
    'subscription': 'subscription',
    'recharge': 'phone',
    'social': 'people',
    'internet': 'wifi',
    'electricity': 'electricity',
    'water': 'water',
    'gas': 'gas',
    'maintenance': 'repair',
    'home': 'home',
    'electronics': 'computer',
    'other_expense': 'more',
  };

  static CategoryIconOption optionForKey(String? key) {
    if (key == null || key.isEmpty) return defaultIcon;
    return _optionsByKey[key] ?? defaultIcon;
  }

  static IconData iconForKey(String? key) => optionForKey(key).icon;

  static String? keyForCategoryId(String categoryId) {
    return _defaultCategoryIconKeys[categoryId.toLowerCase().trim()];
  }

  static String? keyForIconData(IconData icon) {
    for (final option in options) {
      if (option.icon.codePoint == icon.codePoint &&
          option.icon.fontFamily == icon.fontFamily &&
          option.icon.fontPackage == icon.fontPackage) {
        return option.key;
      }
    }
    return null;
  }
}
