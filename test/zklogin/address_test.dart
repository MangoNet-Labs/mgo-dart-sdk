import 'package:test/test.dart';
import 'package:mgo/mgo.dart';

void main() {
  test('test generates the correct address', () async {
    final result = computeZkLoginAddressFromSeed(
      BigInt.parse(
          '13322897930163218532266430409510394316985274769125667290600321564259466511711'),
      'https://accounts.google.com',
    );
    final isValid = result ==
        '0xccd8c1bb193c82362f35ac39e8d57d55cc2f315357e509299371fa29d3fddf88';
    expect(isValid, true);
  });

  test('test generates the correct address for a seed with leading zeros',
      () async {
    final result = computeZkLoginAddressFromSeed(
      BigInt.parse(
          '380704556853533152350240698167704405529973457670972223618755249929828551006'),
      'https://accounts.google.com',
    );
    final isValid = result ==
        '0x2ee8c4b06601fb0d99975d4cf3ff341c168914031951051cac44c47d2c765c6e';
    expect(isValid, true);
  });
}
