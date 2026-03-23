import 'package:equatable/equatable.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileFetchRequested extends ProfileEvent {
  const ProfileFetchRequested();
}

class ProfileUpdateRequested extends ProfileEvent {
  final String? name;
  final String? phone;
  final String? address;

  const ProfileUpdateRequested({this.name, this.phone, this.address});

  @override
  List<Object?> get props => [name, phone, address];
}
