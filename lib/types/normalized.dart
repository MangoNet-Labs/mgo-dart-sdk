typedef MgoMoveFunctionArgType = dynamic;

typedef MgoMoveNormalizedModules = Map<String, MgoMoveNormalizedModule>;

class MgoMoveNormalizedModule {
  int fileFormatVersion;
  String address;
  String name;
  List<MgoMoveModuleId> friends;
  Map<String, MgoMoveNormalizedStruct> structs;
  Map<String, MgoMoveNormalizedFunction> exposedFunctions;

  MgoMoveNormalizedModule(this.fileFormatVersion, this.address, this.name,
      this.friends, this.structs, this.exposedFunctions);

  factory MgoMoveNormalizedModule.fromJson(dynamic data) {
    final friends = data['friends'];
    List<MgoMoveModuleId> friendsList = [];
    if (friends != null) {
      for (var friend in friends) {
        friendsList.add(MgoMoveModuleId.fromJson(friend));
      }
    }

    final structs = data['structs'];
    final structsMap = <String, MgoMoveNormalizedStruct>{};
    if (structs != null && structs is Map) {
      for (var key in structs.keys) {
        structsMap[key] = MgoMoveNormalizedStruct.fromJson(structs[key]);
      }
    }

    final exposedFunctions = data['exposedFunctions'];
    final exposedFunctionsMap = <String, MgoMoveNormalizedFunction>{};
    if (exposedFunctions != null && exposedFunctions is Map) {
      for (var key in exposedFunctions.keys) {
        var d = exposedFunctions[key];
        exposedFunctionsMap[key] = MgoMoveNormalizedFunction.fromJson(d);
      }
    }

    return MgoMoveNormalizedModule(
      data['fileFormatVersion'],
      data['address'],
      data['name'],
      friendsList,
      structsMap,
      exposedFunctionsMap,
    );
  }
}

class MgoMoveModuleId {
  String address;
  String name;

  MgoMoveModuleId(this.address, this.name);

  factory MgoMoveModuleId.fromJson(dynamic data) {
    return MgoMoveModuleId(
      data['address'],
      data['name'],
    );
  }
}

class MgoMoveNormalizedStruct {
  MgoMoveAbilitySet abilities;
  List<MgoMoveStructTypeParameter> typeParameters;
  List<MgoMoveNormalizedField> fields;

  MgoMoveNormalizedStruct(this.abilities, this.typeParameters, this.fields);

  factory MgoMoveNormalizedStruct.fromJson(dynamic data) {
    final paramsList = (data['typeParameters'] as List)
        .map((x) => MgoMoveStructTypeParameter.fromJson(x))
        .toList();
    final fieldsList = (data['fields'] as List)
        .map((x) => MgoMoveNormalizedField.fromJson(x))
        .toList();
    return MgoMoveNormalizedStruct(
        MgoMoveAbilitySet.fromJson(data['abilities']), paramsList, fieldsList);
  }
}

class MgoMoveStructTypeParameter {
  MgoMoveAbilitySet constraints;
  bool? isPhantom;

  MgoMoveStructTypeParameter(this.constraints, this.isPhantom);

  factory MgoMoveStructTypeParameter.fromJson(dynamic data) {
    return MgoMoveStructTypeParameter(
      MgoMoveAbilitySet.fromJson(data['constraints']),
      data['is_phantom'],
    );
  }
}

class MgoMoveNormalizedField {
  String name;
  MgoMoveNormalizedType type;

  MgoMoveNormalizedField(this.name, this.type);

  factory MgoMoveNormalizedField.fromJson(dynamic data) {
    return MgoMoveNormalizedField(data['name'], data['type_']);
  }
}

class MgoMoveNormalizedFunction {
  MgoMoveVisibility visibility;
  bool? isEntry;
  List<MgoMoveAbilitySet> typeParameters;
  List<MgoMoveNormalizedType> parameters;
  List<MgoMoveNormalizedType> returns;

  MgoMoveNormalizedFunction(this.visibility, this.isEntry, this.typeParameters,
      this.parameters, this.returns);

  factory MgoMoveNormalizedFunction.fromJson(dynamic data) {
    MgoMoveVisibility visibility;
    if (data['visibility'].toString().toLowerCase() == 'public') {
      visibility = MgoMoveVisibility.Public;
    } else if (data['visibility'].toString().toLowerCase() == 'private') {
      visibility = MgoMoveVisibility.Private;
    } else {
      visibility = MgoMoveVisibility.Friend;
    }

    List<MgoMoveAbilitySet> typeParameters = [];
    for (var type in data['typeParameters']) {
      typeParameters.add(MgoMoveAbilitySet.fromJson(type));
    }

    List<MgoMoveNormalizedType> parameters = [];

    for (var type in data['parameters']) {
      parameters.add(type);
    }

    List<MgoMoveNormalizedType> returns = [];
    for (var type in data['return']) {
      returns.add(type);
    }

    return MgoMoveNormalizedFunction(
        visibility, data['isEntry'], typeParameters, parameters, returns);
  }
}

enum MgoMoveVisibility { Private, Public, Friend }

typedef MgoMoveTypeParameterIndex = int;

class MgoMoveAbilitySet {
  List<String> abilities;

  MgoMoveAbilitySet(this.abilities);

  factory MgoMoveAbilitySet.fromJson(dynamic data) {
    return MgoMoveAbilitySet((data['abilities'] as List).cast<String>());
  }
}

typedef MgoMoveNormalizedType = dynamic;

class MgoMoveNormalizedTypeParameterType {
  MgoMoveTypeParameterIndex TypeParameter;

  MgoMoveNormalizedTypeParameterType(this.TypeParameter);
}

class MgoStruct {
  String address;
  String module;
  String name;
  List<MgoMoveNormalizedType> type_arguments;

  MgoStruct(this.address, this.module, this.name, this.type_arguments);
}

class MgoMoveNormalizedStructType {
  MgoStruct Struct;

  MgoMoveNormalizedStructType(this.Struct);
}

MgoMoveNormalizedType? extractMutableReference(
    MgoMoveNormalizedType normalizedType) {
  if (normalizedType is Map && normalizedType.containsKey('MutableReference')) {
    return normalizedType['MutableReference'];
  }
  return null;
}

MgoMoveNormalizedType? extractReference(MgoMoveNormalizedType normalizedType) {
  if (normalizedType is Map && normalizedType.containsKey('Reference')) {
    return normalizedType['Reference'];
  }
  return null;
}

dynamic extractStructTag(
    MgoMoveNormalizedType normalizedType) {
  if (normalizedType is Map && normalizedType.containsKey('Struct')) {
    return normalizedType['Struct'];
  }

  final ref = extractReference(normalizedType);
  final mutRef = extractMutableReference(normalizedType);

  if (ref is Map && ref.containsKey('Struct')) {
    return ref;
  }

  if (mutRef is Map && mutRef.containsKey('Struct')) {
    return mutRef;
  }

  return null;
}
