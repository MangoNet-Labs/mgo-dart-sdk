import 'package:mgo/types/common.dart';

class MgoObjectRef {
  /// Base64 string representing the object digest
  TransactionDigest digest;

  /// Hex code as string representing the object id
  String objectId;

  /// Object version
  int version;

  MgoObjectRef(this.digest, this.objectId, this.version);

  factory MgoObjectRef.fromJson(dynamic data) {
    return MgoObjectRef(
        data['digest'],
        data['objectId'],
        int.parse(data['version'].toString())
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'digest': digest,
      'objectId': objectId,
      'version': version,
    };
  }
}

class MgoObjectError {
  /// Base64 string representing the object digest
  TransactionDigest? digest;

  /// Hex code as string representing the object id
  String? objectId;

  /// Object version
  int? version;

  String? error;
  String code;

  MgoObjectError(this.code, this.digest, this.objectId, this.version,
      this.error);

  factory MgoObjectError.fromJson(dynamic data) {
    return MgoObjectError(
      data['code'],
      data['digest'],
      data['object_id'],
      data['version'],
      data['error'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'digest': digest,
      'object_id': objectId,
      'version': version,
      'error': error
    };
  }
}

typedef ObjectContentFields = dynamic;
typedef MovePackageContent = dynamic;

class MgoData {
  ObjectType dataType;
  MgoMoveObject moveObject;
  MgoMovePackage movePackage;

  MgoData(this.dataType,
      this.moveObject,
      this.movePackage);
}

class MgoMoveObject {
  /// Move type (e.g., "0x2::coin::Coin<0x2::mgo::MGO>")
  String type;
  String dataType;

  /// Fields and values stored inside the Move object
  ObjectContentFields fields;
  bool? hasPublicTransfer;

  MgoMoveObject(this.dataType, this.type, this.fields, this.hasPublicTransfer);

  factory MgoMoveObject.fromJson(dynamic data) {
    return MgoMoveObject(
      data['dataType'] ?? "",
      data['type'] ?? "",
      data['fields'],
      data['hasPublicTransfer'],
    );
  }
}

class MgoRawMoveObject {
  String type;
  String dataType;
  bool hasPublicTransfer;

  /// Fields and values stored inside the Move object
  int version;
  dynamic bcsBytes;

  MgoRawMoveObject(
    this.dataType,
    this.type,
    this.hasPublicTransfer,
    this.version,
    this.bcsBytes,
  );

  factory MgoRawMoveObject.fromJson(dynamic data) {
    return MgoRawMoveObject(
      data['dataType'] ?? "",
      data['type'] ?? "",
      data['hasPublicTransfer'],
      data['version'],
      data['bcsBytes'],
    );
  }
}

class CoinDenominationInfoResponse {
  /// Coin type like "0x2::mgo::MGO"
  String coinType;

  /// min unit, like MIST
  String? basicUnit;

  /// number of zeros in the denomination, e.g., 9 here for MGO.
  int decimalNumber;

  CoinDenominationInfoResponse(this.coinType, this.basicUnit,
      this.decimalNumber);
}

class MgoMovePackage {
  /// A mapping from module name to disassembled Move bytecode
  MovePackageContent disassembled;

  MgoMovePackage(this.disassembled);

  factory MgoMovePackage.fromJson(dynamic data) {
    return MgoMovePackage(
        data['disassembled']
    );
  }
}

enum ObjectStatus {
  Exists,
  NotExists,
  Deleted
}

enum ObjectType {
  moveObject,
  package
}

typedef GetOwnedObjectsResponse = List<MgoObject>;

class Id {
  String id;

  Id(this.id);

  factory Id.fromJson(dynamic data) {
    return Id(data['id']);
  }
}

class MgoObjectDataFields {
  int balance;
  Id id;

  MgoObjectDataFields(this.balance, this.id);

  factory MgoObjectDataFields.fromJson(dynamic data) {
    return MgoObjectDataFields(
      int.parse(data['balance'].toString()),
      Id.fromJson(data['id']),
    );
  }
}

class MgoObjectData {
  String dataType;
  String type;
  bool hasPublicTransfer;
  MgoObjectDataFields? fields;

  // raw object
  int? version;
  String? bcsBytes;

  MgoObjectData(this.dataType,
      this.type,
      this.hasPublicTransfer,
      this.fields,
      this.version,
      this.bcsBytes);

