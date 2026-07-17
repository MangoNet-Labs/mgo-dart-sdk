import 'package:test/test.dart';
import 'package:mgo/mgo.dart';

void main() {
  test('test extractClaimValue', () async {
    final result = extractClaimValue(
      Claim(
        value: 'yJpc3MiOiJodHRwczovL2FjY291bnRzLmdvb2dsZS5jb20iLC',
        indexMod4: 1,
      ),
      'iss',
    );
    final isValid = result == 'https://accounts.google.com';
    expect(isValid, true);
  });
}
