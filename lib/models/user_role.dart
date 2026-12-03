import 'package:flutter/material.dart';

enum UserRole {
  farmer,
  buyer,
  agent,
  supplier,
  trader,
  expert;

  /// Display name for the application.
  String get label {
    switch (this) {
      case UserRole.farmer:
        return 'Farmer';
      case UserRole.buyer:
        return 'Buyer';
      case UserRole.agent:
        return 'Agricultural Agent';
      case UserRole.supplier:
        return 'Supplier';
      case UserRole.trader:
        return 'Agricultural Trader';
      case UserRole.expert:
        return 'Agricultural Expert';
    }
  }

  Color get color {
    switch (this) {
      case UserRole.farmer:
        return const Color(0xFF237A45);
      case UserRole.buyer:
        return const Color(0xFF2878B5);
      case UserRole.agent:
        return const Color(0xFF238C91);
      case UserRole.supplier:
        return const Color(0xFFF0D43A);
      case UserRole.trader:
        return const Color(0xFFB87942);
      case UserRole.expert:
        return const Color(0xFF8B65B5);
    }
  }

  Color get lightColor =>
      Color.alphaBlend(color.withValues(alpha: 0.12), Colors.white);

  /// Description displayed during registration and role selection.
  String get description {
    switch (this) {
      case UserRole.farmer:
        return 'Manage your farm, discover products, and connect with experts.';
      case UserRole.buyer:
        return 'Discover agricultural products and connect with farmers.';
      case UserRole.agent:
        return 'Register farmers and provide agricultural assistance.';
      case UserRole.supplier:
        return 'Provide agricultural inputs, seeds, fertilizers, and equipment.';
      case UserRole.trader:
        return 'Trade agricultural products and connect with producers and buyers.';
      case UserRole.expert:
        return 'Provide agricultural knowledge, consultations, and recommendations.';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.farmer:
        return Icons.agriculture_rounded;
      case UserRole.buyer:
        return Icons.shopping_basket_rounded;
      case UserRole.agent:
        return Icons.support_agent_rounded;
      case UserRole.supplier:
        return Icons.storefront_rounded;
      case UserRole.trader:
        return Icons.local_shipping_rounded;
      case UserRole.expert:
        return Icons.science_rounded;
    }
  }

  /// All supported mobile application roles.
  static List<UserRole> get mobileRoles => UserRole.values;

  /// Admin is intentionally excluded from mobile roles.
  bool get isMobileRole => true;

  bool get isFarmer => this == UserRole.farmer;
  bool get isBuyer => this == UserRole.buyer;
  bool get isAgent => this == UserRole.agent;
  bool get isSupplier => this == UserRole.supplier;
  bool get isTrader => this == UserRole.trader;
  bool get isExpert => this == UserRole.expert;

  /// Identify the actor's dashboard.
  String get dashboardKey => name;

  /// Whether this actor can manage agricultural products.
  bool get canManageProducts {
    return this == UserRole.farmer ||
        this == UserRole.supplier ||
        this == UserRole.trader;
  }

  /// Whether this actor can browse agricultural products.
  bool get canBrowseProducts => true;

  /// Whether this actor can access expert consultations.
  bool get canAccessExperts => true;

  /// Whether this actor can provide expert consultations.
  bool get canProvideExpertServices => this == UserRole.expert;

  /// Whether this actor can register or assist farmers.
  bool get canAssistFarmers => this == UserRole.agent;

  /// Whether this actor can manage supplier inventory.
  bool get canManageInventory => this == UserRole.supplier;

  /// Whether this actor can participate in agricultural trading.
  bool get canTrade =>
      this == UserRole.trader ||
      this == UserRole.farmer ||
      this == UserRole.buyer;

  /// Role-specific application permissions.
  List<String> get permissions {
    switch (this) {
      case UserRole.farmer:
        return [
          'browse_products',
          'create_product',
          'manage_own_products',
          'find_suppliers',
          'ask_expert',
          'manage_farm',
          'view_orders',
          'chat',
          'notifications',
        ];

      case UserRole.buyer:
        return [
          'browse_products',
          'search_products',
          'contact_farmers',
          'create_order_inquiry',
          'view_orders',
          'chat',
          'notifications',
        ];

      case UserRole.agent:
        return [
          'register_farmer',
          'view_assigned_farmers',
          'assist_farmer',
          'update_farmer_information',
          'follow_up_farmer',
          'chat',
          'notifications',
        ];

      case UserRole.supplier:
        return [
          'manage_inventory',
          'create_product',
          'update_own_product',
          'delete_own_product',
          'manage_product_availability',
          'receive_inquiries',
          'chat',
          'notifications',
        ];

      case UserRole.trader:
        return [
          'browse_products',
          'create_product',
          'manage_own_products',
          'manage_trading_listings',
          'contact_farmers',
          'contact_buyers',
          'create_order_inquiry',
          'chat',
          'notifications',
        ];

      case UserRole.expert:
        return [
          'manage_expert_profile',
          'view_consultation_requests',
          'answer_questions',
          'provide_consultation',
          'manage_consultations',
          'chat',
          'notifications',
        ];
    }
  }

  /// Check whether a role has a particular permission.
  bool hasPermission(String permission) {
    return permissions.contains(permission);
  }

  /// Safely convert a string into a UserRole.
  ///
  /// Supports values such as:
  /// farmer, Farmer, agricultural_agent, agricultural expert.
  static UserRole fromString(String value) {
    final normalized = value
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');

    switch (normalized) {
      case 'farmer':
        return UserRole.farmer;

      case 'buyer':
        return UserRole.buyer;

      case 'agent':
      case 'agricultural_agent':
        return UserRole.agent;

      case 'supplier':
        return UserRole.supplier;

      case 'trader':
      case 'agricultural_trader':
        return UserRole.trader;

      case 'expert':
      case 'agricultural_expert':
        return UserRole.expert;

      default:
        throw FormatException('Unsupported AgroLink user role: $value');
    }
  }

  /// Convert role to a value suitable for database storage.
  String toJson() => name;
}
