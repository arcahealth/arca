import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    appDirectory: 'example/',
    configDirectory: '.',
    dartPackageName: 'apple_vision_nsdatadetector',
    dartOut: 'lib/src/nsdatadetector_api.g.dart',
    dartOptions: DartOptions(),
    swiftOut: 'ios/apple_vision_nsdatadetector/Sources/apple_vision_nsdatadetector/NsDataDetectorApi.g.swift',
    swiftOptions: SwiftOptions(
      useFfi: true,
      ffiModuleName: 'apple_vision_nsdatadetector',
      includeErrorClass: true,
      errorClassName: 'NsDataDetectorPigeonError',
    ),
  ),
)
class NsDataDetectorMatch {
  NsDataDetectorMatch({
    required this.text,
    required this.type,
    required this.startOffset,
    required this.endOffset,
    this.isoDate,
    this.url,
    this.phoneNumber,
  });

  String text;
  String type;
  int startOffset;
  int endOffset;
  String? isoDate;
  String? url;
  String? phoneNumber;
}

@HostApi()
abstract class AppleVisionNsDataDetectorHostApi {
  @async
  List<NsDataDetectorMatch> detectMatches(
    String text,
    List<String> checkingTypes,
  );
}
