
import 'package:mgo/models/mgo_event.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/types/objects.dart';

enum Ordering {
  Ascending, Descending
}

enum ExecuteTransaction {
  WaitForEffectsCert,
  WaitForLocalExecution
}
enum TransactionKindName {
  TransferObject,
  Publish,
  Call,
  TransferMgo,
  ChangeEpoch,
  Pay,
  PayMgo,
  PayAllMgo
}

typedef MgoJsonValue = dynamic;

typedef TransactionEvents = List<MgoEvent>;

dynamic getTransactionKind(MgoTransactionBlockResponse data){
  return data.transaction?.data.transaction;
}

class PaginatedTransactionResponse {
  List<MgoTransactionBlockResponse> data;
  String? nextCursor;
  bool hasNextPage;

  PaginatedTransactionResponse(
    this.data,
    this.nextCursor,
    this.hasNextPage,
  );

  factory PaginatedTransactionResponse.fromJson(dynamic data) {
    List<MgoTransactionBlockResponse> list = [];
    for (var response in data['data']) {
      list.add(MgoTransactionBlockResponse.fromJson(response));
    }

    return PaginatedTransactionResponse(
      list,
      data['nextCursor'],
      data['hasNextPage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((e) => e.toJson()).toList(),
      'nextCursor': nextCursor,
      'hasNextPage': hasNextPage,
    };
  }
}

class MgoTransactionBlock {
  List<dynamic> txSignatures;
  MgoTransactionBlockData data;

  MgoTransactionBlock(
    this.data,
    this.txSignatures,
  );

  factory MgoTransactionBlock.fromJson(dynamic data) {
    return MgoTransactionBlock(
      MgoTransactionBlockData.fromJson(data['data']),
      data['txSignatures'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.toJson(),
      'txSignatures': txSignatures,
    };
  }
}

typedef MgoTransactionBlockResponse = MgoExecuteTransactionResponse;

class MgoExecuteTransactionResponse {
  TransactionDigest digest;
  TransactionEffects? effects;
  String? timestampMs;
  String? checkpoint;
  TransactionEvents events;
  MgoTransactionBlock? transaction;
  bool? confirmedLocalExecution;
  List<dynamic>? objectChanges;
  List<BalanceChange> balanceChanges;
  /* Errors that occurred in fetching/serializing the transaction. */
  List<dynamic>? errors;

  Map<String, dynamic> json;

  MgoExecuteTransactionResponse(
    this.digest,
    this.effects,
    this.timestampMs,
    this.checkpoint,
    this.events,
    this.transaction,
    this.confirmedLocalExecution,
    this.objectChanges,
    this.balanceChanges,
    this.errors,
    this.json,
  );

  factory MgoExecuteTransactionResponse.fromJson(dynamic data) {
    TransactionEffects? effects;
    if (data['effects'] != null) {
      effects = TransactionEffects.fromJson(data['effects']);
    }

    final events = data['events'];
    List<MgoEvent> eventsList = [];
    if (events != null) {
      for (var event in events) {
        eventsList.add(MgoEvent.fromJson(event));
      }
    }
    MgoTransactionBlock? transaction;
    if (data['transaction'] != null) {
      transaction = MgoTransactionBlock.fromJson(data['transaction']);
    }

    final balanceChanges = data['balanceChanges'];
    List<BalanceChange> balanceChangesList = [];
    if (balanceChanges != null) {
      for (var balance in balanceChanges) {
        balanceChangesList.add(BalanceChange.fromJson(balance));
      }
    }

    return MgoTransactionBlockResponse(
      data['digest'],
      effects,
      data['timestampMs'],
      data['checkpoint'],
      eventsList,
      transaction,
      data['confirmedLocalExecution'],
      data['objectChanges'],
      balanceChangesList,
      data['errors'],
      data,
    );
  }

  Map<String, dynamic> toJson() {
    return json;
  }
}

class EffectsCert {
  String transactionEffectsDigest;
  TransactionEffects effects;
  dynamic finalityInfo;

