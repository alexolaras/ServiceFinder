import '../../features/auth/data/models/user_model.dart';

class MockUser {
  MockUser._();

  static const current = UserModel(
    id: 'user-001',
    name: 'Alex',
    email: 'alex.olaras11@gmail.com',
    phone: '+373 69 123 456',
    avatarUrl:
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop&crop=face',
  );
}
