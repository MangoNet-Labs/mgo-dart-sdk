import 'dart:convert';
import 'dart:typed_data';

import 'package:bcs/hex.dart';
import 'package:mgo/cryptography/signature.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/utils/sha.dart';
import 'package:mgo/zklogin/utils.dart';

String computeZkLoginAddressFromSeed(BigInt addressSeed, String iss) {
	final addressSeedBytesBigEndian = toBigEndianBytes(addressSeed, 32);
	if (iss == 'accounts.google.com') {
		iss = 'https://accounts.google.com';
	}
	final addressParamBytes = utf8.encode(iss);
	final tmp = Uint8List(2 + addressSeedBytesBigEndian.length + addressParamBytes.length);

	tmp.setAll(0, [SIGNATURE_SCHEME_TO_FLAG.ZkLogin]);
	tmp.setAll(1, [addressParamBytes.length]);
	tmp.setAll(2, addressParamBytes);
	tmp.setAll(2 + addressParamBytes.length, addressSeedBytesBigEndian);

	return normalizeMgoAddress(
		Hex.encode(keccak256(tmp)).substring(0, MGO_ADDRESS_LENGTH * 2),
	);
}