  EffectsCert(this.transactionEffectsDigest, this.effects, this.finalityInfo);

  factory EffectsCert.fromJson(dynamic data) {
    return EffectsCert(
      data['transactionEffectsDigest'],
      TransactionEffects.fromJson(data['effects']),
      data['finalityInfo']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionEffectsDigest': transactionEffectsDigest,
      'effects': effects.toJson(),
      'finalityInfo': finalityInfo
    };
  }
}

class AuthorityQuorumSignInfo {
  int epoch;
  List<String> signature;
  List<int> signersMap;

  AuthorityQuorumSignInfo(this.epoch, this.signature, this.signersMap);

  factory AuthorityQuorumSignInfo.fromJson(dynamic data) {
    final signatureData = data['signature'];
    final signatureList = <String>[];
    if (signatureData is String) {
      signatureList.add(signatureData);
    } else if (signatureData is Iterable) {
      for (var signature in signatureData) {
        signatureList.add(signature);
      }
    }

    return AuthorityQuorumSignInfo(
      data['epoch'],
      signatureList,
      (data['signers_map'] as List).cast<int>()
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'epoch': epoch,
      'signature': signature,
      'signersMap': signersMap,
    };
  }
}

class TransferObject {
  MgoAddress recipient;
  MgoObjectRef objectRef;

  TransferObject(this.recipient, this.objectRef);

  factory TransferObject.fromJson(dynamic data) {
    return TransferObject(
      data['recipient'],
      MgoObjectRef.fromJson(['objectRef'])
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipient': recipient,
      'objectRef': objectRef.toJson(),
    };
  }
}

class MgoTransferMgo {
  MgoAddress recipient;
  int? amount;

  MgoTransferMgo(this.recipient, this.amount);

  factory MgoTransferMgo.fromJson(dynamic data) {
    return MgoTransferMgo(
      data['recipient'],
      data['amount']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipient': recipient,
      'amount': amount,
    };
  }
}

class MgoChangeEpoch {
  int epoch;
  int storageCharge;
  int computationCharge;

  MgoChangeEpoch(this.epoch, this.storageCharge, this.computationCharge);

  factory MgoChangeEpoch.fromJson(dynamic data) {
    return MgoChangeEpoch(
      data['epoch'],
      data['storage_charge'],
      data['computation_charge']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'epoch': epoch,
      'storage_charge': storageCharge,
      'computation_charge': computationCharge,
    };
  }
}

class Pay {
  List<MgoObjectRef> coins;
  List<MgoAddress> recipients;
  List<int> amounts;

  Pay(this.coins, this.recipients, this.amounts);

  factory Pay.fromJson(dynamic data) {
    final coinsList = (data['coins'] as List).map((e) => MgoObjectRef.fromJson(e)).toList();
    final recipientsList = data['recipients'].cast<String>();
    final amountsList = data['amounts'].cast<int>();
    return Pay(
      coinsList,
      recipientsList,
      amountsList
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coins': coins.map((e) => e.toJson()).toList(),
      'recipients': recipients,
      'amounts': amounts,
    };
  }
}

class PayMgo {
  List<MgoObjectRef> coins;
  List<MgoAddress> recipients;
  List<int> amounts;

  PayMgo(this.coins, this.recipients, this.amounts);

  factory PayMgo.fromJson(dynamic data) {
    final coinsData = data['coins'];
    final coinsList = <MgoObjectRef>[];
    for (var coin in coinsData) {
      coinsList.add(MgoObjectRef.fromJson(coin));
    }

    final recipientsData = data['recipients'];
    final recipientsList = <MgoAddress>[];
    for (var recipient in recipientsData) {
      recipientsList.add(recipient);
    }

    final amountsData = data['amounts'];
    final amountsList = <int>[];
    for (var amount in amountsData) {
      amountsList.add(amount);
    }

    return PayMgo(
      coinsList,
      recipientsList,
      amountsList
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coins': coins.map((e) => e.toJson()).toList(),
      'recipients': recipients,
      'amounts': amounts,
    };
  }
}

class PayAllMgo {
  List<MgoObjectRef> coins;
  MgoAddress recipient;

