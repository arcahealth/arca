import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Pure-Dart text extractor for PDF documents.
///
/// Decompresses PDF FlateDecode streams and parses text rendering operators
/// (BT/ET, Tj, TJ, TD, etc.) to extract readable text without external binary dependencies.
abstract final class PdfTextExtractor {
  /// Extracts combined text from the PDF file at [file].
  static Future<String> extractText(File file) async {
    final bytes = await file.readAsBytes();
    return extractTextFromBytes(bytes);
  }

  /// Extracts combined text from the PDF [bytes].
  static String extractTextFromBytes(Uint8List bytes) {
    if (bytes.length < 8) return '';
    final header = String.fromCharCodes(bytes.take(5));
    if (!header.startsWith('%PDF-')) return '';

    final streams = _extractStreams(bytes);
    final buffer = StringBuffer();

    for (final streamData in streams) {
      final text = _extractTextFromContentStream(streamData);
      if (text.trim().isNotEmpty) {
        if (buffer.isNotEmpty) {
          buffer.writeln();
        }
        buffer.write(text.trim());
      }
    }

    return buffer.toString();
  }

  static List<Uint8List> _extractStreams(Uint8List bytes) {
    final streams = <Uint8List>[];
    final len = bytes.length;
    var i = 0;

    while (i < len - 6) {
      // Look for 'stream'
      if (bytes[i] == 0x73 && // s
          bytes[i + 1] == 0x74 && // t
          bytes[i + 2] == 0x72 && // r
          bytes[i + 3] == 0x65 && // e
          bytes[i + 4] == 0x61 && // a
          bytes[i + 5] == 0x6d) {
        // m
        var streamStart = i + 6;
        // Skip newline after 'stream'
        if (streamStart < len && bytes[streamStart] == 0x0D) streamStart++;
        if (streamStart < len && bytes[streamStart] == 0x0A) streamStart++;

        // Find matching 'endstream'
        var streamEnd = -1;
        var j = streamStart;
        while (j < len - 9) {
          if (bytes[j] == 0x65 && // e
              bytes[j + 1] == 0x6e && // n
              bytes[j + 2] == 0x64 && // d
              bytes[j + 3] == 0x73 && // s
              bytes[j + 4] == 0x74 && // t
              bytes[j + 5] == 0x72 && // r
              bytes[j + 6] == 0x65 && // e
              bytes[j + 7] == 0x61 && // a
              bytes[j + 8] == 0x6d) {
            // m
            streamEnd = j;
            break;
          }
          j++;
        }

        if (streamEnd > streamStart) {
          // Check dictionary preceding 'stream' for /Filter /FlateDecode
          final dictStart = i > 300 ? i - 300 : 0;
          final dictSnippet = String.fromCharCodes(bytes.sublist(dictStart, i));
          final isFlate = dictSnippet.contains('/FlateDecode');

          final rawStream = bytes.sublist(streamStart, streamEnd);
          if (isFlate) {
            try {
              final decompressed = zlib.decode(rawStream);
              streams.add(Uint8List.fromList(decompressed));
            } catch (_) {
              try {
                final rawDecompressed = zlib.decoder.convert(rawStream);
                streams.add(Uint8List.fromList(rawDecompressed));
              } catch (_) {
                streams.add(rawStream);
              }
            }
          } else {
            streams.add(rawStream);
          }
          i = streamEnd + 9;
        } else {
          i += 6;
        }
      } else {
        i++;
      }
    }

    return streams;
  }

