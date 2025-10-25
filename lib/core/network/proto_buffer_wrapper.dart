import 'dart:typed_data';

/// Wraps a Protocol Buffers binary data buffer for storage and serialization.
class ProtoBufferWrapper {
  /// The raw binary data of the Protocol Buffers message.
  final Uint8List data;

  ProtoBufferWrapper(this.data);

  /// Converts the wrapped data to a JSON-compatible map for Hive storage.
  Map<String, dynamic> toJson() {
    return {
      'proto_data': data,
      'format_version': 1, // Ensures compatibility for future versions
    };
  }

  /// Creates a [ProtoBufferWrapper] from a JSON map stored in Hive.
  factory ProtoBufferWrapper.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('proto_data')) {
      return ProtoBufferWrapper(
        Uint8List.fromList(List<int>.from(json['proto_data'])),
      );
    }
    throw FormatException('Invalid ProtoBufferWrapper format');
  }
}