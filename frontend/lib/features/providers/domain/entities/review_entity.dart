import 'package:equatable/equatable.dart';

/// Domain entity representing a review for a provider.
class ReviewEntity extends Equatable {
  final String id;
  final String userName;
  final String? userAvatar;
  final double rating;
  final DateTime date;
  final String comment;

  const ReviewEntity({
    required this.id,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.date,
    required this.comment,
  });

  @override
  List<Object?> get props => [id, userName, userAvatar, rating, date, comment];
}
