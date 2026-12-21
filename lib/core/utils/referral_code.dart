import 'package:flutter/services.dart';

/// Field-rep referral codes for vendor signup (Kudumart-API docs/crm-rep-api.md).
/// " rep-1042 " -> "REP-1042", matching how the API normalises codes.
String normalizeReferralCode(String? value) =>
    (value ?? '').trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

/// Upper-cases as the vendor types, so the code reads the way the rep shared it.
final referralCodeFormatter = TextInputFormatter.withFunction(
  (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
);
