import 'package:discscanner/services/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Eingefügte Schlüssel werden bereinigt', () {
    expect(normalizeApiKey('  eyJabc.def-ghi\n'), 'eyJabc.def-ghi');
    expect(normalizeApiKey('Bearer eyJabc.def'), 'eyJabc.def');
    expect(normalizeApiKey('„eyJabc.def“'), 'eyJabc.def');
    expect(normalizeApiKey('API-Lesezugriffstoken: eyJabc.def'), 'eyJabc.def');
    expect(normalizeApiKey('API-Schlüssel 1234567890abcdef'), '1234567890abcdef');
    expect(normalizeApiKey('AIzaSyD-abc_123'), 'AIzaSyD-abc_123');
  });
}
