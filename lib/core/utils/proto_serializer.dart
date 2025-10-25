import 'package:protobuf/protobuf.dart';
import '../network/proto_buffer_wrapper.dart';
import 'dart:developer' as developer;

/// Utility class for serializing and deserializing Protocol Buffers messages.
class ProtoSerializer {
  /// Serializes a single Protocol Buffers message into a [ProtoBufferWrapper].
  static ProtoBufferWrapper serializeMessage(GeneratedMessage message) {
    return ProtoBufferWrapper(message.writeToBuffer());
  }

  /// Deserializes a [ProtoBufferWrapper] into a specific Protocol Buffers message type.
  /// Returns null if deserialization fails.
  static T? deserializeMessage<T extends GeneratedMessage>(
    ProtoBufferWrapper wrapper,
    T Function(List<int>) fromBuffer,
  ) {
    try {
      return fromBuffer(wrapper.data);
    } catch (e) {
      developer.log(
        'Error deserializing protobuf message: $e',
        name: 'ProtoSerializer',
      );
      return null;
    }
  }

  /// Serializes a list of Protocol Buffers messages into a container message.
  static ProtoBufferWrapper
  serializeList<T extends GeneratedMessage, L extends GeneratedMessage>(
    List<T> items,
    L Function() createContainer,
    void Function(L, List<T>) addItemsToContainer,
  ) {
    try {
      final container = createContainer();
      addItemsToContainer(container, items);
      return ProtoBufferWrapper(container.writeToBuffer());
    } catch (e) {
      developer.log(
        'Error serializing protobuf list: $e',
        name: 'ProtoSerializer',
      );
      rethrow;
    }
  }

  /// Deserializes a [ProtoBufferWrapper] containing a list of Protocol Buffers messages.
  /// Returns an empty list if deserialization fails.
  static List<T>
  deserializeList<T extends GeneratedMessage, L extends GeneratedMessage>(
    ProtoBufferWrapper wrapper,
    L Function(List<int>) parseContainer,
    List<T> Function(L) extractItems,
  ) {
    try {
      final container = parseContainer(wrapper.data);
      return extractItems(container);
    } catch (e) {
      developer.log(
        'Error deserializing protobuf list: $e',
        name: 'ProtoSerializer',
      );
      return [];
    }
  }

  /// Validates if the provided binary data is likely a valid Protocol Buffers message.
  /// This is a basic check and not foolproof.
  static bool isValidProtoBinary(List<int> data) {
    try {
      if (data.isEmpty) return false;

      // Check if the first byte indicates a valid field number
      final firstByte = data[0];
      final fieldNumber =
          firstByte >> 3; // Extract field number from high 5 bits
      return fieldNumber > 0; // Valid field numbers are 1-536870911
    } catch (e) {
      return false;
    }
  }
}
