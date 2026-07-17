
import 'package:test/test.dart';
import 'package:mgo/cryptography/signature.dart';
import 'package:mgo/mgo_account.dart';

void main() {

  test('test isValidAddress', () {
    expect(MgoAccount.isValidAddress(''), false);
    expect(MgoAccount.isValidAddress(' '), false);
    expect(MgoAccount.isValidAddress('0xAAAAAAAAAAAAAAAAAAA'), false);
    expect(MgoAccount.isValidAddress('0xAAAAAAAAAAAAAAAAAAA'), false);
    expect(MgoAccount.isValidAddress('0xggd66378f4470078fbdfcaa8f6f0b94b585cfe0a6a8a2a944862b3733b2e37b1'), false);
    expect(MgoAccount.isValidAddress('0Xeed66378f4470078fbdfcaa8f6f0b94b585cfe0a6a8a2a944862b3733b2e37b1'), false);
    expect(MgoAccount.isValidAddress('0xeed66378f4470078fbdfcaa8f6f0b94b585cfe0a6a8a2a944862b3733b2e37b1'), true);

  });

  test('test encode bech32 private key', () {
    final account1 = MgoAccount.fromPrivateKey(
      "0x9dd9ae36ee51b912a0364c58c1f21333bcdad2d91911aa127226c512be285102",
      SignatureScheme.Ed25519
    );
    expect(account1.privateKey(), "mgoprivkey1qzwant3kaegmjy4qxex93s0jzvemekkjmyv3r2sjwgnv2y479pgsy097p5x");
    expect(account1.getAddress(), "0xa5e89746faca93d71c40e5c50e11f1cdef7860177adb4928e44124c69fd2780f");

    final account2 = MgoAccount.fromPrivateKey(
      "0xeea84be738c59f56ee94dae8fd5a68082d4579ed38548d6ec4017da6c5619bf3",
      SignatureScheme.Ed25519
    );
    expect(account2.privateKey(), "mgoprivkey1qrh2sjl88rze74hwjndw3l26dqyz63tea5u9frtwcsqhmfk9vxdlxx2n5xh");
    expect(account2.getAddress(), "0x35a496fcd8e33770cea887c1f409143802b907e68fefd7598288f2044b179eab");

    final account3 = MgoAccount.fromPrivateKey(
      "0x91e8808c489ee0cc99c2edf79e63be6a144f8f600c7411bc2e806f7255710674",
      SignatureScheme.Ed25519
    );
    expect(account3.privateKey(), "mgoprivkey1qzg73qyvfz0wpnyectkl08nrhe4pgnu0vqx8gydu96qx7uj4wyr8ge3q87w");
    expect(account3.getAddress(), "0x2b775ceb7056c7fb4961473314fb508b69b9f10c285a38f30db8ab128484151c");

    final account4 = MgoAccount.fromPrivateKey(
      "0x829c19b0682724588bf3c5a846506743e9b88ba2b2cfea0ba14a85917a57ab99",
      SignatureScheme.Secp256k1
    );
    expect(account4.privateKey(), "mgoprivkey1qxpfcxdsdqnjgkyt70z6s3jsvap7nwyt52evl6st599gtyt6274ejtq8t9d");
    expect(account4.getAddress(), "0xf938177aa0375b9d6c7cce13468a132ec2b90207af3b9d73b76fa621f2f60a3f");

    final account5 = MgoAccount.fromPrivateKey(
      "346938e2fdaebd7381eb00d454b21ae8bdc211bdcb5c53c476de7d712393b549",
      SignatureScheme.Secp256r1
    );
    expect(account5.privateKey(), "mgoprivkey1qg6xjw8zlkht6uupavqdg49jrt5tmss3hh94c57ywm086ufrjw65jwdugya");
    expect(account5.getAddress(), "0x4bcadca5b5aa3cfcf63ba3a90e8cb1dfb16b60c5371ba58d0d34048bc95757d8");

  });

  test('test decode bech32 private key', () {
    final account1 = MgoAccount.fromPrivateKey(
      "mgoprivkey1qzwant3kaegmjy4qxex93s0jzvemekkjmyv3r2sjwgnv2y479pgsy097p5x"
    );
    expect(account1.privateKey(), "mgoprivkey1qzwant3kaegmjy4qxex93s0jzvemekkjmyv3r2sjwgnv2y479pgsy097p5x");
    expect(account1.getAddress(), "0xa5e89746faca93d71c40e5c50e11f1cdef7860177adb4928e44124c69fd2780f");

    final account2 = MgoAccount.fromPrivateKey(
      "mgoprivkey1qrh2sjl88rze74hwjndw3l26dqyz63tea5u9frtwcsqhmfk9vxdlxx2n5xh"
    );
    expect(account2.privateKey(), "mgoprivkey1qrh2sjl88rze74hwjndw3l26dqyz63tea5u9frtwcsqhmfk9vxdlxx2n5xh");
    expect(account2.getAddress(), "0x35a496fcd8e33770cea887c1f409143802b907e68fefd7598288f2044b179eab");

    final account3 = MgoAccount.fromPrivateKey(
      "mgoprivkey1qzg73qyvfz0wpnyectkl08nrhe4pgnu0vqx8gydu96qx7uj4wyr8ge3q87w"
    );
    expect(account3.privateKey(), "mgoprivkey1qzg73qyvfz0wpnyectkl08nrhe4pgnu0vqx8gydu96qx7uj4wyr8ge3q87w");
    expect(account3.getAddress(), "0x2b775ceb7056c7fb4961473314fb508b69b9f10c285a38f30db8ab128484151c");

    final account4 = MgoAccount.fromPrivateKey(
      "mgoprivkey1qxpfcxdsdqnjgkyt70z6s3jsvap7nwyt52evl6st599gtyt6274ejtq8t9d"
    );
    expect(account4.privateKey(), "mgoprivkey1qxpfcxdsdqnjgkyt70z6s3jsvap7nwyt52evl6st599gtyt6274ejtq8t9d");
    expect(account4.getAddress(), "0xf938177aa0375b9d6c7cce13468a132ec2b90207af3b9d73b76fa621f2f60a3f");

    final account5 = MgoAccount.fromPrivateKey(
      "mgoprivkey1qg6xjw8zlkht6uupavqdg49jrt5tmss3hh94c57ywm086ufrjw65jwdugya"
    );
    expect(account5.privateKey(), "mgoprivkey1qg6xjw8zlkht6uupavqdg49jrt5tmss3hh94c57ywm086ufrjw65jwdugya");
    expect(account5.getAddress(), "0x4bcadca5b5aa3cfcf63ba3a90e8cb1dfb16b60c5371ba58d0d34048bc95757d8");

  });

}
