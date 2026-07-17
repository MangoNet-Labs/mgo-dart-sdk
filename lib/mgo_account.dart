
import 'dart:typed_data';

import 'package:mgo/cryptography/ed25519_keypair.dart';
import 'package:mgo/cryptography/helper.dart';
import 'package:mgo/cryptography/keypair.dart';
import 'package:mgo/cryptography/secp256k1_keypair.dart';
import 'package:mgo/cryptography/secp256r1_keypair.dart';
import 'package:mgo/cryptography/mnemonics.dart' as mnemonic;
import 'package:mgo/cryptography/signature.dart';
import 'package:mgo/signers/signer_with_provider.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/utils/hex.dart';
import 'package:mgo/utils/mgons.dart';

class MgoAccount {
  late final Keypair _keypair;

  Keypair get keyPair => _keypair;

  MgoAccount(Keypair keypair) {
    _keypair = keypair;
  }

  factory MgoAccount.secp256k1Account() {
    return MgoAccount(Secp256k1Keypair());
  }

  factory MgoAccount.secp256r1Account() {
    return MgoAccount(Secp256r1Keypair());
  }

  factory MgoAccount.ed25519Account() {
    return MgoAccount(Ed25519Keypair());
  }

  factory MgoAccount.fromMnemonics(String mnemonics, SignatureScheme scheme,
      {int accountIndex = 0, int addressIndex = 0, int changeIndex = 0}) {
    MgoAccount account;
    switch (scheme) {
      case SignatureScheme.Secp256k1:
        account = MgoAccount(Secp256k1Keypair.fromMnemonics(
          mnemonics,
          accountIndex: accountIndex,
          addressIndex: addressIndex,
          changeIndex: changeIndex,
        ));
        break;
      case SignatureScheme.Secp256r1:
        account = MgoAccount(Secp256r1Keypair.fromMnemonics(
          mnemonics,
          accountIndex: accountIndex,
          addressIndex: addressIndex,
          changeIndex: changeIndex,
        ));
        break;
      case SignatureScheme.Ed25519:
        account = MgoAccount(Ed25519Keypair.fromMnemonics(
          mnemonics,
          accountIndex: accountIndex,
          addressIndex: addressIndex,
          changeIndex: changeIndex,
        ));
        break;
      default:
        throw ArgumentError('Undefined SignatureScheme $scheme');
    }
    return account;
  }

  factory MgoAccount.fromPrivateKey(String privateKey, [SignatureScheme? scheme]) {
    String sk = privateKey;
    SignatureScheme? se = scheme;
    if (privateKey.startsWith('mgoprivkey')) {
      final (scheme, privKey) = decodeMgoPrivateKey(privateKey);
      se = scheme;
      sk = Hex.encode(privKey);
    }

    final privateKeyHex = Hex.trimHex(Hex.prefixHex(sk));
    if (privateKeyHex.length != 64 && privateKeyHex.length != 128) {
      throw ArgumentError("Invalid private key length ${privateKeyHex.length}");
    }
    MgoAccount account;
    switch (se) {
      case SignatureScheme.Secp256k1:
        account = MgoAccount(
            Secp256k1Keypair.fromSecretKey(Hex.decode(privateKeyHex)));
        break;
      case SignatureScheme.Secp256r1:
        account = MgoAccount(
            Secp256r1Keypair.fromSecretKey(Hex.decode(privateKeyHex)));
        break;
      case SignatureScheme.Ed25519:
        account =
            MgoAccount(Ed25519Keypair.fromSecretKey(Hex.decode(privateKeyHex)));
        break;
      default:
        throw ArgumentError('Undefined SignatureScheme $se');
    }
    return account;
  }

  /// Bech32 encoded string starting with `mgoprivkey`.
  @Deprecated('Use fromPrivateKey() instead')
  factory MgoAccount.fromPrivKey(String privateKey) {
    final (scheme, privKey) = decodeMgoPrivateKey(privateKey);
    return MgoAccount.fromPrivateKey(Hex.encode(privKey), scheme);
  }

  static String generateMnemonic({int strength = 128 }) {
    return mnemonic.generateMnemonic(strength: strength);
  }

  static bool isValidMnemonics(String mnemonics) {
    return mnemonic.isValidMnemonics(mnemonics);
  }

  static bool isValidAddress(String address) {
    return RegExp(r"^0x[A-Fa-f0-9]{64}$").hasMatch(address);
  }

  static bool isValidMgoNS(String name) {
    return isValidMgoNSName(name);
  }

  Uint8List getSecretKey() {
    return _keypair.getSecretKey();
  }

  @Deprecated('Use privateKey() instead')
  String privateKeyHex() {
    return Hex.encode(getSecretKey());
  }

  /// This returns the Bech32 secret key string for this keypair.
  String privateKey() {
    return encodeMgoPrivateKey(_keypair.getSecretKey(), _keypair.getKeyScheme());
  }

  Uint8List getPublicKey() {
    return _keypair.getPublicKey().toRawBytes();
  }

  MgoAddress getAddress() {
    return _keypair.getPublicKey().toMgoAddress();
  }

  SignaturePubkeyPair signData(Uint8List data) {
    return SignaturePubkeyPair(
      _keypair.getKeyScheme(),
      _keypair.signData(data),
      pubKey: _keypair.getPublicKey()
    );
  }

  bool verify(Uint8List data, SignaturePubkeyPair signature) {
    bool success = _keypair.verify(data, signature.signature, signature.pubKey!.toRawBytes());
    return success;
  }
}