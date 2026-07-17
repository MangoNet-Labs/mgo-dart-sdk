import 'dart:typed_data';

// See: mgo/crates/mgo-types/src/intent.rs
enum AppId {
	mgo
}

enum IntentVersion {
	v0
}

enum IntentScope {
	transactionData,
	transactionEffects,
	checkpointSummary,
	personalMessage
}

Uint8List messageWithIntent(IntentScope scope, Uint8List message) {
	List<int> intent = [scope.index, IntentVersion.v0.index, AppId.mgo.index];
	final intentMessage = Uint8List(intent.length + message.length);
  intentMessage.setAll(0, intent);
  intentMessage.setAll(intent.length, message);
	return intentMessage;
}