  PayAllMgo(this.coins, this.recipient);

  factory PayAllMgo.fromJson(dynamic data) {
    final coinsList = (data['coins'] as List)
      .map((x) => MgoObjectRef.fromJson(x))
      .toList();

    return PayAllMgo(
      coinsList,
      data['recipient']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coins': coins.map((e) => e.toJson()).toList(),
      'recipients': recipient,
    };
  }
}

class MoveCall {
  dynamic package;
  String module;
  String function;
  List<String>? typeArguments;
  List<MgoJsonValue>? arguments;

  MoveCall(
    this.package,
    this.module,
    this.function,
    this.typeArguments,
    this.arguments
  );

  factory MoveCall.fromJson(dynamic data) {
    dynamic pkg;
    if (data['package'] is String) {
      pkg = data['package'];
    } else {
      pkg = MgoObjectRef.fromJson(data['package']);
    }
    return MoveCall(
      pkg,
      data['module'],
      data['function'],
      data['typeArguments'],
      data['arguments']
    );
  }
}

class MgoTransactionKind {
  TransferObject? transferObject;
  MgoMovePackage? publish;
  MoveCall? call;
  MgoTransferMgo? transferMgo;
  MgoChangeEpoch? changeEpoch;
  Pay? pay;
  PayMgo? payMgo;
  PayAllMgo? payAllMgo;

  MgoTransactionKind(
    this.transferObject,
    this.publish,
    this.call,
    this.transferMgo,
    this.changeEpoch,
    this.pay,
    this.payMgo,
    this.payAllMgo
  );

  factory MgoTransactionKind.fromJson(dynamic data) {
    return MgoTransactionKind(
      data['TransferObject'] != null ? TransferObject.fromJson(data['TransferObject']) : null,
      data['Publish'] != null ? MgoMovePackage.fromJson(data['Publish']) : null,
      data['Call'] != null ? MoveCall.fromJson(data['Call']) : null,
      data['TransferMgo'] != null ? MgoTransferMgo.fromJson(data['TransferMgo']) : null,
      data['ChangeEpoch'] != null ? MgoChangeEpoch.fromJson(data['ChangeEpoch']) : null,
      data['Pay'] != null ? Pay.fromJson(data['Pay']) : null,
      data['PayMgo'] != null ? PayMgo.fromJson(data['PayMgo']) : null,
      data['PayAllMgo'] != null ? PayAllMgo.fromJson(data['PayAllMgo']) : null
    );
  }
}

class MgoGasData {
  MgoObjectRef payment;
  int price;
  int budget;

  MgoGasData(this.payment, this.price, this.budget);

  factory MgoGasData.fromJson(dynamic data) {
    return MgoGasData(
      MgoObjectRef.fromJson(data['payment']),
      data['price'],
      data['budget']
    );
  }
}

class MgoTransactionData {
  List<MgoTransactionKind> transactions;
  MgoAddress sender;
  MgoGasData gasData;

  MgoTransactionData(
    this.transactions,
    this.sender,
    this.gasData
  );

  factory MgoTransactionData.fromJson(dynamic data) {

    final txnsKind = <MgoTransactionKind>[];
    final txns = data['transactions'];
    for (var txn in txns) {
      txnsKind.add(MgoTransactionKind.fromJson(txn));
    }

    return MgoTransactionData(
      txnsKind,
      data['sender'],
      MgoGasData.fromJson(data['gasData'])
    );
  }
}

class CertifiedTransaction {
  TransactionDigest transactionDigest;
  MgoTransactionData data;
  List<String> txSignatures;
  AuthorityQuorumSignInfo authSignInfo;

  CertifiedTransaction(
    this.transactionDigest,
    this.data,
    this.txSignatures,
    this.authSignInfo
  );

