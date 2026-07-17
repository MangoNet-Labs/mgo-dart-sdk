
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mgo/models/mgo_event.dart';
import 'package:mgo/types/transactions.dart';

part 'dev_inspect_results.freezed.dart';
part 'dev_inspect_results.g.dart';

@freezed
class MgoExecutionResult with _$MgoExecutionResult{
  const factory MgoExecutionResult({
    dynamic mutableReferenceOutputs,
    dynamic returnValues
  }) = _MgoExecutionResult;

  factory MgoExecutionResult.fromJson(Map<String, dynamic> json) => _$MgoExecutionResultFromJson(json);
}

@freezed
class DevInspectResults with _$DevInspectResults{
  const factory DevInspectResults({
    required TransactionEffects effects,
    required List<MgoEvent> events,
    String? error,
    List<MgoExecutionResult>? results
  }) = _DevInspectResults;

  factory DevInspectResults.fromJson(Map<String, dynamic> json) => _$DevInspectResultsFromJson(json);
}