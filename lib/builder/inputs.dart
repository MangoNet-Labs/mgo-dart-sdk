import 'dart:typed_data';

import 'package:bcs/bcs_type.dart';
import 'package:bcs/utils.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/types/objects.dart';

class Inputs {
  static Map<String, dynamic> pure(dynamic data, [String? type]) {
    return {
      "\$kind": 'Pure',
      "Pure": {
        "bytes": data is Uint8List
            ? toB64(data)
            : (data as SerializedBcs).toBase64(),
      },
    };
  }

  static Map<String, dynamic> objectRef(MgoObjectRef data) {
    return {
      "\$kind": 'Object',
      "Object": {
        "\$kind": 'ImmOrOwnedObject',
        "ImmOrOwnedObject": {
          "digest": data.digest,
          "version": data.version,
          "objectId": normalizeMgoAddress(data.objectId),
        },
      },
    };
  }

  static Map<String, dynamic> sharedObjectRef(dynamic data) {
    bool mutable = false;
    int initialSharedVersion;
    String objectId;
    if (data is MgoObject) {
      mutable = data.owner!.immutable ? false : true;
      initialSharedVersion = data.owner!.shared!.initialSharedVersion;
      objectId = data.objectId;
    } else {
      mutable = data["mutable"];
      initialSharedVersion = data["initialSharedVersion"];
      objectId = data["objectId"];
    }
    return {
      "\$kind": 'Object',
      "Object": {
        "\$kind": 'SharedObject',
        "SharedObject": {
          "mutable": mutable,
          "initialSharedVersion": initialSharedVersion,
          "objectId": normalizeMgoAddress(objectId),
        },
      },
    };
  }

  static Map<String, dynamic> receivingRef(MgoObjectRef data) {
    return {
      "\$kind": 'Object',
      "Object": {
        "\$kind": 'Receiving',
        "Receiving": {
          "digest": data.digest,
          "version": data.version,
          "objectId": normalizeMgoAddress(data.objectId),
        },
      },
    };
  }
}

dynamic getIdFromCallArg(dynamic arg) {
  if (arg is String) {
    return normalizeMgoAddress(arg);
  }

  if (arg["Object"] != null) {
    if (arg["Object"]["ImmOrOwnedObject"] != null) {
      return normalizeMgoAddress(arg["Object"]["ImmOrOwnedObject"]["objectId"]);
    }
    if (arg["Object"]["Receiving"] != null) {
      return normalizeMgoAddress(arg["Object"]["Receiving"]["objectId"]);
    }
    if (arg["Object"]["SharedObject"] != null) {
      return normalizeMgoAddress(arg["Object"]["SharedObject"]["objectId"]);
    }
  }

  if (arg["UnresolvedObject"] != null) {
    return arg["UnresolvedObject"]["objectId"];
  }

  return null;
}

dynamic getSharedObjectInput(dynamic arg) {
  return arg["Object"]?["SharedObject"];
}

bool isSharedObjectInput(dynamic arg) {
  return getSharedObjectInput(arg) ?? false;
}

bool isMutableSharedObjectInput(dynamic arg) {
  final tmp = getSharedObjectInput(arg);
  return tmp?["mutable"] ?? false;
}
