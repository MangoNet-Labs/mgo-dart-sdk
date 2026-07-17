import 'package:meta/meta.dart';

@immutable
final class MgoUrls {
  const MgoUrls._();

  static const String mainnet = "https://mainnet.mangonet.io";
  static const String testnet = "https://fullnode.testnet2.mangonetwork.io";
  static const String devnet = "https://fullnode.devnet.mangonetwork.io";

  static const String faucetDev = "https://faucet.devnet.mangonetwork.io";
  static const String faucetTest = "https://faucet.testnet.mangonetwork.io";

  static const String webSocketMainnet = 'wss://mainnet.mangonet.io';
  static const String webSocketTestnet = 'wss://fullnode.testnet2.mangonetwork.io';
  static const String webSocketDevnet = 'wss://fullnode.devnet.mangonetwork.io';
}
