package dev.arca.mlkit_entity_extraction

import com.google.mlkit.common.model.DownloadConditions
import com.google.mlkit.common.model.RemoteModelManager
import com.google.mlkit.nl.entityextraction.Entity
import com.google.mlkit.nl.entityextraction.EntityExtraction
import com.google.mlkit.nl.entityextraction.EntityExtractionRemoteModel
import com.google.mlkit.nl.entityextraction.EntityExtractor
import com.google.mlkit.nl.entityextraction.EntityExtractorOptions
import io.flutter.embedding.engine.plugins.FlutterPlugin
import java.util.concurrent.ConcurrentHashMap
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withContext

/**
 * Android Flutter plugin exposing Google ML Kit Entity Extraction via Pigeon JNI Native Interop.
 */
class MlkitEntityExtractionPlugin : FlutterPlugin, MlkitEntityExtractionHostApi {
  private val registrar = MlkitEntityExtractionHostApiRegistrar()
  private val extractors = ConcurrentHashMap<String, EntityExtractor>()

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    registrar.register(this, binding)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    registrar.unregister(this, binding)
    for (extractor in extractors.values) {
      extractor.close()
    }
    extractors.clear()
  }

  override suspend fun isModelDownloaded(languageTag: String): Boolean =
    withContext(Dispatchers.IO) {
      val modelId = resolveModelIdentifier(languageTag)
      val model = EntityExtractionRemoteModel.Builder(modelId).build()
      try {
        RemoteModelManager.getInstance().isModelDownloaded(model).await()
      } catch (e: CancellationException) {
        throw e
      } catch (e: FlutterError) {
        throw e
      } catch (e: Exception) {
        throw FlutterError(
          code = "model-check-failed",
          message = e.message ?: "Failed to check ML Kit entity extraction model status.",
        )
      }
    }

  override suspend fun downloadModel(languageTag: String, requireWifi: Boolean) {
    withContext(Dispatchers.IO) {
      val modelId = resolveModelIdentifier(languageTag)
      val conditionsBuilder = DownloadConditions.Builder()
      if (requireWifi) {
        conditionsBuilder.requireWifi()
      }
      val conditions = conditionsBuilder.build()
      try {
        getOrCreateExtractor(modelId).downloadModelIfNeeded(conditions).await()
      } catch (e: CancellationException) {
        throw e
      } catch (e: FlutterError) {
        throw e
      } catch (e: Exception) {
        throw FlutterError(
          code = "model-download-failed",
          message = e.message ?: "Failed to download ML Kit entity extraction model.",
        )
      }
    }
  }

  override suspend fun deleteModel(languageTag: String) {
    withContext(Dispatchers.IO) {
      val modelId = resolveModelIdentifier(languageTag)
      extractors.remove(modelId)?.close()
      val model = EntityExtractionRemoteModel.Builder(modelId).build()
      try {
        RemoteModelManager.getInstance().deleteDownloadedModel(model).await()
      } catch (e: CancellationException) {
        throw e
      } catch (e: FlutterError) {
        throw e
      } catch (e: Exception) {
        throw FlutterError(
          code = "model-delete-failed",
          message = e.message ?: "Failed to delete ML Kit entity extraction model.",
        )
      }
    }
  }

  override suspend fun extractEntities(text: String, languageTag: String): List<ExtractedEntity> =
    withContext(Dispatchers.IO) {
      if (text.isEmpty()) {
        return@withContext emptyList()
      }
      val modelId = resolveModelIdentifier(languageTag)
      val annotations =
        try {
          getOrCreateExtractor(modelId).annotate(text).await()
        } catch (e: CancellationException) {
          throw e
        } catch (e: FlutterError) {
          throw e
        } catch (e: Exception) {
          throw FlutterError(
            code = "entity-extraction-failed",
            message = e.message ?: "Failed to extract entities from text.",
          )
        }

      buildList {
        for (annotation in annotations) {
          val startOffset = annotation.start.toLong()
          val endOffset = annotation.end.toLong()
          val annotatedText = annotation.annotatedText
          for (entity in annotation.entities) {
            add(mapEntity(annotatedText, startOffset, endOffset, entity))
          }
        }
      }
    }

  private fun resolveModelIdentifier(languageTag: String): String {
    return EntityExtractorOptions.fromLanguageTag(languageTag)
      ?: throw FlutterError(
        code = "unsupported-language",
        message = "Unsupported ML Kit entity extraction language tag: $languageTag",
      )
  }

  private fun getOrCreateExtractor(modelId: String): EntityExtractor {
    return extractors.computeIfAbsent(modelId) { id ->
      EntityExtraction.getClient(EntityExtractorOptions.Builder(id).build())
    }
  }

  private fun mapEntity(
    annotatedText: String,
    startOffset: Long,
    endOffset: Long,
    entity: Entity,
  ): ExtractedEntity {
    val type: ExtractedEntityType
    var rawValue: String? = null
    var timestampMillis: Long? = null

    when (entity.type) {
      Entity.TYPE_ADDRESS -> {
        type = ExtractedEntityType.ADDRESS
      }
      Entity.TYPE_DATE_TIME -> {
        type = ExtractedEntityType.DATE_TIME
        timestampMillis = entity.asDateTimeEntity()?.timestampMillis
      }
      Entity.TYPE_EMAIL -> {
        type = ExtractedEntityType.EMAIL
      }
      Entity.TYPE_FLIGHT_NUMBER -> {
        type = ExtractedEntityType.FLIGHT_NUMBER
        val flight = entity.asFlightNumberEntity()
        if (flight != null) {
          rawValue = "${flight.airlineCode}${flight.flightNumber}".ifEmpty { null }
        }
      }
      Entity.TYPE_IBAN -> {
        type = ExtractedEntityType.IBAN
        rawValue = entity.asIbanEntity()?.iban
      }
      Entity.TYPE_ISBN -> {
        type = ExtractedEntityType.ISBN
        rawValue = entity.asIsbnEntity()?.isbn
      }
      Entity.TYPE_MONEY -> {
        type = ExtractedEntityType.MONEY
        val money = entity.asMoneyEntity()
        if (money != null) {
          rawValue =
            if (money.fractionalPart == 0) {
              "${money.unnormalizedCurrency} ${money.integerPart}"
            } else {
              "${money.unnormalizedCurrency} ${money.integerPart}.${money.fractionalPart}"
            }
        }
      }
      Entity.TYPE_PAYMENT_CARD -> {
        type = ExtractedEntityType.PAYMENT_CARD
        rawValue = entity.asPaymentCardEntity()?.paymentCardNumber
      }
      Entity.TYPE_PHONE -> {
        type = ExtractedEntityType.PHONE
      }
      Entity.TYPE_TRACKING_NUMBER -> {
        type = ExtractedEntityType.TRACKING_NUMBER
        rawValue = entity.asTrackingNumberEntity()?.parcelTrackingNumber
      }
      Entity.TYPE_URL -> {
        type = ExtractedEntityType.URL
      }
      else -> {
        type = ExtractedEntityType.UNKNOWN
      }
    }

    return ExtractedEntity(
      text = annotatedText,
      type = type,
      startOffset = startOffset,
      endOffset = endOffset,
      rawValue = rawValue,
      timestampMillis = timestampMillis,
    )
  }
}
