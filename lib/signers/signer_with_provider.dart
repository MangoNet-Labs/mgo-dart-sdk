import 'dart:convert';
import 'dart:typed_data';

import 'package:mgo/cryptography/keypair.dart';
import 'package:mgo/cryptography/signature.dart';
import 'package:mgo/multisig/multsig_publickey.dart';
import 'package:mgo/providers/json_rpc_provider.dart';
import 'package:mgo/rpc/client.dart';
import 'package:mgo/signers/txn_data_serializers/rpc_txn_data_serializer.dart';
import 'package:mgo/signers/txn_data_serializers/txn_data_serializer.dart';
import 'package:mgo/mgo_account.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/types/objects.dart';
import 'package:mgo/types/transactions.dart';
import 'package:mgo/utils/sha.dart';

/// Pair of signature and corresponding public key
class SignaturePubkeyPair {
  SignatureScheme signatureScheme;
  Uint8List signature;
  PublicKey? pubKey;
  Map<String, dynamic>? zkLogin;
  MultiSigStruct? multisig;

  SignaturePubkeyPair(
    this.signatureScheme,
    this.signature, {
    this.pubKey,
    this.zkLogin,
    this.multisig,
  });
}

// This is currently hardcoded with [IntentScope::TransactionData = 0, Version::V0 = 0, AppId::Mgo = 0]
const INTENT_BYTES = [0, 0, 0];

abstract class SignerWithProvider with JsonRpcProvider {
  late final JsonRpcClient rpcClient;
  late final TxnDataSerializer serializer;

  SignerWithProvider({
    required String endpoint,
    RequestOptions? options,
    TxnDataSerializer? serializer,
  }) {
    rpcClient = JsonRpcClient(endpoint, options: options);
    this.serializer = serializer ?? RpcTxnDataSerializer(endpoint);
  }

  @override
  JsonRpcClient get client => rpcClient;

  void setSigner(MgoAccount signer);

  MgoAddress getAddress();

  SignaturePubkeyPair signData(Uint8List data);

