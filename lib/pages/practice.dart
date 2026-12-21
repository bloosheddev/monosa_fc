import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/style.dart';
import '../util/controller.dart';
import '../util/gamepad.dart';
import '../widget/button.dart';
import '../widget/stick.dart';

class Practice extends StatefulWidget {
  final Controller model;
  final VoidCallback back;
  const Practice(this.model, {super.key, required this.back});
  @override
  State<Practice> createState() => _PracticeState();
}

class _PracticeState extends State<Practice> with WidgetsBindingObserver {
  static const channel = MethodChannel('monosa/practice');
  Controller get m => widget.model;
  String phase = 'idle', message = '';
  List<Map<String, String>> hosts = [];
  Timer? tick;
  bool dirty = false;
  int buttons = 0;
  bool get connected => phase == 'connected';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    channel.setMethodCallHandler((call) async {
      if (!mounted || call.method != 'state') return;
      final data = call.arguments as Map;
      final devices = (data['hosts'] as List)
          .map((item) => Map<String, String>.from(item))
          .toList();
      updateState(data['phase'], data['message'], devices);
    });
    m.addListener(changed);
  }

  void updateState(
    String next,
    String text,
    List<Map<String, String>> devices,
  ) {
    if (phase != next) {
      tick?.cancel();
      buttons = 0;
      m.reset();
      if (next == 'connected') {
        // Coalesce high-frequency pointer moves. Native sends neutral on connect.
        tick = Timer.periodic(const Duration(milliseconds: 16), (_) {
          if (dirty && connected) {
            dirty = false;
            send('report', gamepadReport(m, buttons));
          }
        });
      }
    }
    setState(() {
      phase = next;
      message = text;
      hosts = devices;
    });
  }

  void changed() {
    dirty = true;
  }

  Future<void> send(String method, [Object? arg]) async {
    try {
      await channel.invokeMethod<void>(method, arg);
    } on MissingPluginException {
      if (!mounted) return;
      updateState(
        'idle',
        'Bluetooth gamepad requires an Android build with Practice Mode.',
        [],
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      updateState('idle', e.message ?? 'Bluetooth unavailable.', []);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      if (buttons != 0) setState(() => buttons = 0);
      if (connected) send('report', Uint8List(6));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    m.removeListener(changed);
    tick?.cancel();
    channel.setMethodCallHandler(null);
    send('stop');
    super.dispose();
  }

  Widget action(
    String icon,
    String title,
    VoidCallback tap, {
    double width = 180,
  }) => KeyBox(m, actionLabel(icon, title), tap, width: width, height: 52);

  Widget hostPicker() => Expanded(
    child: Container(
      decoration: box(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            children: [
              heading('sensors', 'Paired devices'),
              const Spacer(),
              action('add', 'Pair Mac', () => send('pair'), width: 136),
              const SizedBox(width: 12),
              action('sensors', 'Refresh', () => send('refresh'), width: 136),
            ],
          ),
          txt(
            'For a new Mac, tap Pair Mac and allow visibility. On your Mac, open System Settings → Bluetooth, connect to this phone, then refresh here.',
            16,
            soft,
          ),
          Expanded(
            child: hosts.isEmpty
                ? Center(child: txt('No paired devices yet', 16, muted))
                : ListView.separated(
                    itemCount: hosts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final host = hosts[i];
                      return KeyBox(
                        m,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  host['name']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: white,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              txt(host['id']!, 14, muted, true),
                              const SizedBox(width: 20),
                              txt('Connect', 16, lime),
                            ],
                          ),
                        ),
                        () => send('connect', host['id']),
                        height: 52,
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );

  Widget faceButton(int bit, String label) {
    void change(bool down) {
      if (down) m.feedback(stick: true);
      setState(() => buttons = down ? buttons | bit : buttons & ~bit);
      if (connected) send('report', gamepadReport(m, buttons));
    }

    final active = buttons & bit != 0;
    return Listener(
      onPointerDown: (_) => change(true),
      onPointerCancel: (_) => change(false),
      onPointerUp: (_) => change(false),
      child: Container(
        width: 56,
        height: 52,
        alignment: Alignment.center,
        decoration: box(active ? line : panel, active ? white : edge),
        child: txt(label, 18, active ? lime : white, true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) widget.back();
    },
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        spacing: 20,
        children: [
          Row(
            children: [
              txt('Bluetooth gamepad', 34, white, false, true),
              const Spacer(),
              action('settings', 'Settings', widget.back, width: 150),
            ],
          ),
          Row(
            spacing: 12,
            children: [
              sym('sensors', 24, connected ? lime : muted),
              Expanded(
                child: Text(
                  connected
                      ? 'Connected to $message'
                      : message.isEmpty
                      ? 'Local practice'
                      : message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: connected ? lime : soft,
                    fontSize: 18,
                  ),
                ),
              ),
              if (phase == 'idle')
                action(
                  'sensors',
                  'Start Bluetooth',
                  () => send('start'),
                  width: 196,
                )
              else
                action(
                  'remove',
                  connected ? 'Disconnect' : 'Cancel',
                  () => send('stop'),
                ),
            ],
          ),
          if (phase == 'ready')
            hostPicker()
          else
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 14,
                  children: [
                    sym('gamepad', 52, connected ? lime : muted),
                    txt(
                      connected
                          ? 'Gamepad connected'
                          : phase == 'idle'
                          ? 'Practice with both sticks'
                          : 'Waiting for Bluetooth',
                      26,
                      white,
                      false,
                      true,
                    ),
                    txt(
                      connected
                          ? 'Open RO-DRONE on your Mac and check the stick directions.'
                          : 'Start Bluetooth to send gamepad input to a paired computer.',
                      17,
                      muted,
                    ),
                  ],
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Stick(m, 0, key: const ValueKey('practice0')),
              Column(
                spacing: 16,
                children: [
                  txt(m.mode2 ? 'MODE 2' : 'MODE 1', 14, muted, true),
                  ListenableBuilder(
                    listenable: m,
                    builder: (_, _) => SizedBox(
                      height: 24,
                      child:
                          m.show &&
                              (m.touching.contains(true) ||
                                  m.axes.any((p) => p != Offset.zero))
                          ? txt(m.reading, 16, lime, true)
                          : null,
                    ),
                  ),
                  Row(
                    spacing: 12,
                    children: [
                      faceButton(1, 'A'),
                      faceButton(2, 'B'),
                      faceButton(4, 'X'),
                      faceButton(8, 'Y'),
                    ],
                  ),
                  action('my_location', 'Center sticks', m.reset),
                ],
              ),
              Stick(m, 1, key: const ValueKey('practice1')),
            ],
          ),
        ],
      ),
    ),
  );
}
