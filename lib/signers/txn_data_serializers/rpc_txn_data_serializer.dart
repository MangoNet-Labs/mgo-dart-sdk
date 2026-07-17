import 'dart:convert';
import 'dart:typed_data';

import 'package:mgo/rpc/client.dart';
import 'package:mgo/signers/txn_data_serializers/txn_data_serializer.dart';
import 'package:mgo/types/common.dart';

/// This is a temporary implementation of the `TxnDataSerializer` class
/// that uses the Mgo Fullnode RPC API to serialize a transaction into BCS bytes. We will
/// deprecate this implementation once `LocalTxnDataSerializer` stabilizes.
///
/// Prefer to use `LocalTxnDataSerializer` instead for better performance and safety, otherwise
/// this needs to be used with a trusted fullnode and it is recommended to verify the returned
/// BCS bytes matches the input.
class RpcTxnDataSerializer with TxnDataSerializer {
  late JsonRpcClient client;

  RpcTxnDataSerializer(String endpoint) {
    client = JsonRpcClient(endpoint);
  }

  @override
  Future<Uint8List> newMoveCall(
    MgoAddress signerAddress,
    MoveCallTransaction txn
  ) async {
    final resp = await client.request(
      'unsafe_moveCall',
      [
        signerAddress,
        txn.packageObjectId,
        txn.module,
        txn.function,
        txn.typeArguments,
        txn.arguments,
        txn.gasPayment,
        txn.gasBudget.toString(),
      ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newPublish(
    MgoAddress signerAddress,
    PublishTransaction txn
  ) async {
    final resp = await client.request(
      'unsafe_publish',
      [
        signerAddress,
        txn.compiledModules,
        txn.dependencies,
        txn.gasPayment,
        txn.gasBudget.toString()
      ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newTransferObject(
    MgoAddress signerAddress,
    TransferObjectTransaction txn
  ) async {
    final resp = await client.request(
      'unsafe_transferObject',
      [
        signerAddress,
        txn.objectId,
        txn.gasPayment,
        txn.gasBudget.toString(),
        txn.recipient
      ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newTransferMgo(
    MgoAddress signerAddress,
    TransferMgoTransaction txn
  ) async {
    final resp = await client.request(
      'unsafe_transferMgo',
      [
        signerAddress,
        txn.mgoObjectId,
        txn.gasBudget.toString(),
        txn.recipient,
        txn.amount.toString()
      ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newPay(
    MgoAddress signerAddress,
    PayTransaction txn
  ) async {
    final resp = await client.request(
      'unsafe_pay',
      [
        signerAddress,
        txn.inputCoins,
        txn.recipients,
        txn.amounts.map((e) => e.toString()).toList(),
        txn.gasPayment,
        txn.gasBudget.toString(),
      ],
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newPayMgo(
    MgoAddress signerAddress,
    PayMgoTransaction txn
  ) async {
    final resp = await client.request(
      'unsafe_payMgo',
      [
        signerAddress,
        txn.inputCoins,
        txn.recipients,
        txn.amountsStr,
        txn.gasBudget.toString()
      ]
    );
    return base64Decode(resp['txBytes']);
  }


  @override
  Future<Uint8List> newPayAllMgo(
    MgoAddress signerAddress,
    PayAllMgoTransaction txn
  ) async {
    final resp = await client.request(
      'unsafe_payAllMgo',
      [
        signerAddress,
        txn.inputCoins,
        txn.recipient,
        txn.gasBudget.toString()
      ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newAddStake(
      MgoAddress signerAddress,
      AddStakeTransaction txn
      ) async {
    final resp = await client.request(
        'unsafe_requestAddStake',
        [
          signerAddress,
          txn.coins,
          txn.amount.toString(),
          txn.validator,
          txn.gasPayment,
          txn.gasBudget.toString()
        ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newWithdrawStake(MgoAddress signerAddress,
      WithdrawStakeTransaction txn) async {
    final resp = await client.request(
        'unsafe_requestWithdrawStake',
        [
          signerAddress,
          txn.stakeMgo,
          txn.gasPayment,
          txn.gasBudget.toString()
        ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newSplitCoin(MgoAddress signerAddress,
      SplitCoinTransaction txn) async {
    final resp = await client.request(
        'unsafe_splitCoin',
        [
          signerAddress,
          txn.coinObjectId,
          txn.splitAmounts.map((e) => e.toString()).toList(),
          txn.gasPayment,
          txn.gasBudget.toString()
        ]
    );
    return base64Decode(resp['txBytes']);
  }

  @override
  Future<Uint8List> newSplitCoinEqual(MgoAddress signerAddress,
      SplitCoinEqualTransaction txn) async {
    final resp = await client.request(
        'unsafe_splitCoinEqual',
        [
          signerAddress,
          txn.splitCount.toString(),
          txn.gasPayment,
          txn.gasBudget.toString()
        ]
    );
    return base64Decode(resp['txBytes']);
  }
}