  static String _extractTextFromContentStream(Uint8List streamBytes) {
    final content = latin1.decode(streamBytes);
    final textBuffer = StringBuffer();

    // Extract all BT ... ET blocks
    final btEtRegex = RegExp(r'BT\s*(.*?)\s*ET', dotAll: true);
    final matches = btEtRegex.allMatches(content);

    for (final match in matches) {
      final block = match.group(1);
      if (block == null || block.isEmpty) continue;

      // Match string literals (text) Tj
      final tjRegex = RegExp(r'\(((?:\\\(|\\\)|[^()])*)\)\s*Tj');
      for (final tjMatch in tjRegex.allMatches(block)) {
        final raw = tjMatch.group(1);
        if (raw != null) {
          final decoded = _unescapePdfString(raw);
          if (decoded.isNotEmpty) {
            textBuffer.writeln(decoded);
          }
        }
      }

      // Match array strings [(part1) 10 (part2)] TJ
      final arrayRegex = RegExp(r'\[((?:[^\[\]]|\\\[|\\\])*)\]\s*TJ');
      for (final arrMatch in arrayRegex.allMatches(block)) {
        final arrBody = arrMatch.group(1);
        if (arrBody == null) continue;

        final itemRegex = RegExp(r'\(((?:\\\(|\\\)|[^()])*)\)');
        final lineBuffer = StringBuffer();
        for (final item in itemRegex.allMatches(arrBody)) {
          final rawPart = item.group(1);
          if (rawPart != null) {
            final decoded = _unescapePdfString(rawPart);
            if (decoded.isNotEmpty) {
              if (lineBuffer.isNotEmpty && !lineBuffer.toString().endsWith(' ') && !decoded.startsWith(' ')) {
                lineBuffer.write(' ');
              }
              lineBuffer.write(decoded);
            }
          }
        }
        if (lineBuffer.isNotEmpty) {
          textBuffer.writeln(lineBuffer.toString().trim());
        }
      }

      // Match hex strings <48656c6c6f> Tj
      final hexRegex = RegExp(r'<([0-9a-fA-F]+)>\s*Tj');
      for (final hexMatch in hexRegex.allMatches(block)) {
        final hex = hexMatch.group(1);
        if (hex != null && hex.isNotEmpty) {
          final decoded = _decodeHexString(hex);
          if (decoded.isNotEmpty) {
            textBuffer.writeln(decoded);
          }
        }
      }
    }

    return textBuffer.toString();
  }

  static String _unescapePdfString(String raw) {
    final buffer = StringBuffer();
    var i = 0;
    final len = raw.length;

    while (i < len) {
      if (raw[i] == '\\' && i + 1 < len) {
        final next = raw[i + 1];
        switch (next) {
          case 'n':
            buffer.write('\n');
            i += 2;
          case 'r':
            buffer.write('\r');
            i += 2;
          case 't':
            buffer.write('\t');
            i += 2;
          case 'b':
            buffer.write('\b');
            i += 2;
          case 'f':
            buffer.write('\f');
            i += 2;
          case '(':
            buffer.write('(');
            i += 2;
          case ')':
            buffer.write(')');
            i += 2;
          case '\\':
            buffer.write('\\');
            i += 2;
          default:
            // Octal escape \ddd
            if (RegExp(r'[0-7]').hasMatch(next)) {
              var octalStr = next;
              var j = i + 2;
              while (j < len && j < i + 4 && RegExp(r'[0-7]').hasMatch(raw[j])) {
                octalStr += raw[j];
                j++;
              }
              final code = int.tryParse(octalStr, radix: 8);
              if (code != null) {
                buffer.writeCharCode(code);
              }
              i = j;
            } else {
              buffer.write(next);
              i += 2;
            }
        }
      } else {
        buffer.write(raw[i]);
        i++;
      }
    }

    return buffer.toString().trim();
  }

  static String _decodeHexString(String hex) {
    var cleanHex = hex.replaceAll(RegExp(r'\s+'), '');
    if (cleanHex.length % 2 != 0) cleanHex += '0';

    final bytes = <int>[];
    for (var i = 0; i < cleanHex.length; i += 2) {
      final byte = int.tryParse(cleanHex.substring(i, i + 2), radix: 16);
      if (byte != null) bytes.add(byte);
    }

    // Check for UTF-16BE BOM
    if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
      final chars = <int>[];
      for (var i = 2; i < bytes.length - 1; i += 2) {
        chars.add((bytes[i] << 8) | bytes[i + 1]);
      }
      return String.fromCharCodes(chars);
    }

    return utf8.decode(bytes, allowMalformed: true);
  }
}
