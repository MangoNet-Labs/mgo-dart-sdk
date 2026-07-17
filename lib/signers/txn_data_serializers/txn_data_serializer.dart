
import 'dart:typed_data';

import 'package:mgo/types/common.dart';
import 'package:mgo/types/objects.dart';

class TransferObjectTransaction {
  ObjectId objectId;
  ObjectId? gasPayment;
  int gasBudget;
  MgoAddress recipient;

  TransferObjectTransaction(this.objectId, this.gasPayment, this.gasBudget, this.recipient);
}

class TransferMgoTransaction {
  ObjectId mgoObjectId;
  int gasBudget;
  MgoAddress recipient;
  int? amount;

  TransferMgoTransaction(this.mgoObjectId, this.gasBudget, this.recipient, this.amount);
}

/// Send Coin<T> to a list of addresses, where `T` can be any coin type, following a list of amounts,
/// The object specified in the `gas` field will be used to pay the gas fee for the transaction.
/// The gas object can not appear in `input_coins`. If the gas object is not specified, the RPC server
/// will auto-select one.
class PayTransaction {
  List<ObjectId> inputCoins;
  List<MgoAddress> recipients;
  List<int> amounts;
  int gasBudget;
  ObjectId? gasPayment;

  PayTransaction(this.inputCoins, this.recipients, this.amounts, this.gasBudget, [this.gasPayment]);
}

/// Send MGO coins to a list of addresses, following a list of amounts.
/// This is for MGO coin only and does not require a separate gas coin object.
/// Specifically, what pay_mgo does are:
/// 1. debit each input_coin to create new coin following the order of
/// amounts and assign it to the corresponding recipient.
/// 2. accumulate all residual MGO from input coins left and deposit all MGO to the first
/// input coin, then use the first input coin as the gas coin object.
/// 3. the balance of the first input coin after tx is sum(input_coins) - sum(amounts) - actual_gas_cost
/// 4. all other input coints other than the first one are deleted.
class PayMgoTransaction {
  List<ObjectId> inputCoins;
  List<MgoAddress> recipients;
  List<int> amounts;
  int gasBudget;

  PayMgoTransaction(this.inputCoins, this.recipients, this.amounts, this.gasBudget);

  List<String> get amountsStr => amounts.map((e) => e.toString()).toList();
}

/// Send all MGO coins to one recipient.
/// This is for MGO coin only and does not require a separate gas coin object.
/// Specifically, what pay_all_mgo does are:
/// 1. accumulate all MGO from input coins and deposit all MGO to the first input coin
/// 2. transfer the updated first coin to the recipient and also use this first coin as gas coin object.
/// 3. the balance of the first input coin after tx is sum(input_coins) - actual_gas_cost.
/// 4. all other input coins other than the first are deleted.
class PayAllMgoTransaction {
  List<ObjectId> inputCoins;
  MgoAddress recipient;
  int gasBudget;

  PayAllMgoTransaction(this.inputCoins, this.recipient, this.gasBudget);
}

class MoveCallTransaction {
  ObjectId packageObjectId;
  String module;
  String function;
  List<dynamic> typeArguments;
  List<dynamic> arguments;
  int gasBudget;
  ObjectId? gasPayment;

  MoveCallTransaction(
    this.packageObjectId,
    this.module,
    this.function,
    this.typeArguments,
    this.arguments,
    this.gasBudget,
    [this.gasPayment]
  );
}

enum UnserializedSignableTransaction {
  moveCall,  // MoveCallTransaction
  transferMgo,  // TransferMgoTransaction
  transferObject,  // TransferObjectTransaction
  pay,  // PayTransaction
  payMgo,  // PayMgoTransaction
  payAllMgo,  // PayAllMgoTransaction
  publish,  // PublishTransaction
  addStake,  // AddStakeTransaction
  withdrawStake,  // WithdrawStakeTransaction
  splitCoin,  // SplitCoinTransaction
  splitCoinEqual,  // SplitCoinEqualTransaction
  bytes  // Uint8Array
}

class SignableTransaction {
  UnserializedSignableTransaction kind;
  dynamic data;

  SignableTransaction(this.kind, this.data);
}

class PublishTransaction {
  List<String> compiledModules;
  List<ObjectId> dependencies;
  int gasBudget;
  ObjectId? gasPayment;

  PublishTransaction(this.compiledModules, this.dependencies, this.gasBudget, [this.gasPayment]);
}

class AddStakeTransaction {
  List<ObjectId> coins;
  BigInt amount;
  MgoAddress validator;
  int gasBudget;
  ObjectId? gasPayment;

  AddStakeTransaction(this.coins, this.amount, this.validator, this.gasBudget,
      [this.gasPayment]);
}

class WithdrawStakeTransaction {
  ObjectId stakeMgo;
  int gasBudget;
  ObjectId? gasPayment;

  WithdrawStakeTransaction(this.stakeMgo, this.gasBudget, [this.gasPayment]);
}


class SplitCoinTransaction {
  ObjectId coinObjectId;
  List<BigInt> splitAmounts;
  int gasBudget;
  ObjectId? gasPayment;

  SplitCoinTransaction(this.coinObjectId, this.splitAmounts, this.gasBudget,
      [this.gasPayment]);
}

class SplitCoinEqualTransaction {
  ObjectId coinObjectId;
  BigInt splitCount;
  int gasBudget;
  ObjectId? gasPayment;

  SplitCoinEqualTransaction(this.coinObjectId, this.splitCount, this.gasBudget,
      [this.gasPayment]);
}

mixin TxnDataSerializer {
  Future<Uint8List> newTransferObject(
    MgoAddress signerAddress,
    TransferObjectTransaction txn
  );

  Future<Uint8List> newTransferMgo(
    MgoAddress signerAddress,
    TransferMgoTransaction txn
  );

  Future<Uint8List> newPay(
    MgoAddress signerAddress,
    PayTransaction txn
  );

  Future<Uint8List> newPayMgo(
    MgoAddress signerAddress,
    PayMgoTransaction txn
  );

  Future<Uint8List> newPayAllMgo(
    MgoAddress signerAddress,
    PayAllMgoTransaction txn
  );

  Future<Uint8List> newMoveCall(
    MgoAddress signerAddress,
    MoveCallTransaction txn
  );

  Future<Uint8List> newPublish(
    MgoAddress signerAddress,
    PublishTransaction txn
  );

  Future<Uint8List> newAddStake(
    MgoAddress signerAddress,
    AddStakeTransaction txn,
  );

  Future<Uint8List> newWithdrawStake(
    MgoAddress signerAddress,
    WithdrawStakeTransaction txn,
  );

  Future<Uint8List> newSplitCoin(
    MgoAddress signerAddress,
    SplitCoinTransaction txn,
  );

  Future<Uint8List> newSplitCoinEqual(
    MgoAddress signerAddress,
    SplitCoinEqualTransaction txn,
  );
}
