import 'dart:convert';
import 'dart:typed_data';

import 'package:mgo/cryptography/ed25519_publickey.dart';
import 'package:mgo/cryptography/helper.dart';
import 'package:mgo/cryptography/keypair.dart';
import 'package:mgo/cryptography/signature.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/utils/hex.dart';
import 'package:mgo/utils/sha.dart';
import 'package:mgo/zklogin/utils.dart';

class ZkLoginPublicIdentifier with PublicKey {
  late BigInt _bn;

  ZkLoginPublicIdentifier._(BigInt bn) {
    _bn = bn;
  }

  factory ZkLoginPublicIdentifier.fromBytes(Uint8List publicKey) {
    return ZkLoginPublicIdentifier._(decodeBigIntToUnsigned(publicKey));
  }

  @override
  bool equals(PublicKey publicKey) {
    return _bn == (publicKey as ZkLoginPublicIdentifier)._bn;
  }

  @override
  Uint8List toRawBytes() {
    Uint8List buffer = encodeBigIntAsUnsigned(_bn);
    return buffer;
  }

  @override
  int flag() {
    return SIGNATURE_SCHEME_TO_FLAG.ZkLogin;
  }

  @override
  String toBase64() {
    return base64Encode(toRawBytes());
  }

  @override
  String toMgoAddress() {
    final tmp = Uint8List(PUBLIC_KEY_SIZE + 1);
    tmp[0] = SIGNATURE_SCHEME_TO_FLAG.ZkLogin;
    tmp.setAll(1, toRawBytes());
    final publicKey = Hex.encode(keccak256(tmp));
    return normalizeMgoAddress(publicKey.substring(0, MGO_ADDRESS_LENGTH * 2));
  }

  /// Verifies that the signature is valid for for the provided PersonalMessage
  @override
  bool verify(Uint8List data, Uint8List signature) {
    throw Exception('does not support');
  }
}

ZkLoginPublicIdentifier toZkLoginPublicIdentifier(
    BigInt addressSeed, String iss) {
  // Consists of iss_bytes_len || iss_bytes || padded_32_byte_address_seed.
  Uint8List addressSeedBytesBigEndian = toPaddedBigEndianBytes(addressSeed, 32);
  List<int> issBytes = utf8.encode(iss);
  Uint8List tmp =
      Uint8List(1 + issBytes.length + addressSeedBytesBigEndian.length);
  tmp[0] = issBytes.length;
  tmp.setAll(1, issBytes);
  tmp.setAll(1 + issBytes.length, addressSeedBytesBigEndian);
  return ZkLoginPublicIdentifier._(decodeBigIntToUnsigned(tmp));
}
