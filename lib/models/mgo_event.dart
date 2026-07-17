import 'package:freezed_annotation/freezed_annotation.dart';

part 'mgo_event.freezed.dart';
part 'mgo_event.g.dart';

@freezed
class MgoEvent with _$MgoEvent{
  const factory MgoEvent({
    required EventId id,
    required String packageId,
    required String transactionModule,
    required String sender,
    required String type,
    required Map<String, dynamic>? parsedJson,
    required String? bcs
  }) = _MgoEvent;

  factory MgoEvent.fromJson(Map<String, dynamic> json) => _$MgoEventFromJson(json);
}

@freezed
class EventId with _$EventId{
  const factory EventId({
    required String txDigest,
    required String eventSeq,
  }) = _EventId;

  factory EventId.fromJson(Map<String, dynamic> json) => _$EventIdFromJson(json);
}