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
  final link = ValueNotifier((
    phase: 'idle',
    message: '',
    hosts: <Map<String, String>>[],
  ));
  String get phase => link.value.phase;
  String get message => link.value.message;
  List<Map<String, String>> get hosts => link.value.hosts;
  BuildContext? popup;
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
    link.value = (phase: next, message: text, hosts: devices);
    final dialog = popup;
    if (next == 'connected' &&
        dialog != null &&
        dialog.mounted &&
        ModalRoute.of(dialog)?.isCurrent == true) {
      Navigator.pop(dialog);
    }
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
    link.dispose();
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
            'Tap Pair Mac, then select your phone in System Settings → Bluetooth on your Mac. Tap Refresh after pairing.',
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
      if (down) m.feedback(FeedbackCue.contact);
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

  Future<void> openBluetooth() async {
    if (popup != null) return;
    setState(() => buttons = 0);
    m.reset();
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialog) {
        popup = dialog;
        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Material(
                type: MaterialType.transparency,
                child: MediaQuery.withNoTextScaling(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ValueListenableBuilder(
                      valueListenable: link,
                      builder: (_, state, _) => Container(
                        width: 760,
                        height: phase == 'ready' ? 468 : 312,
                        decoration: box(Colors.black, edge),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          spacing: 18,
                          children: [
                            Row(
                              children: [
                                heading('sensors', 'Bluetooth gamepad'),
                                const Spacer(),
                                action(
                                  'check',
                                  'Done',
                                  () => Navigator.pop(dialog),
                                  width: 122,
                                ),
                              ],
                            ),
                            const Divider(height: 1, color: line),
                            if (phase == 'ready')
                              hostPicker()
                            else
                              Expanded(
                                child: Center(
                                  child: Text(
                                    connected
                                        ? 'Connected to $message'
                                        : message.isEmpty
                                        ? 'Connect your phone to a computer as a wireless gamepad.'
                                        : message,
                                    textAlign: TextAlign.center,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: connected ? lime : soft,
                                    ),
                                  ),
                                ),
                              ),
                            if (phase == 'idle')
                              action(
                                'sensors',
                                'Start Bluetooth',
                                () => send('start'),
                                width: 210,
                              )
                            else
                              action(
                                'remove',
                                connected ? 'Disconnect' : 'Cancel',
                                () => send('stop'),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    popup = null;
    if (mounted && !connected && phase != 'idle') await send('stop');
  }

  // Scale the entire pad, including the listener's local coordinate space.
  Widget pad(int i, double size) => SizedBox.square(
    dimension: size,
    key: ValueKey('practice$i'),
    child: FittedBox(child: Stick(m, i)),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) widget.back();
    },
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: link,
                  builder: (_, state, _) => Row(
                    spacing: 12,
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        color: connected ? lime : muted,
                      ),
                      Expanded(
                        child: Text(
                          connected
                              ? 'Connected to $message'
                              : message.isEmpty
                              ? 'Local practice'
                              : message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 18,
                            color: connected ? lime : soft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              KeyBox(
                m,
                actionLabel('sensors', 'Bluetooth'),
                openBluetooth,
                width: 180,
                height: 56,
              ),
              KeyBox.settings(m, widget.back),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: LayoutBuilder(
              builder: (_, constraints) {
                final size = ((constraints.maxWidth - 400) / 2).clamp(
                  0.0,
                  448.0,
                );
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    pad(0, size),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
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
                                  ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: txt(m.reading, 16, lime, true),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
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
                    ),
                    pad(1, size),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
