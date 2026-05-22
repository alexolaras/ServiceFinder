import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

class Validators {
  const Validators._();

  static FormFieldValidator<String> email(AppLocalizations l10n) {
    return (value) {
      if (value == null || value.isEmpty) {
        return l10n.validator_email_required;
      }
      final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!regex.hasMatch(value)) {
        return l10n.validator_email_invalid;
      }
      return null;
    };
  }

  static FormFieldValidator<String> password(AppLocalizations l10n) {
    return (value) {
      if (value == null || value.isEmpty) {
        return l10n.validator_password_required;
      }
      if (value.length < 8) {
        return l10n.validator_password_min_length;
      }
      return null;
    };
  }

  static FormFieldValidator<String> required(
    AppLocalizations l10n, {
    String? fieldName,
  }) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return fieldName != null
            ? l10n.validator_required(fieldName)
            : l10n.validator_required_default;
      }
      return null;
    };
  }

  static FormFieldValidator<String> phone(AppLocalizations l10n) {
    return (value) {
      if (value == null || value.isEmpty) {
        return l10n.validator_phone_required;
      }
      final regex = RegExp(r'^\+?[\d\s\-]{7,15}$');
      if (!regex.hasMatch(value)) {
        return l10n.validator_phone_invalid;
      }
      return null;
    };
  }
}
