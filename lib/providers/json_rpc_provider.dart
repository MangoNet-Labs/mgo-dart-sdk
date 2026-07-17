
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:mgo/cryptography/keypair.dart';
import 'package:mgo/cryptography/signature.dart';
import 'package:mgo/models/checkpoint.dart';
import 'package:mgo/models/dev_inspect_results.dart';
import 'package:mgo/models/dynamic_field.dart';
import 'package:mgo/models/object_read.dart';
import 'package:mgo/models/paged.dart';
import 'package:mgo/models/mgo_event.dart';
import 'package:mgo/rpc/client.dart';
import 'package:mgo/types/coins.dart';
import 'package:mgo/types/common.dart';
import 'package:mgo/types/event_filter.dart';
import 'package:mgo/types/framework.dart';
import 'package:mgo/types/normalized.dart';
import 'package:mgo/types/objects.dart';
import 'package:mgo/types/transactions.dart';
import 'package:mgo/types/validator.dart';
import 'package:mgo/types/version.dart';

mixin JsonRpcProvider {

  JsonRpcClient get client;

  Future<DevInspectResults> devInspectTransaction(
    String sender,
    Uint8List txBytes, {
      BigInt? gasPrice,
      String? epoch
    }
  ) async {
    final txBase64 = base64Encode(txBytes);

    final result = await client.request('mgo_devInspectTransactionBlock',
      [
        sender,
        txBase64,
        gasPrice?.toInt(),
        epoch
      ]
    );
    return DevInspectResults.fromJson(result);
  }

  Future<String> getChainIdentifier() async {
    final result = await client.request('mgo_getChainIdentifier', []);
    return result;
  }

  Future<Checkpoint> getCheckpoint(String id) async {
    final result = await client.request('mgo_getCheckpoint', [id]);
    return Checkpoint.fromJson(result);
  }

  Future<Paged<List<Checkpoint>>> getCheckpoints({
    String? cursor,
    int? limit,
    bool descendingOrder = false
  }) async {
    final result = await client.request('mgo_getCheckpoints', [cursor, limit, descendingOrder]);
    final checkPoints = Paged<List<Checkpoint>>.fromJson(result, (json) {
      return (json as List).map((e) => Checkpoint.fromJson(e)).toList();
    });
    return checkPoints;
  }

  Future<BigInt> getLatestCheckpointSequenceNumber() async {
    final result = await client.request('mgo_getLatestCheckpointSequenceNumber', []);
    return BigInt.parse(result);
  }

  Future<RpcApiVersion> getRpcApiVersion() async {
    final result = await client.request(
      'rpc.discover',
      [],
    );
    final rpcApiVersion = RpcApiVersion.parseVersion(result['info']['version']);
    return rpcApiVersion;
  }

  Future<PaginatedCoins> getCoins(String owner, {
    String? coinType,
    String? cursor,
    int? limit
  }) async {
    coinType ??= MGO_TYPE_ARG;
    final result = await client.request(
        'mgox_getCoins',
        [owner, coinType, cursor, limit]
    );
    return PaginatedCoins.fromJson(result);
  }

  Future<PaginatedCoins> getAllCoins(String owner,
      { String? cursor, int? limit}) async {
    final result = await client.request(
        'mgox_getAllCoins',
        [owner, cursor, limit]
    );
    return PaginatedCoins.fromJson(result);
  }

  Future<CoinBalance> getBalance(String owner,
      {String coinType = "0x2::mgo::MGO"}) async {
    final result = await client.request('mgox_getBalance', [owner, coinType]);
    return CoinBalance.fromJson(result);
  }

  Future<List<CoinBalance>> getBalanceBatch(List<String> owner,
      {String coinType = "0x2::mgo::MGO"}) async {
    final requests = owner.map((d) => ({
      'method': 'mgox_getBalance',
      'args': [d, coinType],
    }));

    var result = await client.batchRequest(requests);
    List<CoinBalance> coins = [];
    for(var coin in result) {
      coins.add(CoinBalance.fromJson(coin));
    }
    return coins;
  }

  Future<List<CoinBalance>> getAllBalance(String owner) async {
    final result = await client.request(
      'mgox_getAllBalances',
      [owner]
    );
    List<CoinBalance> list = [];
    for (var coin in result) {
      list.add(CoinBalance.fromJson(coin));
    }
    return list;
  }

  Future<CoinMetadataStruct> getCoinMetadata(String coinType) async {
    final result = await client.request(
        'mgox_getCoinMetadata',
        [coinType]
    );
    return CoinMetadataStruct.fromJson(result);
  }

  Future<CoinSupply> getTotalSupply(String coinType) async {
    final result = await client.request(
        'mgox_getTotalSupply',
        [coinType]
    );
    return CoinSupply.fromJson(result);
  }

  Future<List<dynamic>> getMoveFunctionArgTypes({
    required String packageId,
    required String moduleName,
    required String functionName
  }) async {
    final result = await client.request(
      'mgo_getMoveFunctionArgTypes',
      [packageId, moduleName, functionName]
    );
    return List<dynamic>.from(result);
  }

  Future<MgoMoveNormalizedFunction> getNormalizedMoveFunction(
    String packageId,
    String moduleName,
    String functionName
  ) async {
    final result = await client.request(
      'mgo_getNormalizedMoveFunction',
      [packageId, moduleName, functionName]
    );
    return MgoMoveNormalizedFunction.fromJson(result);
  }

  Future<MgoMoveNormalizedModule> getNormalizedMoveModule(
    String packageId,
    String moduleName
  ) async {
    final result = await client.request(
      'mgo_getNormalizedMoveModule',
      [packageId, moduleName]
    );
    return MgoMoveNormalizedModule.fromJson(result);
  }

  Future<MgoMoveNormalizedModules> getNormalizedMoveModulesByPackage(
    String packageId
  ) async {
    var result = await client.request(
      'mgo_getNormalizedMoveModulesByPackage',
      [packageId]
    );
    MgoMoveNormalizedModules modules = <String, MgoMoveNormalizedModule>{};
    if(result is Map) {
      for(var key in result.keys){
        modules[key] = MgoMoveNormalizedModule.fromJson(result[key]);
      }
    }
    return modules;
  }

  Future<MgoMoveNormalizedStruct> getNormalizedMoveStruct(
    String packageId,
    String moduleName,
    String structName
  ) async {
    final result = await client.request(
      'mgo_getNormalizedMoveStruct',
      [packageId, moduleName, structName]
    );
    return MgoMoveNormalizedStruct.fromJson(result);
  }

  /// Objects

  Future<PaginatedObjectsResponse> getOwnedObjects(
    String address, {
    MgoObjectDataOptions? options,
    int limit = 50,
    String? cursor,
    Map? filter,
  }) async {
    options ??= MgoObjectDataOptions();
    final result = await client.request('mgox_getOwnedObjects', [
      address,
      {"filter": filter, "options": options.toJson()},
      cursor,
      limit,
    ]);
    return PaginatedObjectsResponse.fromJson(result);
  }

  Future<List<MgoObject>> getGasObjectsOwnedByAddress(String address) async {
    final objects = await getOwnedObjects(address, options: MgoObjectDataOptions(showType: true));
    final result = objects
      .data
      .where((x) => Coin.isMGO(x))
      .map((y) => y.data!);
    return result.toList();
  }

  Future<List<MgoObject>> getObjectsOwnedByObject(String objectId) async {
    final data = await client.request(
      'mgo_getObjectsOwnedByObject',
      [objectId]
    );
    return (data as List).map((e) => MgoObject.fromJson(e)).toList();
  }

  Future<MgoObjectResponse> getObject(String objectId,
      {MgoObjectDataOptions? options}) async {
    final data = await client.request('mgo_getObject', [objectId, options?.toJson()]);
    return MgoObjectResponse.fromJson(data);
  }

	Future<ObjectRead> tryGetPastObject(
    String id,
    int version, {
      MgoObjectDataOptions? options
    }
  ) async {
		final data = await client.request(
			'mgo_tryGetPastObject',
			[id, version, options?.toJson()]
		);
    return ObjectRead.fromJson(data);
	}

  Future<List<MgoObjectResponse>> multiGetObjects(List<String> objectIds,
      {MgoObjectDataOptions? options}) async {
    final data =
        await client.request('mgo_multiGetObjects', [objectIds, options?.toJson()]);
    List<MgoObjectResponse> list = [];
    for(var response in data){
      list.add(MgoObjectResponse.fromJson(response));
    }
    return list;
  }

  Future<PaginatedTransactionResponse> queryTransactionBlocks(
      Map filter,
      {MgoTransactionBlockResponseOptions? options,
      int? limit,
      String? cursor,
      bool descendingOrder = true}) async {
    final data = await client.request('mgox_queryTransactionBlocks', [
      {
        "filter": filter,
        "options": options?.toJson()
      },
      cursor,
      limit,
      descendingOrder
    ]);
    return PaginatedTransactionResponse.fromJson(data);
  }

  Future<MgoTransactionBlockResponse> getTransactionBlock(
      TransactionDigest digest,
      {MgoTransactionBlockResponseOptions? options}) async {
    final data = await client
        .request('mgo_getTransactionBlock', [digest, options?.toJson()]);
    return MgoTransactionBlockResponse.fromJson(data);
  }

  Future<List<MgoTransactionBlockResponse>> multiGetTransactionBlocks(
      List<TransactionDigest> digests,
      {MgoTransactionBlockResponseOptions? options}) async {
    final data = await client.request(
        'mgo_multiGetTransactionBlocks', [digests, options?.toJson()]);
    List<MgoTransactionBlockResponse> list = [];
    for (var response in data) {
      list.add(MgoTransactionBlockResponse.fromJson(response));
    }
    return list;
  }

  Future<MgoTransactionBlockResponse> executeTransactionBlock(
    String transactionBlockBase64,
    List<String> signature, {
    MgoTransactionBlockResponseOptions? options,
    @Deprecated('requestType will be ignored by JSON RPC in the future')
    ExecuteTransaction requestType = ExecuteTransaction.WaitForEffectsCert,
  }) async {
    final data = await client.request('mgo_executeTransactionBlock', [
      transactionBlockBase64,
      signature,
      options?.toJson()
    ]);

    final result = MgoTransactionBlockResponse.fromJson(data);

    if (requestType == ExecuteTransaction.WaitForLocalExecution) {
      try {
        await waitForTransaction(result.digest);
      } catch (e) {
        // Ignore error while waiting for transaction
      }
    }

    return MgoTransactionBlockResponse.fromJson(data);
  }

  Future<BigInt> getTotalTransactionBlocks() async {
    final data = await client.request('mgo_getTotalTransactionBlocks', []);
    return BigInt.parse(data);
  }

  Future<BigInt> getReferenceGasPrice() async {
    final data = await client.request('mgox_getReferenceGasPrice', []);
    return BigInt.parse(data);
  }

  Future<MgoSystemStateSummary> getLatestMgoSystemState() async {
    final data = await client.request('mgox_getLatestMgoSystemState', []);
    return MgoSystemStateSummary.fromJson(data);
  }

  Future<ValidatorsApy> getValidatorsApy() async {
    final data = await client.request('mgox_getValidatorsApy', []);
    return ValidatorsApy.fromJson(data);
  }

  // Future<ValidatorsApys> getValidatorsApy() async {
  //   final result = await client.request('mgox_getValidatorsApy');
  //   return ValidatorsApys.fromJson(result);
  // }

  Future<List<DelegatedStake>> getStakes(MgoAddress address) async {
    final data = await client.request('mgox_getStakes', [address]);
    List<DelegatedStake> delegatedStakes = [];
    for(var value in data){
      delegatedStakes.add(DelegatedStake.fromJson(value));
    }
    return delegatedStakes;
  }

  Future<List<DelegatedStake>> getStakesByIds(List<ObjectId> stakedMgoIds) async {
    final data = await client.request('mgox_getStakesByIds', [stakedMgoIds]);
    List<DelegatedStake> delegatedStakes = [];
    for(var value in data){
      delegatedStakes.add(DelegatedStake.fromJson(value));
    }
    return delegatedStakes;
  }

  Future<CommitteeInfo> getCommitteeInfo([String? epoch]) async {
    final data = await client.request('mgox_getCommitteeInfo', [epoch]);
    return CommitteeInfo.fromJson(data);
  }

  Future<MgoObjectRef?> getObjectRef(String objectId) async {
    final data = await getObject(objectId);
    return getObjectReference(data);
  }

  Future<List<MgoObjectResponse>> getObjectBatch(List<String> objectIds) async {
    final requests = objectIds.map((id) => ({
      'method': 'mgo_getObject',
      'args': [id],
    }));
    final dataList = await client.batchRequest(requests);

    final result = (dataList as List)
      .map((data) => MgoObjectResponse.fromJson(data))
      .toList();
    return result;
  }

  /// Query Transactions
  Future<(List<MgoTransactionBlockResponse> data, String?, String?)> getTransactions(
    String address, {
    MgoTransactionBlockResponseOptions? options,
    TransactionDigest? filterFromCursor,
    TransactionDigest? filterToCursor,
    int? limit,
    bool descendingOrder = true,
  }) async {
    final filterFromAddressQuery = queryTransactionBlocks(
        {'FromAddress': address},
        options: options,
        cursor: filterFromCursor,
        limit: limit,
        descendingOrder: descendingOrder);
    final filterToAddressQuery = queryTransactionBlocks(
        {'ToAddress': address},
        options: options,
        cursor: filterToCursor,
        limit: limit,
        descendingOrder: descendingOrder);

    final result = await Future.wait([filterFromAddressQuery, filterToAddressQuery]);

    final fromResult = result[0];
    final toResult = result[1];
    final txs = fromResult.data;
    final nextFromCursor = fromResult.hasNextPage ? fromResult.nextCursor : null;
    final nextToCursor = toResult.hasNextPage ? toResult.nextCursor : null;
    final digests = txs.isNotEmpty ? txs.map((e) => e.digest).toList() : [];
    if (digests.isEmpty) {
      return (toResult.data, nextFromCursor, nextToCursor);
    }

    for (var item in toResult.data) {
      if (digests.contains(item.digest)) {
        continue;
      }

      txs.add(item);
    }
    return (txs, nextFromCursor, nextToCursor);
  }


  Future<List<MgoTransactionBlockResponse>> getTransactionBlockBatch(
    List<TransactionDigest> digests,
  [MgoTransactionBlockResponseOptions? options]
  ) async {
    final requests = digests.map((d) => ({
      'method': 'mgo_getTransactionBlock',
      'args': [d, options?.toJson()],
    }));
    final result = await client.batchRequest(requests) as List;
    if (result.isEmpty) return <MgoTransactionBlockResponse>[];
    final resp = result.map((e) => MgoTransactionBlockResponse.fromJson(e));
    return resp.toList();
  }

  Future<MgoExecuteTransactionResponse> executeTransaction({
    required Uint8List txnBytes,
    required SignatureScheme signatureScheme,
    required Uint8List signature,
    required PublicKey pubkey,
    MgoTransactionBlockResponseOptions? options,
    @Deprecated('requestType will be ignored by JSON RPC in the future')
    ExecuteTransaction requestType = ExecuteTransaction.WaitForEffectsCert,
  }) async {
    final serializedSig = <int>[];
    serializedSig.add(SIGNATURE_SCHEME_TO_FLAG.schemeToFlag(signatureScheme));
    serializedSig.addAll(signature);
    serializedSig.addAll(pubkey.toRawBytes());
    final result = await executeTransactionBlock(
      base64Encode(txnBytes),
      [base64Encode(serializedSig)],
      options: options ?? MgoTransactionBlockResponseOptions(
        showInput: true,
        showEffects: true,
        showEvents: true,
        showObjectChanges: true,
        showBalanceChanges: true,
      ),
      requestType: requestType,
    );
    return result;
  }

  /// Events

  Future<List<MgoEvent>> getEvents(String txDigest) async {
    final result = await client.request('mgo_getEvents', [txDigest]);
    final events = (result as List).map((e) => MgoEvent.fromJson(e)).toList();
    return events;
  }

  Future<Paged<List<MgoEvent>>> queryEvents(
    Map query,
    {String? cursor,
    int? limit,
    bool descendingOrder = false}
  ) async {
    final result = await client.request(
      'mgox_queryEvents',
      [
        query,
        cursor,
        limit,
        descendingOrder
      ]
    );

    final events = Paged<List<MgoEvent>>.fromJson(result, (json) {
      return (json as List).map((e) => MgoEvent.fromJson(e)).toList();
    });
    return events;
  }

  Future<Paged<List<MgoEvent>>> queryEventsByFilter(
    EventFilter filter,
    {String? cursor,
    int? limit,
    bool descendingOrder = false}
  ) async {
    return await queryEvents(
      filter.toJson(),
      cursor: cursor,
      limit: limit,
      descendingOrder: descendingOrder
    );
  }

  Future<Paged<List<MgoEvent>>> queryTransactionEvents(
    TransactionDigest digest,
    {String? cursor,
    int limit = 1,
    bool descendingOrder = true}
  ) async {
    final query = { "Transaction": digest };
    final result = await queryEvents(
      query,
      limit: limit,
      descendingOrder: descendingOrder,
      cursor: cursor
    );
    return result;
  }

  Future<DryRunTransactionBlockResponse> dryRunTransactionBlock(String txBytes) async {
    final result = await client.request(
      'mgo_dryRunTransactionBlock',
      [txBytes],
    );
    return DryRunTransactionBlockResponse.fromJson(result);
  }

  Future<MgoObjectResponse> getDynamicFieldObject(
    String parentObjectId,
    String nameType,
    String nameValue
  ) async {
    final params = {"type": nameType, "value": nameValue};
    final data = await client.request('mgox_getDynamicFieldObject', [parentObjectId, params]);
    return MgoObjectResponse.fromJson(data);
  }

  Future<DynamicFieldPage> getDynamicFields(
    String parentId, {
    String? cursor,
    int? limit,
  }) async {
    final result = await client.request(
      'mgox_getDynamicFields',
      [parentId, cursor, limit],
    );
    return DynamicFieldPage.fromJson(result);
  }

  Future<dynamic> getCurrentEpoch() async {
    return await client.request('mgox_getCurrentEpoch');
  }

  Future<String?> resolveNameServiceAddress(String name) async {
    return await client.request(
      'mgox_resolveNameServiceAddress',
      [name]
    );
  }

  Future<Paged<List<String>>?> resolveNameServiceNames(
    String address, {
    String? cursor,
    int? limit
  }) async {
    final result = await client.request(
      'mgox_resolveNameServiceNames',
      [address, cursor, limit]
    );
    final names = Paged<List<String>>.fromJson(result, (json) {
      return List<String>.from(json as List);
    });
    return names;
  }

	Future<dynamic> getProtocolConfig([String? version]) async {
		return await client.request(
			'mgo_getProtocolConfig',
			[version]
		);
	}

  Future<MgoTransactionBlockResponse> waitForTransaction(
    TransactionDigest digest, {
    MgoTransactionBlockResponseOptions? options,
    int timeout = 60 * 1000,
    int pollInterval = 2 * 1000
  }) async {
    MgoTransactionBlockResponse? resp;
    final timeoutDuration = Duration(milliseconds: timeout);

    await Future.doWhile(() async {
      try {
        resp = await getTransactionBlock(digest, options: options);
        return false;
      } catch (e) {
        await Future.delayed(Duration(milliseconds: pollInterval));
        return true;
      }
    }).timeout(timeoutDuration);

    return resp ?? (throw TimeoutException('Operation timed out', timeoutDuration));
  }

}
