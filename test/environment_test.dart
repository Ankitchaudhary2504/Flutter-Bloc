import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_master_bloc/api/config.dart';

void main() {
  test('Config.baseUrl is a valid, non-empty URL', () {
    expect(Config.baseUrl, isNotEmpty);
    expect(Uri.tryParse(Config.baseUrl)?.hasAuthority, isTrue);
  });
}
