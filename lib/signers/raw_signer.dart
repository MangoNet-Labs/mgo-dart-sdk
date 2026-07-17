
import 'dart:typed_data';

import 'package:mgo/cryptography/keypair.dart';
import 'package:mgo/signers/signer_with_provider.dart';
import 'package:mgo/signers/txn_data_serializers/txn_data_serializer.dart';
import 'package:mgo/mgo_account.dart';
import 'package:mgo/types/common.dart';

class RawSigner extends SignerWithProvider {
  late final Keypair _keypair;

  RawSigner(
    Keypair keypair,
    {String? endpoint,
    TxnDataSerializer? serializer}
  ): super(endpoint: endpoint ?? '', serializer: serializer) {
    _keypair = keypair;
  }

  @override
  void setSigner(MgoAccount signer) {
    _keypair = signer.keyPair;
  }

  @override
  MgoAddress getAddress() {
    return _keypair.getPublicKey().toMgoAddress();
  }

  @override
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
