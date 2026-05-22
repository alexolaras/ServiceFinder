import 'dart:async';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../storage/local_storage.dart';

class LocaleCubit extends Cubit<Locale?> {
  static const _kUserLanguage = 'user_language';
  static const _kAutoDetected = 'locale_auto_detected';
  static const supportedLocales = <Locale>[Locale('en'), Locale('ro')];
  static const fallbackLocale = Locale('en');

  final LocalStorage _storage;

  LocaleCubit(this._storage) : super(null);

  String? get userOverride => _storage.getString(_kUserLanguage);

  Future<void> bootstrap() async {
    final stored = _storage.getString(_kUserLanguage);
    if (stored != null && _isSupported(stored)) {
      emit(Locale(stored));
      return;
    }

    final device = _resolveDeviceLocale();
    if (device != null) {
      emit(device);
      if (_storage.getBool(_kAutoDetected) != true) {
        await _storage.setBool(_kAutoDetected, true);
      }
      return;
    }

    if (_storage.getBool(_kAutoDetected) != true) {
      final geo = await _resolveByGeo();
      await _storage.setBool(_kAutoDetected, true);
      if (geo != null) {
        emit(geo);
        return;
      }
    }

    emit(fallbackLocale);
  }

  Future<void> setLanguage(String? code) async {
    if (code == null) {
      await _storage.remove(_kUserLanguage);
      emit(_resolveDeviceLocale() ?? fallbackLocale);
      return;
    }
    if (!_isSupported(code)) return;
    await _storage.setString(_kUserLanguage, code);
    emit(Locale(code));
  }

  Locale? _resolveDeviceLocale() {
    for (final locale in PlatformDispatcher.instance.locales) {
      if (_isSupported(locale.languageCode)) {
        return Locale(locale.languageCode);
      }
    }
    return null;
  }

  Future<Locale?> _resolveByGeo() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      ).timeout(const Duration(seconds: 3));
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) return null;
      final country = placemarks.first.isoCountryCode?.toUpperCase();
      if (country == 'MD' || country == 'RO') return const Locale('ro');
      return fallbackLocale;
    } catch (_) {
      return null;
    }
  }

  bool _isSupported(String code) =>
      supportedLocales.any((l) => l.languageCode == code);
}