  factory CertifiedTransaction.fromJson(dynamic data) {
    return CertifiedTransaction(
      data['transactionDigest'],
      MgoTransactionData.fromJson(data['data']),
      List<String>.from(data['txSignatures']),
      AuthorityQuorumSignInfo.fromJson(data['authSignInfo'])
    );
  }

}

enum ExecutionStatusType{
  success, failure
}

class GasCostSummary {
  int computationCost;
  int storageCost;
  int storageRebate;
  int nonRefundableStorageFee;

  GasCostSummary(
    this.computationCost,
    this.storageCost,
    this.storageRebate,
    this.nonRefundableStorageFee
  );

  factory GasCostSummary.fromJson(dynamic data) {
    return GasCostSummary(
      int.parse(data['computationCost']??'0'),
      int.parse(data['storageCost']??'0'),
      int.parse(data['storageRebate']??'0'),
      int.parse(data['nonRefundableStorageFee']??'0'),
    );
  }
}

class ExecutionStatus {
  ExecutionStatusType status;
  String? error;

  ExecutionStatus(this.status, this.error);

  factory ExecutionStatus.fromJson(dynamic data) {
    return ExecutionStatus(
      ExecutionStatusType.values.byName(data['status']),
      data['error']
    );
  }
}

class OwnedObjectRef {
  ObjectOwner owner;
  MgoObjectRef reference;

  OwnedObjectRef(this.owner, this.reference);

  factory OwnedObjectRef.fromJson(dynamic data) {
    return OwnedObjectRef(
      ObjectOwner.fromJson(data['owner']),
      MgoObjectRef.fromJson(data['reference'])
    );
  }
}

class TransactionEffects {
  /// The status of the execution
  ExecutionStatus status;
  GasCostSummary gasUsed;
  /// The object references of the shared objects used in this transaction. Empty if no shared objects were used.
  List<MgoObjectRef>? sharedObjects;
  /// The transaction digest
  TransactionDigest transactionDigest;
  /// ObjectRef and owner of new objects created
  List<OwnedObjectRef>? created;
  /// ObjectRef and owner of mutated objects, including gas object
  List<OwnedObjectRef> mutated;
  /// ObjectRef and owner of objects that are unwrapped in this transaction.
  /// Unwrapped objects are objects that were wrapped into other objects in the past,
  /// and just got extracted out.
  List<OwnedObjectRef>? unwrapped;
  /// Object Refs of objects now deleted (the old refs)
  List<MgoObjectRef>? deleted;
  /// Object refs of objects now wrapped in other objects
  List<MgoObjectRef>? wrapped;
  /// The updated gas object reference. Have a dedicated field for convenient access.
  /// It's also included in mutated.
  OwnedObjectRef gasObject;
  /// The events emitted during execution. Note that only successful transactions emit events
  List<dynamic>? events;
  /// The set of transaction digests this transaction depends on
  List<TransactionDigest> dependencies;

  Map<String, dynamic> json;

  TransactionEffects(
    this.status,
    this.gasUsed,
    this.sharedObjects,
    this.transactionDigest,
    this.created,
    this.mutated,
    this.unwrapped,
    this.deleted,
    this.wrapped,
    this.gasObject,
    this.events,
    this.dependencies,
    this.json,
  );

