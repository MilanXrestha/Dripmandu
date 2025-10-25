enum ProductType {
  all,
  featured,
  newArrival,
  topRated,
  bestDeal,
}

extension ProductTypeExtension on ProductType {
  String get name {
    switch (this) {
      case ProductType.all: return 'all';
      case ProductType.featured: return 'featured';
      case ProductType.newArrival: return 'new_arrival';
      case ProductType.topRated: return 'top_rated';
      case ProductType.bestDeal: return 'best_deal';
    }
  }

  static ProductType fromString(String value) {
    switch (value) {
      case 'featured': return ProductType.featured;
      case 'new_arrival': return ProductType.newArrival;
      case 'top_rated': return ProductType.topRated;
      case 'best_deal': return ProductType.bestDeal;
      default: return ProductType.all;
    }
  }
}