  /// Sign a transaction and submit to the Fullnode for execution. Only exists on Fullnode
  Future<MgoExecuteTransactionResponse> signAndExecuteTransaction({
    required Uint8List transaction,
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final intentMessage = <int>[];
    intentMessage.addAll(INTENT_BYTES);
    intentMessage.addAll(transaction);
    final digest = keccak256(intentMessage);
    final sig = signData(digest);
    return await executeTransaction(
      txnBytes: transaction,
      signatureScheme: sig.signatureScheme,
      signature: sig.signature,
      pubkey: sig.pubKey!,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> signAndExecuteSignableTransaction({
    required SignableTransaction transaction,
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    switch (transaction.kind) {
      case UnserializedSignableTransaction.bytes:
        return await signAndExecuteTransaction(
          transaction: Uint8List.fromList(transaction.data),
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.moveCall:
        return executeMoveCall(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.transferMgo:
        return transferMgo(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.transferObject:
        return transferObject(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.pay:
        return pay(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.payMgo:
        return payMgo(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.payAllMgo:
        return payAllMgo(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.publish:
        return publish(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.addStake:
        return addStake(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.withdrawStake:
        return withdrawStake(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.splitCoin:
        return splitCoin(
          transaction.data,
          options: options,
          requestType: requestType,
        );
      case UnserializedSignableTransaction.splitCoinEqual:
        return splitCoinEqual(
          transaction.data,
          options: options,
          requestType: requestType,
        );
    }
  }

  Future<DryRunTransactionBlockResponse> dryRunTransaction<T>(
    T tx, {
    String? signerAddress,
  }) async {
    final address = signerAddress ?? getAddress();
    Uint8List dryRunTxBytes;
    if (tx is Uint8List) {
      dryRunTxBytes = tx;
    } else if (tx is MoveCallTransaction) {
      dryRunTxBytes = await serializer.newMoveCall(address, tx);
    } else if (tx is PayTransaction) {
      dryRunTxBytes = await serializer.newPay(address, tx);
    } else if (tx is PayAllMgoTransaction) {
      dryRunTxBytes = await serializer.newPayAllMgo(address, tx);
    } else if (tx is PayMgoTransaction) {
      dryRunTxBytes = await serializer.newPayMgo(address, tx);
    } else if (tx is PublishTransaction) {
      dryRunTxBytes = await serializer.newPublish(address, tx);
    } else if (tx is TransferObjectTransaction) {
      dryRunTxBytes = await serializer.newTransferObject(address, tx);
    } else if (tx is TransferMgoTransaction) {
      dryRunTxBytes = await serializer.newTransferMgo(address, tx);
    } else if (tx is AddStakeTransaction) {
      dryRunTxBytes = await serializer.newAddStake(address, tx);
    } else if (tx is WithdrawStakeTransaction) {
      dryRunTxBytes = await serializer.newWithdrawStake(address, tx);
    } else if (tx is SplitCoinTransaction) {
      dryRunTxBytes = await serializer.newSplitCoin(address, tx);
    } else if (tx is SplitCoinEqualTransaction) {
      dryRunTxBytes = await serializer.newSplitCoinEqual(address, tx);
    } else {
      throw ArgumentError(
        "Error, unknown transaction kind ${tx.runtimeType}. Can't dry run transaction.",
      );
    }
    return dryRunTransactionBlock(base64Encode(dryRunTxBytes));
  }

  Future<PaginatedObjectsResponse> getOwnedObjectsShowAllOptions(
    String address, {
    Map<String, dynamic>? filter,
    int limit = 50,
    String? cursor,
  }) async {
    final options = MgoObjectDataOptions(
      showBcs: true,
      showContent: true,
      showDisplay: true,
      showOwner: true,
      showPreviousTransaction: true,
      showStorageRebate: true,
      showType: true,
    );
    return await getOwnedObjects(
      address,
      filter: filter,
      options: options,
      limit: limit,
      cursor: cursor,
    );
  }

  Future<MgoExecuteTransactionResponse> transferObject(
    TransferObjectTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newTransferObject(
      signerAddress,
      transaction,
    );
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> transferMgo(
    TransferMgoTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newTransferMgo(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> pay(
    PayTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newPay(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> payMgo(
    PayMgoTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newPayMgo(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> payAllMgo(
    PayAllMgoTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newPayAllMgo(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> addStake(
    AddStakeTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newAddStake(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> withdrawStake(
    WithdrawStakeTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newWithdrawStake(
      signerAddress,
      transaction,
    );
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> splitCoin(
    SplitCoinTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newSplitCoin(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> splitCoinEqual(
    SplitCoinEqualTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newSplitCoinEqual(
      signerAddress,
      transaction,
    );
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> executeMoveCall(
    MoveCallTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newMoveCall(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  Future<MgoExecuteTransactionResponse> publish(
    PublishTransaction transaction, {
    MgoTransactionBlockResponseOptions? options,
    ExecuteTransaction requestType = ExecuteTransaction.WaitForLocalExecution,
  }) async {
    final signerAddress = getAddress();
    final txBytes = await serializer.newPublish(signerAddress, transaction);
    return await signAndExecuteTransaction(
      transaction: txBytes,
      options: options,
      requestType: requestType,
    );
  }

  /// Returns the estimated gas cost for the transaction,
  /// throw whens fails to estimate the gas cost.
  Future<int> getGasCostEstimation<T>(T tx, [String? signerAddress]) async {
    try {
      if (signerAddress == null || signerAddress.isEmpty) {
        getAddress(); // check signer address not null
      }
    } catch (e) {
      throw ArgumentError.notNull("signerAddress");
    }

    final txEffects = await dryRunTransaction(tx, signerAddress: signerAddress);
    if (txEffects.effects.status.status == ExecutionStatusType.failure) {
      throw ArgumentError(txEffects.effects.status.error);
    }
    final gasUsed = txEffects.effects.gasUsed;
    final gasEstimation = gasUsed.computationCost + gasUsed.storageCost;
    return gasEstimation;
  }
}