  factory TransactionEffects.fromJson(dynamic data) {
    final sharedObjectsData = data['sharedObjects'];
    final sharedObjectList = <MgoObjectRef>[];
    if (sharedObjectsData != null) {
      for (var sharedObject in sharedObjectsData) {
        sharedObjectList.add(MgoObjectRef.fromJson(sharedObject));
      }
    }

    final createdData = data['created'];
    final createdList = <OwnedObjectRef>[];
    if (createdData != null) {
      for (var created in createdData) {
        createdList.add(OwnedObjectRef.fromJson(created));
      }
    }

    final mutatedData = data['mutated'];
    final mutatedList = <OwnedObjectRef>[];
    if (mutatedData != null) {
      for (var mutated in mutatedData) {
        mutatedList.add(OwnedObjectRef.fromJson(mutated));
      }
    }

    final unwrappedData = data['unwrapped'];
    final unwrappedList = <OwnedObjectRef>[];
    if (unwrappedData != null) {
      for (var unwrapped in unwrappedData) {
        unwrappedList.add(OwnedObjectRef.fromJson(unwrapped));
      }
    }

    final deletedData = data['deleted'];
    final deletedList = <MgoObjectRef>[];
    if (deletedData != null) {
      for (var deleted in deletedData) {
        deletedList.add(MgoObjectRef.fromJson(deleted));
      }
    }

    final wrappedData = data['wrapped'];
    final wrappedList = <MgoObjectRef>[];
    if (wrappedData != null) {
      for (var wrapped in wrappedData) {
        wrappedList.add(MgoObjectRef.fromJson(wrapped));
      }
    }

    final dependenciesData = data['dependencies'];
    final dependenciesList = <TransactionDigest>[];
    if (dependenciesData != null) {
      for (var dependency in dependenciesData) {
        dependenciesList.add(dependency);
      }
    }

    return TransactionEffects(
      ExecutionStatus.fromJson(data['status']),
      GasCostSummary.fromJson(data['gasUsed']),
      sharedObjectList,
      data['transactionDigest'],
      createdList,
      mutatedList,
      unwrappedList,
      deletedList,
      wrappedList,
      OwnedObjectRef.fromJson(data['gasObject']),
      data['events'],
      dependenciesList,
      data,
    );
  }

  Map<String, dynamic> toJson() {
    return json;
  }
}

class BalanceChange {
  ObjectOwner owner;
  String coinType;
  String amount;

  BalanceChange(this.owner, this.coinType, this.amount);

  factory BalanceChange.fromJson(dynamic data) {
    return BalanceChange(
      ObjectOwner.fromJson(data['owner']),
      data['coinType'],
      data['amount'],
    );
  }
}

class MgoTransactionBlockData {
  String messageVersion;
  Map<String,dynamic> transaction;
  MgoAddress sender;
  Map<String,dynamic> gasData;

  MgoTransactionBlockData(this.messageVersion,this.transaction, this.sender,this.gasData);

  factory MgoTransactionBlockData.fromJson(dynamic data) {
    return MgoTransactionBlockData(
      data['messageVersion'],
      data['transaction'],
      data['sender'],
      data['gasData'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messageVersion': messageVersion,
      'transaction': transaction,
      'sender': sender,
      'gasData': gasData,
    };
  }
}

class DryRunTransactionBlockResponse {
  /// The status of the execution
  TransactionEffects effects;

  List<MgoEvent> events;

  List<BalanceChange> balanceChanges;

  dynamic objectChanges;

  MgoTransactionBlockData? input;

  DryRunTransactionBlockResponse(
    this.effects,
    this.events,
    this.balanceChanges,
    this.objectChanges,
    this.input,
  );

  factory DryRunTransactionBlockResponse.fromJson(dynamic data) {
    final events = data['events'];
    final eventsList = <MgoEvent>[];
    if (events != null) {
      for (var event in events) {
        eventsList.add(MgoEvent.fromJson(event));
      }
    }

    final balanceChanges = data['balanceChanges'];
    final balanceChangesList = <BalanceChange>[];
    if (balanceChanges != null) {
      for (var balanceChange in balanceChanges) {
        balanceChangesList.add(BalanceChange.fromJson(balanceChange));
      }
    }

    return DryRunTransactionBlockResponse(
      TransactionEffects.fromJson(data['effects']),
      eventsList,
      balanceChangesList,
      data['objectChanges'],
      data['input'] != null
          ? MgoTransactionBlockData.fromJson(data['input'])
          : null,
    );
  }
}

class MgoParsedMergeCoinResponse {
  MgoObject updatedCoin;
  MgoObject updatedGas;

