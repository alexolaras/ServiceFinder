import 'package:equatable/equatable.dart';

class ReplaceAvailabilityParams extends Equatable {
  final Map<String, List<String>> availability;

  const ReplaceAvailabilityParams({required this.availability});

  Map<String, dynamic> toJson() => {
        'availability': availability,
      };

  @override
  List<Object?> get props => [availability];
}
