import 'dart:typed_data';

import 'package:bcs/bcs.dart';
import 'package:bcs/bcs_type.dart';
import 'package:mgo/bcs/mgo_bcs.dart';

typedef PureCreator<T> = T Function(dynamic);

enum PureType {
  u8,
  u16,
  u32,
  u64,
  u128,
  u256,
  bool,
  id,
  string,
  address
}

class Pure {
  final PureCreator _makePure;

  Pure(this._makePure);

  dynamic call(dynamic typeOrSerializedValue, [dynamic value]) {
    if (typeOrSerializedValue is String) {
      return _makePure(schemaFromName(typeOrSerializedValue).serialize(value));
    }

    if (typeOrSerializedValue is Uint8List || typeOrSerializedValue is SerializedBcs) {
      return _makePure(typeOrSerializedValue);
    }

    throw ArgumentError('pure must be called with either a bcs type name, or a serialized bcs value');
  }

  dynamic u8(int value) => _makePure(MgoBcs.U8.serialize(value));
  dynamic u16(int value) => _makePure(MgoBcs.U16.serialize(value));
  dynamic u32(int value) => _makePure(MgoBcs.U32.serialize(value));
  dynamic u64(BigInt value) => _makePure(MgoBcs.U64.serialize(value));
  dynamic u128(BigInt value) => _makePure(MgoBcs.U128.serialize(value));
  dynamic u256(BigInt value) => _makePure(MgoBcs.U256.serialize(value));
  dynamic boolean(bool value) => _makePure(MgoBcs.BOOL.serialize(value));
  dynamic string(String value) => _makePure(MgoBcs.STRING.serialize(value));
  dynamic address(String value) => _makePure(MgoBcs.Address.serialize(value));
  dynamic id(String value) => address(value);

  dynamic vector(String type, List value) {
    return _makePure(Bcs.vector(schemaFromName(type)).serialize(value));
  }

  dynamic option(String type, dynamic value) {
    return _makePure(Bcs.option(schemaFromName(type)).serialize(value));
  }
}

BcsType schemaFromName(String name) {
  switch (name) {
    case 'u8': return MgoBcs.U8;
    case 'u16': return MgoBcs.U16;
    case 'u32': return MgoBcs.U32;
    case 'u64': return MgoBcs.U64;
    case 'u128': return MgoBcs.U128;
    case 'u256': return MgoBcs.U256;
    case 'bool': return MgoBcs.BOOL;
    case 'string': return MgoBcs.STRING;
    case 'id':
    case 'address': return MgoBcs.Address;
  }

  final generic = RegExp(r'^(vector|option)<(.+)>$').firstMatch(name);
  if (generic != null) {
    final kind = generic.group(1);
    final inner = generic.group(2)!;
    if (kind == 'vector') {
      return Bcs.vector(schemaFromName(inner));
    } else {
      return Bcs.option(schemaFromName(inner));
    }
  }

  throw ArgumentError('Invalid Pure type name: $name');
}

Pure createPure<T>(PureCreator<T> makePure) {
  return Pure(makePure);
}