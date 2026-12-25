import 'package:material_ui/material_ui.dart';

enum UserRole { buyer, seller }

extension UserRoleX on UserRole {
  bool get isBuyer => this == UserRole.buyer;

  String get label => isBuyer ? 'Buyer' : 'Seller';

  IconData get icon =>
      isBuyer ? Icons.shopping_bag_outlined : Icons.storefront_outlined;

  // Buyer = green, Seller = teal, so the two logins feel different.
  Color get color =>
      isBuyer ? const Color(0xFF2E7D32) : const Color(0xFF00796B);

  String get loginTitle => isBuyer ? 'Buyer Login' : 'Seller Login';

  String get loginSubtitle => isBuyer
      ? 'Login to rent tools from your neighbours.'
      : 'Login to manage your tools and rentals.';

  String get registerTitle =>
      isBuyer ? 'Create Buyer Account' : 'Create Seller Account';

  String get registerSubtitle => isBuyer
      ? 'Rent the tools you need, whenever you need them.'
      : 'List your tools and earn by sharing them.';
}
