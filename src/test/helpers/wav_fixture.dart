import 'dart:convert';
import 'dart:typed_data';

Uint8List pcmWav({
  int sampleRate = 8000,
  double seconds = 2,
  bool oddMetadata = false,
}) {
  final samples = (sampleRate * seconds).round();
  final metadataLength = oddMetadata ? 12 : 0;
  final bytes = Uint8List(44 + metadataLength + samples * 2);
  final data = ByteData.sublistView(bytes);
  void text(int at, String value) =>
      bytes.setRange(at, at + value.length, ascii.encode(value));
  text(0, 'RIFF');
  data.setUint32(4, bytes.length - 8, Endian.little);
  text(8, 'WAVE');
  text(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, sampleRate, Endian.little);
  data.setUint32(28, sampleRate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  if (oddMetadata) {
    text(36, 'JUNK');
    data.setUint32(40, 3, Endian.little);
    text(44, 'abc');
  }
  text(36 + metadataLength, 'data');
  data.setUint32(40 + metadataLength, samples * 2, Endian.little);
  return bytes;
}
