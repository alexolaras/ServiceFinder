import '../../features/service_categories/data/models/category_model.dart';

class MockCategories {
  MockCategories._();

  static const all = <CategoryModel>[
    CategoryModel(
      id: 'cat-001',
      name: 'Plumbing',
      description: 'Pipe repairs, installations and drain cleaning',
      emoji: '🔧',
      colorValue: 0xFF0F2A4A,
      providerCount: 18,
    ),
    CategoryModel(
      id: 'cat-002',
      name: 'Electrical',
      description: 'Wiring, outlets, panels and lighting',
      emoji: '⚡',
      colorValue: 0xFFF5A623,
      providerCount: 14,
    ),
    CategoryModel(
      id: 'cat-003',
      name: 'Cleaning',
      description: 'Home and office deep cleaning services',
      emoji: '🧹',
      colorValue: 0xFF2ECC8E,
      providerCount: 22,
    ),
    CategoryModel(
      id: 'cat-004',
      name: 'Gardening',
      description: 'Lawn care, planting and landscaping',
      emoji: '🌿',
      colorValue: 0xFF4CAF50,
      providerCount: 10,
    ),
    CategoryModel(
      id: 'cat-005',
      name: 'Painting',
      description: 'Interior and exterior painting services',
      emoji: '🎨',
      colorValue: 0xFFE8635A,
      providerCount: 12,
    ),
    CategoryModel(
      id: 'cat-006',
      name: 'Carpentry',
      description: 'Furniture assembly, repairs and custom woodwork',
      emoji: '🪚',
      colorValue: 0xFF8D6E63,
      providerCount: 9,
    ),
    CategoryModel(
      id: 'cat-007',
      name: 'Moving',
      description: 'Local and long-distance moving assistance',
      emoji: '📦',
      colorValue: 0xFF9C27B0,
      providerCount: 7,
    ),
    CategoryModel(
      id: 'cat-008',
      name: 'HVAC',
      description: 'Heating, ventilation and air conditioning',
      emoji: '❄️',
      colorValue: 0xFF00BCD4,
      providerCount: 8,
    ),
  ];
}
