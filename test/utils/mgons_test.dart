
import 'package:test/test.dart';
import 'package:mgo/utils/mgons.dart';

void main() {

  group('isValidMgoNSName', () {
    test('valid MgoNS names', () {
      expect(isValidMgoNSName('example.mgo'),true);
      expect(isValidMgoNSName('EXAMPLE.mgo'),true);
      expect(isValidMgoNSName('@example'),true);
      expect(isValidMgoNSName('1.example.mgo'),true);
      expect(isValidMgoNSName('1@example'),true);
      expect(isValidMgoNSName('a.b.c.example.mgo'),true);
      expect(isValidMgoNSName('A.B.c.123@Example'),true);
      expect(isValidMgoNSName('1-a@1-b'),true);
      expect(isValidMgoNSName('1-a.1-b.mgo'),true);
      expect(isValidMgoNSName('-@test'),false);
      expect(isValidMgoNSName('-1@test'),false);
      expect(isValidMgoNSName('test@-'),false);
      expect(isValidMgoNSName('test@-1'),false);
      expect(isValidMgoNSName('test@-a'),false);
      expect(isValidMgoNSName('test.mgo2'),false);
      expect(isValidMgoNSName('.mgo2'),false);
      expect(isValidMgoNSName('test@'),false);
      expect(isValidMgoNSName('@@'),false);
      expect(isValidMgoNSName('@@test'),false);
      expect(isValidMgoNSName('test@test.test'),false);
      expect(isValidMgoNSName('@test.test'),false);
      expect(isValidMgoNSName('#@test'),false);
      expect(isValidMgoNSName('test@#'),false);
      expect(isValidMgoNSName('test.#.mgo'),false);
      expect(isValidMgoNSName('#.mgo'),false);
      expect(isValidMgoNSName('@.test.sue'),false);

      expect(isValidMgoNSName(''), false);
      expect(isValidMgoNSName(' '), false);
      expect(isValidMgoNSName('-.mgo'), false);
      expect(isValidMgoNSName('--.mgo'), false);
      expect(isValidMgoNSName('-hello.mgo'), false);
      expect(isValidMgoNSName('hello-.mgo'), false);
      expect(isValidMgoNSName('-hello-.mgo'), false);
      expect(isValidMgoNSName('hello--world.mgo'), false);
      expect(isValidMgoNSName(String.fromCharCodes(List<int>.filled(64, 48)) + ".mgo"), false);
      expect(isValidMgoNSName('hello.mgo'), true);
      expect(isValidMgoNSName('hello-world.mgo'), true);
      expect(isValidMgoNSName(String.fromCharCodes(List<int>.filled(1, 48)) + ".mgo"), true);
      expect(isValidMgoNSName(String.fromCharCodes(List<int>.filled(2, 48)) + ".mgo"), true);
      expect(isValidMgoNSName(String.fromCharCodes(List<int>.filled(3, 48)) + ".mgo"), true);
      expect(isValidMgoNSName(String.fromCharCodes(List<int>.filled(63, 48)) + ".mgo"), true);

      expect(isValidMgoNSName('example.mgo'), true);
      expect(isValidMgoNSName('test.example.mgo'), true);
      expect(isValidMgoNSName('valid-domain.mgo'), true);
      expect(isValidMgoNSName('another.valid-domain.mgo'), true);
      expect(isValidMgoNSName('hello.mgo'), true);
      expect(isValidMgoNSName('1.example.mgo'), true);
      expect(isValidMgoNSName('a.mgo'), true);
      expect(isValidMgoNSName('he-llo.mgo'), true);
      expect(isValidMgoNSName('helloworld.mgo'), true);
      expect(isValidMgoNSName('hel-lo.wor-ld.mgo'), true);

      expect(isValidMgoNSName('invalid_domain.mgo'), false);
      expect(isValidMgoNSName('invalid-.mgo'), false);
      expect(isValidMgoNSName('hello-.mgo'), false);
      expect(isValidMgoNSName('toolongpartofthedomainnamethatshouldnotmatchthisexpressionbecauseitislongerthansixtytwocharacters.mgo'), false);
      expect(isValidMgoNSName('1-.mgo'), false);
      expect(isValidMgoNSName('hello--world.mgo'), false);
      expect(isValidMgoNSName('-hello.mgo'), false);
      expect(isValidMgoNSName('hello-.mgo'), false);
      expect(isValidMgoNSName('hello..mgo'), false);
      expect(isValidMgoNSName('hel..lo.mgo'), false);
      expect(isValidMgoNSName('hello world.mgo'), false);
      expect(isValidMgoNSName('hello@world.mgo'), false);
      expect(isValidMgoNSName('hello#world.mgo'), false);
      expect(isValidMgoNSName('mgo'), false);
      expect(isValidMgoNSName('hello-.world.mgo'), false);
      expect(isValidMgoNSName('hello.-world.mgo'), false);
      expect(isValidMgoNSName('hello.world.mgo-'), false);


      expect(isValidMgoNSName('example@mgo'), true);
      expect(isValidMgoNSName('test.example@mgo'), true);
      expect(isValidMgoNSName('valid-domain@mgo'), true);
      expect(isValidMgoNSName('another.valid-domain@mgo'), true);
      expect(isValidMgoNSName('hello@mgo'), true);
      expect(isValidMgoNSName('1.example@mgo'), true);
      expect(isValidMgoNSName('a@mgo'), true);
      expect(isValidMgoNSName('he-llo@mgo'), true);
      expect(isValidMgoNSName('helloworld@mgo'), true);
      expect(isValidMgoNSName('hel-lo.wor-ld@mgo'), true);

      expect(isValidMgoNSName('invalid_domain@mgo'), false);
      expect(isValidMgoNSName('invalid-@mgo'), false);
      expect(isValidMgoNSName('hello-@mgo'), false);
      expect(isValidMgoNSName('toolongpartofthedomainnamethatshouldnotmatchthisexpressionbecauseitislongerthansixtytwocharacters@mgo'), false);
      expect(isValidMgoNSName('1-@mgo'), false);
      expect(isValidMgoNSName('hello--world@mgo'), false);
      expect(isValidMgoNSName('-hello@mgo'), false);
      expect(isValidMgoNSName('hello-@mgo'), false);
      expect(isValidMgoNSName('hello.@mgo'), false);
      expect(isValidMgoNSName('hel..lo@mgo'), false);
      expect(isValidMgoNSName('hello world@mgo'), false);
      expect(isValidMgoNSName('hello@world@mgo'), false);
      expect(isValidMgoNSName('hello#world@mgo'), false);
      expect(isValidMgoNSName('mgo'), false);
      expect(isValidMgoNSName('hello-.world@mgo'), false);
      expect(isValidMgoNSName('hello.-world@mgo'), false);
      expect(isValidMgoNSName('hello.world@mgo-'), false);
    });
  });

  group('normalizeMgoNSName', () {

    Matcher throwError(String message) {
      return throwsA((predicate((e) => e is ArgumentError && e.message == message)));
    }

    test('normalize MgoNS names', ()  {
      expect(normalizeMgoNSName('example.mgo'),'@example');
      expect(normalizeMgoNSName('EXAMPLE.mgo'),'@example');
      expect(normalizeMgoNSName('@example'),'@example');
      expect(normalizeMgoNSName('1.example.mgo'),'1@example');
      expect(normalizeMgoNSName('1@example'),'1@example');
      expect(normalizeMgoNSName('a.b.c.example.mgo'),'a.b.c@example');
      expect(normalizeMgoNSName('A.B.c.123@Example'),'a.b.c.123@example');
      expect(normalizeMgoNSName('1-a@1-b'),'1-a@1-b');
      expect(normalizeMgoNSName('1-a.1-b.mgo'),'1-a@1-b');

      expect(normalizeMgoNSName('example.mgo', MgoNSType.dot),'example.mgo');
      expect(normalizeMgoNSName('EXAMPLE.mgo', MgoNSType.dot),'example.mgo');
      expect(normalizeMgoNSName('@example', MgoNSType.dot),'example.mgo');
      expect(normalizeMgoNSName('1.example.mgo', MgoNSType.dot),'1.example.mgo');
      expect(normalizeMgoNSName('1@example', MgoNSType.dot),'1.example.mgo');
      expect(normalizeMgoNSName('a.b.c.example.mgo', MgoNSType.dot),'a.b.c.example.mgo');
      expect(normalizeMgoNSName('A.B.c.123@Example', MgoNSType.dot),'a.b.c.123.example.mgo');
      expect(normalizeMgoNSName('1-a@1-b', MgoNSType.dot),'1-a.1-b.mgo');
      expect(normalizeMgoNSName('1-a.1-b.mgo', MgoNSType.dot),'1-a.1-b.mgo');

      expect(() => normalizeMgoNSName('-@test'), throwError('Invalid MgoNS name -@test'));
      expect(() => normalizeMgoNSName('-1@test'), throwError('Invalid MgoNS name -1@test'));
      expect(() => normalizeMgoNSName('test@-'), throwError('Invalid MgoNS name test@-'));
      expect(() => normalizeMgoNSName('test@-1'), throwError('Invalid MgoNS name test@-1'));
      expect(() => normalizeMgoNSName('test@-a'), throwError('Invalid MgoNS name test@-a'));
      expect(() => normalizeMgoNSName('test.mgo2'), throwError('Invalid MgoNS name test.mgo2'));
      expect(() => normalizeMgoNSName('.mgo2'), throwError('Invalid MgoNS name .mgo2'));
      expect(() => normalizeMgoNSName('test@'), throwError('Invalid MgoNS name test@'));
      expect(() => normalizeMgoNSName('@@'), throwError('Invalid MgoNS name @@'));
      expect(() => normalizeMgoNSName('@@test'), throwError('Invalid MgoNS name @@test'));
      expect(() => normalizeMgoNSName('test@test.test'), throwError(
        'Invalid MgoNS name test@test.test',
      ));
      expect(() => normalizeMgoNSName('@test.test'), throwError('Invalid MgoNS name @test.test'));
      expect(() => normalizeMgoNSName('#@test'), throwError('Invalid MgoNS name #@test'));
      expect(() => normalizeMgoNSName('test@#'), throwError('Invalid MgoNS name test@#'));
      expect(() => normalizeMgoNSName('test.#.mgo'), throwError('Invalid MgoNS name test.#.mgo'));
      expect(() => normalizeMgoNSName('#.mgo'), throwError('Invalid MgoNS name #.mgo'));
      expect(() => normalizeMgoNSName('@.test.sue'), throwError('Invalid MgoNS name @.test.sue'));

    });
  });

}
