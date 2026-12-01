enum ProductCategory {
  cereals,
  pulses,
  vegetables,
  fruits,
  coffee,
  livestock,
  dairy,
  poultry,
  honey,
  spices,
  oilseeds,
  other,
}

extension ProductCategoryExtension on ProductCategory {
  String get label {
    switch (this) {
      case ProductCategory.cereals:
        return 'Cereals';

      case ProductCategory.pulses:
        return 'Pulses';

      case ProductCategory.vegetables:
        return 'Vegetables';

      case ProductCategory.fruits:
        return 'Fruits';

      case ProductCategory.coffee:
        return 'Coffee';

      case ProductCategory.livestock:
        return 'Livestock';

      case ProductCategory.dairy:
        return 'Dairy Products';

      case ProductCategory.poultry:
        return 'Poultry';

      case ProductCategory.honey:
        return 'Honey';

      case ProductCategory.spices:
        return 'Spices';

      case ProductCategory.oilseeds:
        return 'Oilseeds';

      case ProductCategory.other:
        return 'Other';
    }
  }
}
