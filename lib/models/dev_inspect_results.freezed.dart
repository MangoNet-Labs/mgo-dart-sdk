// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dev_inspect_results.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

MgoExecutionResult _$MgoExecutionResultFromJson(Map<String, dynamic> json) {
  return _MgoExecutionResult.fromJson(json);
}

/// @nodoc
mixin _$MgoExecutionResult {
  dynamic get mutableReferenceOutputs => throw _privateConstructorUsedError;
  dynamic get returnValues => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
}

/// @nodoc
@JsonSerializable()
class _$_MgoExecutionResult implements _MgoExecutionResult {
  const _$_MgoExecutionResult(
      {this.mutableReferenceOutputs, this.returnValues});

  factory _$_MgoExecutionResult.fromJson(Map<String, dynamic> json) =>
      _$$_MgoExecutionResultFromJson(json);

  @override
  final dynamic mutableReferenceOutputs;
  @override
  final dynamic returnValues;

  @override
  String toString() {
    return 'MgoExecutionResult(mutableReferenceOutputs: $mutableReferenceOutputs, returnValues: $returnValues)';
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$_MgoExecutionResultToJson(
      this,
    );
  }
}

abstract class _MgoExecutionResult implements MgoExecutionResult {
  const factory _MgoExecutionResult(
      {final dynamic mutableReferenceOutputs,
      final dynamic returnValues}) = _$_MgoExecutionResult;

  factory _MgoExecutionResult.fromJson(Map<String, dynamic> json) =
      _$_MgoExecutionResult.fromJson;

  @override
  dynamic get mutableReferenceOutputs;
  @override
  dynamic get returnValues;
}

DevInspectResults _$DevInspectResultsFromJson(Map<String, dynamic> json) {
  return _DevInspectResults.fromJson(json);
}

/// @nodoc
mixin _$DevInspectResults {
  TransactionEffects get effects => throw _privateConstructorUsedError;
  List<MgoEvent> get events => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  List<MgoExecutionResult>? get results => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
}

/// @nodoc
@JsonSerializable()
class _$_DevInspectResults implements _DevInspectResults {
  const _$_DevInspectResults(
      {required this.effects,
      required final List<MgoEvent> events,
      this.error,
      final List<MgoExecutionResult>? results})
      : _events = events,
        _results = results;

  factory _$_DevInspectResults.fromJson(Map<String, dynamic> json) =>
      _$$_DevInspectResultsFromJson(json);

  @override
  final TransactionEffects effects;
  final List<MgoEvent> _events;
  @override
  List<MgoEvent> get events {
    if (_events is EqualUnmodifiableListView) return _events;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_events);
  }

  @override
  final String? error;
  final List<MgoExecutionResult>? _results;
  @override
  List<MgoExecutionResult>? get results {
    final value = _results;
    if (value == null) return null;
    if (_results is EqualUnmodifiableListView) return _results;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'DevInspectResults(effects: $effects, events: $events, error: $error, results: $results)';
  }

  @override
  Map<String, dynamic> toJson() {
    return _$$_DevInspectResultsToJson(
      this,
    );
  }
}

abstract class _DevInspectResults implements DevInspectResults {
  const factory _DevInspectResults(
      {required final TransactionEffects effects,
      required final List<MgoEvent> events,
      final String? error,
      final List<MgoExecutionResult>? results}) = _$_DevInspectResults;

  factory _DevInspectResults.fromJson(Map<String, dynamic> json) =
      _$_DevInspectResults.fromJson;

  @override
  TransactionEffects get effects;
  @override
  List<MgoEvent> get events;
  @override
  String? get error;
  @override
  List<MgoExecutionResult>? get results;
}
