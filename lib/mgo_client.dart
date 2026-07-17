
import 'dart:typed_data';

import 'package:mgo/builder/transaction.dart';
import 'package:mgo/models/dev_inspect_results.dart';
import 'package:mgo/rpc/client.dart';
import 'package:mgo/signers/signer_with_provider.dart';
import 'package:mgo/mgo_account.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/types/transactions.dart';

class MgoClient extends SignerWithProvider {
  late MgoAccount? _account;

  MgoClient(
    String endpoint, {
    MgoAccount? account,
    RequestOptions? options
  }): super(
    endpoint: endpoint,
    options: options
  ) {
    _account = account;
  }

  MgoAccount? get account => _account;

  @override
  void setSigner(MgoAccount signer) {
    _account = signer;
  }

  @override
  MgoAddress getAddress() {
    if (_account == null) {
      throw ArgumentError("Please call setSigner method first", "signer");
    }
    return _account!.getAddress();
  }

  @override
  SignaturePubkeyPair signData(Uint8List data) {
    if (_account == null) {
      throw ArgumentError("Please call setSigner method first", "signer");
    }
    return _account!.signData(data);
  }

  Future<MgoTransactionBlockResponse> signAndExecuteTransactionBlock(
    MgoAccount signer,
    Transaction transaction,
    {
      BuildOptions? options,
      MgoTransactionBlockResponseOptions? responseOptions,
      @Deprecated('requestType will be ignored by JSON RPC in the future')
      ExecuteTransaction requestType = ExecuteTransaction.WaitForEffectsCert
    }
  ) async {
    options ??= BuildOptions(client: this);
    options.client ??= this;
    transaction.setSenderIfNotSet(signer.getAddress());
    final transactionBytes = await transaction.build(options);
    final signWithBytes = signer.keyPair.signTransactionBlock(transactionBytes);
    return await executeTransactionBlock(
      signWithBytes.bytes,
      [signWithBytes.signature],
      options: responseOptions,
      requestType: requestType
    );
  }

  Future<DevInspectResults> devInspectTransactionBlock(
    String sender,
    Transaction transaction, {
      BigInt? gasPrice,
      String? epoch
    }
  ) async {
    transaction.setSenderIfNotSet(sender);
    final txBytes = await transaction.build(
      BuildOptions(client: this, onlyTransactionKind: true)
    );
    final result = await devInspectTransaction(
      sender,
      txBytes,
      gasPrice: gasPrice,
      epoch: epoch
    );
    return result;
  }


}