import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    appDirectory: 'example/',
    configDirectory: './',
    dartPackageName: 'apple_vision_nltagger',
    dartOut: 'lib/src/nltagger_api.g.dart',
    dartOptions: DartOptions(),
    swiftOut: 'ios/apple_vision_nltagger/Sources/apple_vision_nltagger/NlTaggerApi.g.swift',
    swiftOptions: SwiftOptions(
      useFfi: true,
      ffiModuleName: 'apple_vision_nltagger',
      includeErrorClass: true,
      errorClassName: 'NlTaggerPigeonError',
    ),
  ),
)
class NlTagDto {
  NlTagDto({
    required this.text,
    required this.tag,
    required this.scheme,
    required this.startOffset,
    required this.endOffset,
  });

  String text;
  String tag;
  String scheme;
  int startOffset;
  int endOffset;
}

@HostApi()
abstract class AppleVisionNlTaggerHostApi {
  @async
  List<NlTagDto> tagText(
    String text,
    List<String> schemes,
    bool omitWhitespace,
    bool omitPunctuation,
    bool joinNames,
  );

  String? dominantLanguage(String text);
}
