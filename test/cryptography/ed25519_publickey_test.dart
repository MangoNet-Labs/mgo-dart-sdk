
import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:mgo/cryptography/ed25519_publickey.dart';

void main() {

  final TEST_CASES = [
	{
		"rawPublicKey": "UdGRWooy48vGTs0HBokIis5NK+DUjiWc9ENUlcfCCBE=",
		"mgoPublicKey": "AFHRkVqKMuPLxk7NBwaJCIrOTSvg1I4lnPRDVJXHwggR",
		"mgoAddress": "0xcce4c30c6ce166b9e926b2d3e4b710e903e2b40dcb12a5c88d2315e71b594f59"
	},
	{
		"rawPublicKey": "0PTAfQmNiabgbak9U/stWZzKc5nsRqokda2qnV2DTfg=",
		"mgoPublicKey": "AND0wH0JjYmm4G2pPVP7LVmcynOZ7EaqJHWtqp1dg034",
		"mgoAddress": "0xf4efec6aaa6b9a9ec214cde37d033fc86b9cf7e1d164735eeee88405ba799c8c"
	},
    {
      "rawPublicKey": "6L/l0uhGt//9cf6nLQ0+24Uv2qanX/R6tn7lWUJX1Xk=",
      "mgoPublicKey": "AOi/5dLoRrf//XH+py0NPtuFL9qmp1/0erZ+5VlCV9V5",
      "mgoAddress": "0x6602ecdc83c547ebc8c850c081fd32b30601dc8e21d6060db1dc3b4d92892eeb"
    },
  ];

  const VALID_KEY_BASE64 = 'Uz39UFseB/B38iBwjesIU1JZxY6y+TRL9P84JFw41W4=';

  const BASE64_KEY_BYTES = [
    180, 107, 26, 32, 169, 88, 248, 46, 88, 100, 108, 243, 255, 87, 146, 92, 42,
    147, 104, 2, 39, 200, 114, 145, 37, 122, 8, 37, 170, 238, 164, 236,
  ];

  group('Ed25519PublicKey', () {

    test('invalid', () {
      // public key length 33 is invalid for Ed25519
      expect(() {
        Ed25519PublicKey.fromBytes(Uint8List.fromList([
          3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
          0, 0, 0, 0, 0, 0, 0, 0, 0,
        ]));
      }, throwsArgumentError);

      expect(() {
        Ed25519PublicKey.fromBytes(Uint8List.fromList(utf8.encode('12345')));
      }, throwsArgumentError);
    });


    test('toBase64', () {
      final key = Ed25519PublicKey.fromString(VALID_KEY_BASE64);
      expect(key.toBase64() == VALID_KEY_BASE64, true);
      expect(key.toString() == VALID_KEY_BASE64, true);
    });

    test('toBuffer', () {
      final key = Ed25519PublicKey.fromString(VALID_KEY_BASE64);
      expect(key.toRawBytes().length == 32, true);
      expect(Ed25519PublicKey.fromBytes(key.toRawBytes()).equals(key), true);
    });

    test('toMgoAddress', () {
      final key = Ed25519PublicKey.fromBytes(BASE64_KEY_BYTES);
      expect(key.toMgoAddress() == '0x1f0ddb8e273c42e79d1ee3933a7c16ef0c9cdc20d72575eb8f6b6c76758078e2', true);
    });

    TEST_CASES.forEach((data) {
      final rawPublicKey = data["rawPublicKey"]!;
      final mgoPublicKey = data["mgoPublicKey"]!;
      final mgoAddress = data["mgoAddress"]!;

      test('toMgoAddress from base64 public key $mgoAddress', () {
        final key = Ed25519PublicKey.fromString(rawPublicKey);
        expect(key.toMgoAddress() == mgoAddress, true);
      });

		  test('toMgoPublicKey from base64 public key $mgoAddress', () {
        final key = Ed25519PublicKey.fromString(rawPublicKey);
        expect(key.toMgoPublicKey(), mgoPublicKey);
      });
    });

  });

}
