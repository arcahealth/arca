import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    appDirectory: 'example/',
    dartOut: 'lib/src/entity_extraction_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/dev/arca/mlkit_entity_extraction/EntityExtractionApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'dev.arca.mlkit_entity_extraction',
      useJni: true,
    ),
  ),
)
enum ExtractedEntityType {
  address,
  dateTime,
  email,
  flightNumber,
  iban,
  isbn,
  money,
  paymentCard,
  phone,
  trackingNumber,
  url,
  unknown,
}

class ExtractedEntity {
  ExtractedEntity({
    required this.text,
    required this.type,
    required this.startOffset,
    required this.endOffset,
    this.rawValue,
    this.timestampMillis,
  });

  String text;
  ExtractedEntityType type;
  int startOffset;
  int endOffset;
  String? rawValue;
  int? timestampMillis;
}

@HostApi()
abstract class MlkitEntityExtractionHostApi {
  @async
  bool isModelDownloaded(String languageTag);

  @async
  void downloadModel(String languageTag, bool requireWifi);

  @async
  void deleteModel(String languageTag);

  @async
  List<ExtractedEntity> extractEntities(String text, String languageTag);
}
