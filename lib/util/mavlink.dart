import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

@immutable
class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.transport,
    required this.systemId,
    required this.version,
    required this.armed,
    this.altitude,
    this.groundSpeed,
    this.verticalSpeed,
  });

  final String id, name, transport;
  final int systemId, version;
  final bool armed;
  final double? altitude, groundSpeed, verticalSpeed;

  Vehicle _position([
    double? altitude,
    double? groundSpeed,
    double? verticalSpeed,
  ]) => Vehicle(
    id: id,
    name: name,
    transport: transport,
    systemId: systemId,
    version: version,
    armed: armed,
    altitude: altitude,
    groundSpeed: groundSpeed,
    verticalSpeed: verticalSpeed,
  );
}

class MavlinkReceiver extends ChangeNotifier {
  MavlinkReceiver({this.port = 14550});

  final int port;
  static const _timeout = Duration(seconds: 5);
  final _vehicles = <String, Vehicle>{};
  final _heartbeats = <String, Timer>{};
  final _positions = <String, Timer>{};
  final _components = <String, int>{};
  RawDatagramSocket? _socket;
  Future<void>? _started;
  int _generation = 0;
  bool _disposed = false;
  String _status = 'Discovery stopped';

  String get status => _status;
  Map<String, Vehicle> get vehicles => UnmodifiableMapView(_vehicles);

  Future<void> start() {
    if (_disposed) return Future.value();
    return _started ??= _listen(++_generation);
  }

  Future<void> _listen(int generation) async {
    void failed() {
      if (generation == _generation) {
        _reset('Unable to listen on UDP port $port');
        notifyListeners();
      }
    }

    try {
      final socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        port,
        reuseAddress: false,
      );
      if (generation != _generation) {
        socket.close();
        return;
      }
      _socket = socket;
      socket.writeEventsEnabled = false;
      socket.listen(
        (event) {
          if (generation != _generation || event != RawSocketEvent.read) return;
          try {
            final packet = socket.receive();
            if (packet != null) ingest(packet.data, packet.address.address);
          } on SocketException {
            failed();
          }
        },
        onError: (Object error) => failed(),
        onDone: failed,
      );
      _status = 'Waiting for a MAVLink heartbeat on UDP ${socket.port}';
      notifyListeners();
    } on SocketException {
      failed();
    } on ArgumentError {
      failed();
    }
  }

  void _reset(String status) {
    _generation++;
    _started = null;
    _socket?.close();
    _socket = null;
    for (final timer in _heartbeats.values.followedBy(_positions.values)) {
      timer.cancel();
    }
    _heartbeats.clear();
    _positions.clear();
    _components.clear();
    _vehicles.clear();
    _status = status;
  }

  void stop() {
    if (_disposed) return;
    _reset('Discovery stopped');
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _reset('Discovery stopped');
    super.dispose();
  }

  /// Accept complete frames from one UDP datagram, including bundled frames.
  void ingest(Uint8List bytes, String address) {
    if (_disposed || address.isEmpty) return;
    var changed = false;
    var offset = 0;
    while (offset + 8 <= bytes.length) {
      final start = offset;
      final v2 = bytes[start] == 0xfd;
      if (!v2 && bytes[start] != 0xfe) break;
      final payload = start + (v2 ? 10 : 6);
      final length = bytes[start + 1];
      final flags = v2 ? bytes[start + 2] : 0;
      final end = payload + length;
      offset = end + 2 + (flags & 1 == 1 ? 13 : 0);
      if (offset > bytes.length) break;
      if (flags != 0) continue;
      final system = bytes[start + (v2 ? 5 : 3)];
      final component = bytes[start + (v2 ? 6 : 4)];
      if (system == 0 || component == 0) continue;
      final message = v2
          ? bytes[start + 7] | bytes[start + 8] << 8 | bytes[start + 9] << 16
          : bytes[start + 5];
      if (message == 0) {
        if (length != 9) continue;
      } else if (message == 33) {
        if (length == 0 || length > 28 || (!v2 && length != 28)) continue;
      } else {
        continue;
      }
      if (!_validCrc(bytes, start + 1, end, message == 0 ? 50 : 104)) continue;
      final id = '$address:$system';
      final previous = _vehicles[id];
      if (message == 0) {
        // Vehicle types and flight stacks from minimal.xml (8 is INVALID).
        final vehicleType = switch (bytes[payload + 4]) {
          <= 4 ||
          >= 7 && <= 17 ||
          >= 19 && <= 24 ||
          28 ||
          29 ||
          35 ||
          43 ||
          45 ||
          46 ||
          47 => true,
          _ => false,
        };
        final autopilot = bytes[payload + 5];
        if (!vehicleType ||
            autopilot == 8 ||
            autopilot > 22 ||
            bytes[payload + 8] != 3) {
          continue;
        }
        final sameSource = _components[id] == component;
        if (!sameSource) _positions.remove(id)?.cancel();
        _components[id] = component;
        _vehicles[id] = Vehicle(
          id: id,
          name: 'MAVLink $system',
          transport: 'UDP · $address',
          systemId: system,
          version: v2 ? 2 : 1,
          armed: bytes[payload + 6] & 0x80 != 0,
          altitude: sameSource ? previous?.altitude : null,
          groundSpeed: sameSource ? previous?.groundSpeed : null,
          verticalSpeed: sameSource ? previous?.verticalSpeed : null,
        );
        _heartbeats[id]?.cancel();
        _heartbeats[id] = Timer(_timeout, () {
          _heartbeats.remove(id);
          _positions.remove(id)?.cancel();
          _components.remove(id);
          _vehicles.remove(id);
          notifyListeners();
        });
      } else {
        if (previous == null || _components[id] != component) continue;
        // MAVLink 2 strips trailing zero bytes, including partial fields.
        final data = ByteData.sublistView(
          Uint8List(28)..setRange(0, length, bytes, payload),
        );
        final north = data.getInt16(20, Endian.little);
        final east = data.getInt16(22, Endian.little);
        _vehicles[id] = previous._position(
          data.getInt32(16, Endian.little) / 1000,
          math.sqrt(north * north + east * east) / 100,
          -data.getInt16(24, Endian.little) / 100,
        );
        _positions[id]?.cancel();
        _positions[id] = Timer(_timeout, () {
          _positions.remove(id);
          _vehicles[id] = _vehicles[id]!._position();
          notifyListeners();
        });
      }
      changed = true;
    }
    if (changed) notifyListeners();
  }

  // CRC-16/MCRF4XX covers the header without magic, payload and CRC_EXTRA.
  static bool _validCrc(Uint8List bytes, int start, int end, int extra) {
    var crc = 0xffff;
    for (var i = start; i <= end; i++) {
      var value = (i == end ? extra : bytes[i]) ^ (crc & 0xff);
      value ^= (value << 4) & 0xff;
      crc = (crc >> 8) ^ (value << 8) ^ (value << 3) ^ (value >> 4);
    }
    return crc == (bytes[end] | bytes[end + 1] << 8);
  }
}
