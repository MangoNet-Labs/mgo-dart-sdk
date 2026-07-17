
import 'dart:math';
import 'dart:typed_data';
import 'package:pointycastle/api.dart' show KeyParameter;
import 'package:pointycastle/random/fortuna_random.dart';
import 'package:pointycastle/src/utils.dart' as utils;
import 'package:mgo/cryptography/signature.dart';
import 'package:mgo/mgo.dart';
import 'package:mgo/utils/bech32/bech32.dart';

Uint8List encodeBigInt(BigInt? number) => utils.encodeBigInt(number);

Uint8List encodeBigIntAsUnsigned(BigInt number) => utils.encodeBigIntAsUnsigned(number);

BigInt decodeBigIntToUnsigned(List<int> magnitude) => utils.decodeBigIntWithSign(1, magnitude);

Uint8List padLeftUint8List(Uint8List data, [int len = 32]) {
  assert(data.length <= len);
  if (data.length == len) return data;

  return Uint8List(len)..setRange(len - data.length, len, data);
}

FortunaRandom getRandom() {
  final secureRandom = FortunaRandom();
  final seedSource = Random.secure();
  final seeds = <int>[];
  for (int i = 0; i < 32; i++) {
    seeds.add(seedSource.nextInt(256));
  }
  secureRandom.seed(KeyParameter(Uint8List.fromList(seeds)));
  return secureRandom;
}

const PRIVATE_KEY_SIZE = 32;
const MGO_PRIVATE_KEY_PREFIX = 'mgoprivkey';

/// This returns an ParsedKeypair object based by validating the
/// 33-byte Bech32 encoded string starting with `mgoprivkey`, and
/// parse out the signature scheme and the private key in bytes.
(SignatureScheme, Uint8List) decodeMgoPrivateKey(String value) {
  final result = bech32.decode(value);
	if (result.hrp != MGO_PRIVATE_KEY_PREFIX) {
		throw ArgumentError('Invalid private key prefix');
	}
	final extendedSecretKey = bech32.fromWords(result.data);
	final signatureScheme = SIGNATURE_SCHEME_TO_FLAG.flagToScheme(extendedSecretKey[0]);
	final secretKey = Uint8List.fromList(extendedSecretKey.sublist(1));
	return (signatureScheme, secretKey);
}

/// This returns a Bech32 encoded string starting with `mgoprivkey`,
/// encoding 33-byte `flag || bytes` for the given the 32-byte private
/// key and its signature scheme.
String encodeMgoPrivateKey(Uint8List bytes, SignatureScheme scheme) {
	if (bytes.length != PRIVATE_KEY_SIZE) {
		throw ArgumentError('Invalid bytes length');
	}
	final flag = SIGNATURE_SCHEME_TO_FLAG.schemeToFlag(scheme);
	final privKeyBytes = Uint8List(bytes.length + 1);
	privKeyBytes.setAll(0, [flag]);
	privKeyBytes.setAll(1, bytes);
	return bech32.encode(Bech32(MGO_PRIVATE_KEY_PREFIX, bech32.toWords(privKeyBytes)));
}
