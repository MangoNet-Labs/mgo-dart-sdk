import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:mgo/mgo.dart';
import 'package:mgo/utils/hex.dart';

void main() {

  // Corresponding to the secret key above.
  const VALID_SECP256K1_PUBLIC_KEY = [
    2, 29, 21, 35, 7, 198, 183, 43, 14, 208, 65, 139, 14, 112, 205, 128, 231, 245,
    41, 91, 141, 134, 245, 114, 45, 63, 82, 19, 251, 210, 57, 79, 54,
  ];

  // Invalid public key with incorrect length
  final INVALID_SECP256K1_PUBLIC_KEY = Uint8List.fromList(List<int>.filled(32, 1));

  final SECP_TEST_CASES = [
    {
      "rawPublicKey": "AwTC3jVFRxXc3RJIFgoQcv486QdqwYa8vBp4bgSq0gsI",
      "mgoPublicKey": "AQMEwt41RUcV3N0SSBYKEHL+POkHasGGvLwaeG4EqtILCA==",
      "mgoAddress": "0x6948fb5a28678b42bc3b242a7cb8a903e53d8d12a68303c5695013d1e6d1e0c2"
    },
    {
      "rawPublicKey": "A1F2CtldIGolO92Pm9yuxWXs5E07aX+6ZEHAnSuKOhii",
      "mgoPublicKey": "AQNRdgrZXSBqJTvdj5vcrsVl7ORNO2l/umRBwJ0rijoYog==",
      "mgoAddress": "0x4adbab2e5b35b283a5dfa908c2a52d236f56ec0f3b92e57be5532c9be7f46a79"
    },
    {
      "rawPublicKey": "Ak5rsa5Od4T6YFN/V3VIhZ/azMMYPkUilKQwc+RiaId+",
      "mgoPublicKey": "AQJOa7GuTneE+mBTf1d1SIWf2szDGD5FIpSkMHPkYmiHfg==",
      "mgoAddress": "0x9ebfef387a5a7ba10dba7d987d0e0b776cba5cd6118ce8143e512952b26df086"
    },
    {
      "rawPublicKey": "A4XbJ3fLvV/8ONsnLHAW1nORKsoCYsHaXv9FK1beMtvY",
      "mgoPublicKey": "AQOF2yd3y71f/DjbJyxwFtZzkSrKAmLB2l7/RStW3jLb2A==",
      "mgoAddress": "0xcdd7e9f8677d8f0b1d82ce078da22f9cb25c318cf1cf24279cf54bfb13815c50"
    }
  ];

  group('Secp256k1PublicKey', () {
    test('invalid', () {
      expect(() {
        Secp256PublicKey.fromBytes(INVALID_SECP256K1_PUBLIC_KEY, SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
      }, throwsArgumentError);

      expect(() {
        final invalidPubKeyBase64 = base64Encode(INVALID_SECP256K1_PUBLIC_KEY);
        Secp256PublicKey.fromString(invalidPubKeyBase64, SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
      }, throwsArgumentError);

      expect(() {
        final wrongEncode = Hex.encode(VALID_SECP256K1_PUBLIC_KEY);
        Secp256PublicKey.fromString(wrongEncode, SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
      }, throwsFormatException);

      expect(() {
        Secp256PublicKey.fromString('12345', SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
      }, throwsFormatException);

    });

    test('toBase64', () {
      final pubKeyBase64 = base64Encode(VALID_SECP256K1_PUBLIC_KEY);
      final key = Secp256PublicKey.fromString(pubKeyBase64, SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
      expect(key.toBase64() == pubKeyBase64, true);
      expect(key.toString() == pubKeyBase64, true);
    });

    test('toBuffer', () {
      final pubKeyBase64 = base64Encode(VALID_SECP256K1_PUBLIC_KEY);
      final key = Secp256PublicKey.fromString(pubKeyBase64, SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
      expect(key.toRawBytes().length == 33, true);
      expect(Secp256PublicKey.fromBytes(key.toRawBytes(), SIGNATURE_SCHEME_TO_FLAG.Secp256k1).equals(key), true);
    });

    SECP_TEST_CASES.forEach((data) {
      final rawPublicKey = data["rawPublicKey"]!;
      final mgoPublicKey = data["mgoPublicKey"]!;
      final mgoAddress = data["mgoAddress"]!;

      test('toMgoAddress from base64 public key $mgoAddress}', () {
        final key = Secp256PublicKey.fromString(rawPublicKey, SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
        expect(key.toMgoAddress() == mgoAddress, true);
      });


      test("toMgoPublicKey from base64 public key $mgoAddress", () {
        final key = Secp256PublicKey.fromString(rawPublicKey, SIGNATURE_SCHEME_TO_FLAG.Secp256k1);
        expect(key.toMgoPublicKey(), mgoPublicKey);
      });

    });

  });

}