  MgoParsedMergeCoinResponse(this.updatedCoin, this.updatedGas);

  factory MgoParsedMergeCoinResponse.fromJson(dynamic data) {
    return MgoParsedMergeCoinResponse(
      data['updatedCoin'],
      data['updatedGas']
    );
  }
}

class MgoParsedSplitCoinResponse {
  MgoObject updatedCoin;
  List<MgoObject> newCoins;
  MgoObject updatedGas;

  MgoParsedSplitCoinResponse(
    this.updatedCoin,
    this.newCoins,
    this.updatedGas
  );

  factory MgoParsedSplitCoinResponse.fromJson(dynamic data) {
    return MgoParsedSplitCoinResponse(
      MgoObject.fromJson(data['updatedCoin']),
      data['newCoins'],
      MgoObject.fromJson(data['updatedGas'])
    );
  }
}

class MgoParsedPublishResponse {
  List<MgoObject> createdObjects;
  MgoPackage package;
  MgoObject updatedGas;

  MgoParsedPublishResponse(
    this.createdObjects,
    this.package,
    this.updatedGas
  );

  factory MgoParsedPublishResponse.fromJson(dynamic data) {
    return MgoParsedPublishResponse(
      data['createdObjects'],
      data['package'],
      data['updatedGas']
    );
  }
}

class MgoPackage {
  String digest;
  String objectId;
  int version;

  MgoPackage(this.digest, this.objectId, this.version);

  factory MgoPackage.fromJson(dynamic data) {
    return MgoPackage(
      data['digest'],
      data['objectId'],
      data['version']
    );
  }
}

class MgoParsedTransactionResponse {
  MgoParsedSplitCoinResponse splitCoin;
  MgoParsedMergeCoinResponse mergeCoin;
  MgoParsedPublishResponse publish;

  MgoParsedTransactionResponse(
    this.splitCoin,
    this.mergeCoin,
    this.publish
  );

  factory MgoParsedTransactionResponse.fromJson(dynamic data) {
    return MgoParsedTransactionResponse(
      MgoParsedSplitCoinResponse.fromJson(data['SplitCoin']),
      MgoParsedMergeCoinResponse.fromJson(data['MergeCoin']),
      MgoParsedPublishResponse.fromJson(data['Publish'])
    );
  }
}

class MgoTransactionResponse {
  CertifiedTransaction certificate;
  TransactionEffects effects;
  int? timestampMillisecond;
  MgoParsedTransactionResponse? parsedData;

  MgoTransactionResponse(
    this.certificate,
    this.effects,
    this.timestampMillisecond,
    this.parsedData
  );

  factory MgoTransactionResponse.fromJson(dynamic data) {
    return MgoTransactionResponse(
      CertifiedTransaction.fromJson(data['certificate']),
      TransactionEffects.fromJson(data['effects']),
      data['timestamp_ms'],
      data['parsed_data'] != null ? MgoParsedTransactionResponse.fromJson(data['parsed_data']) : null
    );
  }
}


class MgoTransactionBlockResponseOptions {
  /* Whether to show transaction input data. Default to be false. */
  bool showInput;

  /* Whether to show transaction effects. Default to be false. */
  bool showEffects;

  /* Whether to show transaction events. Default to be false. */
  bool showEvents;

  /* Whether to show object changes. Default to be false. */
  bool showObjectChanges;

  /* Whether to show coin balance changes. Default to be false. */
  bool showBalanceChanges;

  MgoTransactionBlockResponseOptions({
    this.showInput = false,
    this.showEffects= false,
    this.showEvents= false,
    this.showObjectChanges= false,
    this.showBalanceChanges= false,
  });

  Map<String, bool> toJson() {
    return {
      'showInput':showInput,
      'showEffects':showEffects,
      'showEvents':showEvents,
      'showObjectChanges':showObjectChanges,
      'showBalanceChanges':showBalanceChanges,
    };
  }
}