  factory MgoObjectData.fromJson(dynamic data) {
    return MgoObjectData(
        data['dataType'],
        data['type'],
        data['hasPublicTransfer'],
        data['fields'] != null
            ? MgoObjectDataFields.fromJson(data['fields'])
            : null,
        data['version'],
        data['bcs_bytes']
    );
  }
}

class AddressOwner {
  String addressOwner;

  AddressOwner(this.addressOwner);

  factory AddressOwner.fromJson(dynamic data) {
    return AddressOwner(data['AddressOwner']);
  }
}

class DisplayFieldsResponse {
  Map<String, dynamic>? data;
  dynamic error;

  DisplayFieldsResponse(
    this.data,
    this.error,
  );

  factory DisplayFieldsResponse.fromJson(dynamic data) {
    return DisplayFieldsResponse(
      data['data'],
      data['error'],
    );
  }
}

class MgoObject extends MgoObjectRef {

  /// Type of the object, default to be undefined unless MgoObjectDataOptions.showType is set to true
  String? type;
  /// Move object content or package content, default to be undefined unless MgoObjectDataOptions.showContent is set to true
  MgoMoveObject? content;
  /// Move object content or package content in BCS bytes, default to be undefined unless MgoObjectDataOptions.showBcs is set to true
  MgoRawMoveObject? bcs;
  /// The owner of this object. Default to be undefined unless MgoObjectDataOptions.showOwner is set to true
  ObjectOwner? owner;
  /// The digest of the transaction that created or last mutated this object.
  /// Default to be undefined unless MgoObjectDataOptions.showPreviousTransaction is set to true
  TransactionDigest? previousTransaction;
  /// The amount of MGO we would rebate if this object gets deleted.
  /// This number is re-calculated each time the object is mutated based on
  /// the present storage gas price.
  /// Default to be undefined unless MgoObjectDataOptions.showStorageRebate is set to true
  String? storageRebate;

  /// Display metadata for this object, default to be undefined unless MgoObjectDataOptions.showDisplay is set to true
  /// This can also be None if the struct type does not have Display defined
  /// See more details in https://forums.mgo.io/t/nft-object-display-proposal/4872
  DisplayFieldsResponse? display;

  MgoObject(
    String objectId,
    String digest,
    int version,
    this.type,
    this.content,
    this.bcs,
    this.owner,
    this.previousTransaction,
    this.storageRebate,
    this.display,
  ): super(digest, objectId, version);

  factory MgoObject.fromJson(dynamic data) {
    MgoMoveObject? content;
    if(data['content']!=null){
      content = MgoMoveObject.fromJson(data['content']);
    }

    MgoRawMoveObject? bcs;
    if(data['bcs']!=null){
      bcs = MgoRawMoveObject.fromJson(data['bcs']);
    }

    ObjectOwner? owner;
    if(data['owner']!=null){
      owner = ObjectOwner.fromJson(data['owner']);
    }

    DisplayFieldsResponse? display;
    if (data['display'] != null) {
      display = DisplayFieldsResponse.fromJson(data['display']);
    }
    return MgoObject(
      data['objectId'],
      data['digest'],
      int.parse(data['version']),
      data['type'],
      content,
      bcs,
      owner,
      data['previousTransaction'],
      data['storageRebate'],
      display,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'digest': digest,
      'objectId': objectId,
      'version': version,
      'type': type,
      'content': content,
      'bcs': bcs,
      'owner': owner,
      'previousTransaction': previousTransaction,
      'storageRebate': storageRebate,
      'display': display
    };
  }
}

class MgoObjectResponse {
  MgoObject? data;
  MgoObjectError? error;

  MgoObjectResponse(this.data, this.error);

