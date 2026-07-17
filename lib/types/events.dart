
import 'package:bcs/consts.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/types/objects.dart';
import 'package:mgo/types/transactions.dart';

class MoveEvent {
  ObjectId packageId;
  String transactionModule;
  MgoAddress sender;
  String type;
  Map<String, dynamic>? fields;
  String bcs;

  MoveEvent(
    this.packageId,
    this.transactionModule,
    this.sender,
    this.type,
    this.fields,
    this.bcs
  );
}

class PublishEvent {
  MgoAddress sender;
  ObjectId packageId;

  PublishEvent(this.sender, this.packageId);
}

class CoinBalanceChangeEvent {
  ObjectId packageId;
  String transactionModule;
  MgoAddress sender;
  ObjectOwner owner;
  BalanceChangeType changeType;
  String coinType;
  ObjectId coinObjectId;
  SequenceNumber version;
  int amount;

  CoinBalanceChangeEvent(
    this.packageId,
    this.transactionModule,
    this.sender,
    this.owner,
    this.changeType,
    this.coinType,
    this.coinObjectId,
    this.version,
    this.amount
  );
}

class TransferObjectEvent {
  ObjectId packageId;
  String transactionModule;
  MgoAddress sender;
  ObjectOwner recipient;
  String objectType;
  ObjectId objectId;
  SequenceNumber version;

  TransferObjectEvent(
    this.packageId,
    this.transactionModule,
    this.sender,
    this.recipient,
    this.objectType,
    this.objectId,
    this.version
  );
}

class MutateObjectEvent {
  ObjectId packageId;
  String transactionModule;
  MgoAddress sender;
  String objectType;
  ObjectId objectId;
  SequenceNumber version;

  MutateObjectEvent(
    this.packageId,
    this.transactionModule,
    this.sender,
    this.objectType,
    this.objectId,
    this.version
  );
}

class DeleteObjectEvent {
  ObjectId packageId;
  String transactionModule;
  MgoAddress sender;
  ObjectId objectId;
  SequenceNumber version;

  DeleteObjectEvent(
    this.packageId,
    this.transactionModule,
    this.sender,
    this.objectId,
    this.version
  );
}

class NewObjectEvent {
  ObjectId packageId;
  String transactionModule;
  MgoAddress sender;
  ObjectOwner recipient;
  String objectType;
  ObjectId objectId;
  SequenceNumber version;

  NewObjectEvent(
    this.packageId,
    this.transactionModule,
    this.sender,
    this.recipient,
    this.objectType,
    this.objectId,
    this.version
  );
}

class MoveEventField {
  String path;
  MgoJsonValue value;

  MoveEventField(this.path, this.value);
}

enum EventType {
  MoveEvent,
  Publish,
  TransferObject,
  MutateObject,
  CoinBalanceChange,
  DeleteObject,
  NewObject,
  EpochChange,
  Checkpoint
}

enum BalanceChangeType {
  Gas, Pay, Receive
}

// Mirrors the value defined in https://github.com/MangoNet-Labs/mango/blob/main/crates/mgo-json-rpc/src/api.rs
const EVENT_QUERY_MAX_LIMIT = 100;
const DEFAULT_START_TIME = 0;
final DEFAULT_END_TIME = MAX_U32_NUMBER;
