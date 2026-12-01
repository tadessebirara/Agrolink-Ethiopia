import 'package:flutter/material.dart';

enum UserRole {
  farmer,
  agent,
  supplier,
  trader,
  expert,
  buyer;

  String get label {
    switch (this) {
      case UserRole.farmer:
        return 'Farmer';
      case UserRole.agent:
        return 'Field Agent';
      case UserRole.supplier:
        return 'Supplier';
      case UserRole.trader:
        return 'Trader';
      case UserRole.expert:
        return 'Agricultural Expert';
      case UserRole.buyer:
        return 'Buyer';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.farmer:
        return 'Farmer';
      case UserRole.agent:
        return 'Agent';
      case UserRole.supplier:
        return 'Supplier';
      case UserRole.trader:
        return 'Trader';
      case UserRole.expert:
        return 'Expert';
      case UserRole.buyer:
        return 'Buyer';
    }
  }

  String get description {
    switch (this) {
      case UserRole.farmer:
        return 'Grow crops, raise livestock, sell produce, get expert advice';
      case UserRole.agent:
        return 'Support farmers, manage field operations, coordinate with experts';
      case UserRole.supplier:
        return 'Sell seeds, fertilizers, equipment, and farm inputs';
      case UserRole.trader:
        return 'Buy and sell agricultural products, connect farmers to markets';
      case UserRole.expert:
        return 'Provide professional agricultural advice and consultations';
      case UserRole.buyer:
        return 'Purchase agricultural products directly from farmers and traders';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.farmer:
        return Icons.agriculture_rounded;
      case UserRole.agent:
        return Icons.support_agent_rounded;
      case UserRole.supplier:
        return Icons.storefront_rounded;
      case UserRole.trader:
        return Icons.local_shipping_rounded;
      case UserRole.expert:
        return Icons.science_rounded;
      case UserRole.buyer:
        return Icons.shopping_basket_rounded;
    }
  }

  Color get color {
    switch (this) {
      case UserRole.farmer:
        return const Color(0xFF23834A);
      case UserRole.agent:
        return const Color(0xFF238C91);
      case UserRole.supplier:
        return const Color(0xFFE69A24);
      case UserRole.trader:
        return const Color(0xFF2878B5);
      case UserRole.expert:
        return const Color(0xFF8B65B5);
      case UserRole.buyer:
        return const Color(0xFFB87942);
    }
  }

  Color get lightColor {
    switch (this) {
      case UserRole.farmer:
        return const Color(0xFFE7F5E9);
      case UserRole.agent:
        return const Color(0xFFE0F4F5);
      case UserRole.supplier:
        return const Color(0xFFFFF3DE);
      case UserRole.trader:
        return const Color(0xFFE7F1FB);
      case UserRole.expert:
        return const Color(0xFFF1EAF9);
      case UserRole.buyer:
        return const Color(0xFFF5ECE3);
    }
  }

  List<String> get permissions {
    switch (this) {
      case UserRole.farmer:
        return [
          'create_products',
          'ask_experts',
          'view_suppliers',
          'chat_with_anyone',
          'view_marketplace',
          'manage_farm_profile',
        ];
      case UserRole.agent:
        return [
          'view_farmers',
          'create_farmer_reports',
          'chat_with_farmers',
          'chat_with_experts',
          'schedule_visits',
          'view_dashboard_analytics',
        ];
      case UserRole.supplier:
        return [
          'manage_inventory',
          'create_product_listings',
          'chat_with_buyers',
          'chat_with_farmers',
          'view_orders',
          'manage_pricing',
        ];
      case UserRole.trader:
        return [
          'browse_marketplace',
          'create_buy_orders',
          'chat_with_farmers',
          'chat_with_suppliers',
          'manage_trades',
          'view_market_analytics',
        ];
      case UserRole.expert:
        return [
          'answer_questions',
          'schedule_consultations',
          'chat_with_farmers',
          'chat_with_agents',
          'manage_expert_profile',
          'view_consultation_history',
        ];
      case UserRole.buyer:
        return [
          'browse_products',
          'place_orders',
          'chat_with_farmers',
          'chat_with_traders',
          'chat_with_suppliers',
          'track_deliveries',
        ];
    }
  }

  static UserRole fromString(String role) {
    return UserRole.values.firstWhere(
      (r) => r.name == role.toLowerCase(),
      orElse: () => UserRole.farmer,
    );
  }
}