  factory MgoObjectResponse.fromJson(dynamic data) {
    MgoObject? object;
    MgoObjectError? error;
    if (data['data'] != null) {
      object = MgoObject.fromJson(data['data']);
    }
    if (data['error'] != null) {
      error = MgoObjectError.fromJson(data['error']);
    }
    return MgoObjectResponse(object, error);
  }
}

typedef ObjectDigest = String;
typedef ObjectId = String;
typedef SequenceNumber = int;

MgoObject? getMgoObjectData(MgoObjectResponse resp) {
  return resp.data;
}

bool isMgoObjectResponse(MgoObjectResponse resp) {
  return resp.data != null;
}

MgoObjectRef? getObjectDeletedResponse(MgoObjectResponse resp) {
  if (resp.error != null &&
      resp.error!.objectId != null &&
      resp.error!.version != null &&
      resp.error!.digest != null) {
    return MgoObjectRef(
      resp.error!.digest!,
      resp.error!.objectId!,
      resp.error!.version!,
    );
  }
  return null;
}

MgoObjectRef? getObjectReference(MgoObjectResponse resp) {
  final objectExistsResponse = getMgoObjectData(resp);
  if (objectExistsResponse != null) {
    return MgoObjectRef(
      objectExistsResponse.digest,
      objectExistsResponse.objectId,
      objectExistsResponse.version,
    );
  } else {
    return getObjectDeletedResponse(resp);
  }
}

int? getObjectVersion(dynamic data // MgoObjectResponse | MgoObjectRef
) {
  if (data is MgoObjectRef) {
    return data.version;
  }
  return getObjectReference(data)?.version;
}

/* -------------------------------- MgoObject ------------------------------- */

String? getObjectType(MgoObjectResponse resp) {
  return getMgoObjectData(resp)?.content?.dataType;
}

TransactionDigest? getObjectPreviousTransactionDigest(
    MgoObjectResponse resp) {
  return getMgoObjectData(resp)?.previousTransaction;
}

ObjectOwner? getObjectOwner(MgoObjectResponse resp) {
  return getMgoObjectData(resp)?.owner;
}

int? getSharedObjectInitialVersion(MgoObjectResponse resp) {
  final owner = getObjectOwner(resp);
  return owner?.shared?.initialSharedVersion;
}

bool isSharedObject(MgoObjectResponse resp) {
  final owner = getObjectOwner(resp);
  return owner?.shared != null;
}

bool isImmutableObject(MgoObjectResponse resp) {
  final owner = getObjectOwner(resp);
  return owner?.immutable ?? false;
}

String? getMoveObjectType(MgoObjectResponse resp) {
  return getMoveObject(resp)?.type;
}

ObjectContentFields? getObjectFields(dynamic resp) {
  if (resp is MgoMoveObject) {
    return resp.fields;
  }

  return getMoveObject(resp)?.fields;
}

MgoMoveObject? getMoveObject(dynamic data) {
  var mgoObject = data is MgoObject ? data : getMgoObjectData(data);
  if (mgoObject?.content?.dataType != 'moveObject') {
    return null;
  }
  return mgoObject?.content as MgoMoveObject;
}

bool hasPublicTransfer(dynamic data) {
  return getMoveObject(data)?.hasPublicTransfer ?? false;
}

MovePackageContent? getMovePackageContent(dynamic data) {
  if (data is MgoMovePackage) {
    return data.disassembled;
  }

  final mgoObject = getMgoObjectData(data);
  if (mgoObject == null || mgoObject.content?.dataType != 'package') {
    return null;
  }
  return (mgoObject.content as MgoMovePackage).disassembled;
}


class MgoObjectDataOptions {
  /// Whether to fetch the object type, default to be true
  bool showType;

  /// Whether to fetch the object content, default to be false
  bool showContent;

  /// Whether to fetch the object content in BCS bytes, default to be false
  bool showBcs;

  /// Whether to fetch the object owner, default to be false
  bool showOwner;

  /// Whether to fetch the previous transaction digest, default to be false
  bool showPreviousTransaction;

  /// Whether to fetch the storage rebate, default to be false
  bool showStorageRebate;

  /// Whether to fetch the display metadata, default to be false
  bool showDisplay;

  MgoObjectDataOptions({
    this.showType = false,
    this.showContent = false,
    this.showBcs = false,
    this.showOwner = false,
    this.showPreviousTransaction = false,
    this.showStorageRebate = false,
    this.showDisplay = false,
  });

  Map<String, bool> toJson() {
    return {
      'showType': showType,
      'showContent': showContent,
      'showBcs': showBcs,
      'showOwner': showOwner,
      'showPreviousTransaction': showPreviousTransaction,
      'showStorageRebate': showStorageRebate,
      'showDisplay': showDisplay,
    };
  }
}

class PaginatedObjectsResponse {
  List<MgoObjectResponse> data;
  String nextCursor;
  bool hasNextPage;

  PaginatedObjectsResponse(
      this.data,
      this.nextCursor,
      this.hasNextPage,
      );

  factory PaginatedObjectsResponse.fromJson(dynamic data) {
    List<MgoObjectResponse> list = [];
    for (var response in data['data']) {
      list.add(MgoObjectResponse.fromJson(response));
    }

    return PaginatedObjectsResponse(
      list,
      data['nextCursor']??"",
      data['hasNextPage'],
    );
  }
}