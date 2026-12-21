import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kudu/core/utils/referral_code.dart';

void main() {
  test('normalises referral codes like the API', () {
    expect(normalizeReferralCode(' rep-1042 '), 'REP-1042');
    expect(normalizeReferralCode('rep 10 42'), 'REP1042');
    expect(normalizeReferralCode(null), '');
  });

  test('upper-cases as the vendor types', () {
    final out = referralCodeFormatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: 'rep-1', selection: TextSelection.collapsed(offset: 5)),
    );
    expect(out.text, 'REP-1');
    expect(out.selection.baseOffset, 5);
  });
}
