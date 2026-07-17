import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:mgo/mgo.dart';
import 'package:mgo/utils/hex.dart';

void main() {

  // Corresponding to the secret key above.
  const VALID_SECP256R1_PUBLIC_KEY = [
    2, 39, 50, 43, 58, 137, 26, 10, 40, 13, 107, 193, 251, 44, 187, 35, 210, 143,
    84, 144, 111, 214, 64, 127, 95, 116, 31, 109, 239, 87, 98, 96, 154,
  ];

  // Invalid public key with incorrect length
  final INVALID_SECP256R1_PUBLIC_KEY = Uint8List.fromList(List<int>.filled(32, 1));

  final SECP_TEST_CASES = [
    {
      "rawPublicKey": "A8Ju2r5X3EZ3aYuZzH+Ofs6cd1j2WOwY7lhoJQenulBl",
      "mgoPublicKey": "AgPCbtq+V9xGd2mLmcx/jn7OnHdY9ljsGO5YaCUHp7pQZQ==",
      "mgoAddress": "0x18f7413850497106000abbbd75c17a6b2f3c1ef351cd69c863774b6400c0f849"
    }
  ];

  group('Secp256r1PublicKey', () {
    test('invalid', () {
      expect(() {
        Secp256PublicKey.fromBytes(INVALID_SECP256R1_PUBLIC_KEY, SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
      }, throwsArgumentError);

      expect(() {
        final invalidPubKeyBase64 = base64Encode(INVALID_SECP256R1_PUBLIC_KEY);
        Secp256PublicKey.fromString(invalidPubKeyBase64, SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
      }, throwsArgumentError);

      expect(() {
        final wrongEncode = Hex.encode(VALID_SECP256R1_PUBLIC_KEY);
        Secp256PublicKey.fromString(wrongEncode, SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
      }, throwsFormatException);

      expect(() {
        Secp256PublicKey.fromString('12345', SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
      }, throwsFormatException);

    });

    test('toBase64', () {
      final pubKeyBase64 = base64Encode(VALID_SECP256R1_PUBLIC_KEY);
      final key = Secp256PublicKey.fromString(pubKeyBase64, SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
      expect(key.toBase64() == pubKeyBase64, true);
      expect(key.toString() == pubKeyBase64, true);
    });

    test('toBuffer', () {
      final pubKeyBase64 = base64Encode(VALID_SECP256R1_PUBLIC_KEY);
      final key = Secp256PublicKey.fromString(pubKeyBase64, SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
      expect(key.toRawBytes().length == 33, true);
      expect(Secp256PublicKey.fromBytes(key.toRawBytes(), SIGNATURE_SCHEME_TO_FLAG.Secp256r1).equals(key), true);
    });

    SECP_TEST_CASES.forEach((data) {
      final rawPublicKey = data["rawPublicKey"]!;
      final mgoPublicKey = data["mgoPublicKey"]!;
      final mgoAddress = data["mgoAddress"]!;

      test('toMgoAddress from base64 public key $mgoAddress}', () {
        final key = Secp256PublicKey.fromString(rawPublicKey, SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
        expect(key.toMgoAddress() == mgoAddress, true);
      });

      test("toMgoPublicKey from base64 public key $mgoAddress", () {
        final key = Secp256PublicKey.fromString(rawPublicKey, SIGNATURE_SCHEME_TO_FLAG.Secp256r1);
        expect(key.toMgoPublicKey(), mgoPublicKey);
      });
    });

  });

}
