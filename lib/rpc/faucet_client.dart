
import 'package:mgo/http/http.dart';
import 'package:mgo/types/faucet.dart';

class FaucetClient {

  final String endpoint;
  FaucetClient(this.endpoint);

  Future<FaucetResponse> requestMgoFromFaucetV0(String recipient) async {
    final data = {
      "FixedAmountRequest": {
        "recipient": recipient
      }
    };

    final resp = await http.post(endpoint + "/gas", data: data);
    return FaucetResponse.fromJson(resp.data);
  }

  Future<BatchFaucetResponse> requestMgoFromFaucetV1(String recipient) async {
    final data = {
      "FixedAmountRequest": {
        "recipient": recipient
      }
    };

    final resp = await http.post(endpoint + "/v1/gas", data: data);
    return BatchFaucetResponse.fromJson(resp.data);
  }

  Future<BatchStatusFaucetResponse> getFaucetRequestStatus(String taskId) async {
    final resp = await http.get(endpoint + "/v1/status/$taskId");
    return BatchStatusFaucetResponse.fromJson(resp.data);
  }

}
