import '../widget/notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/style.dart';
import '../util/controller.dart';
import '../widget/button.dart';

const commands = {
  'help': 'Available commands',
  'mavlink status': 'Link statistics',
  'commander status': 'Flight state',
  'gps status': 'Satellite fix',
  'listener battery_status': 'Battery readings',
  'ver all': 'Firmware details',
};
const responses = {
  'mavlink status':
      'System ID           01\nProtocol            MAVLink 2\nTransport           UDP\nPacket loss         0.2%\nLatency             32 ms',
  'commander status':
      'Vehicle type        Quadrotor\nArming state        Armed\nFlight mode         Loiter\nFailsafe            Inactive',
  'gps status':
      'Fix                 3D\nSatellites          19\nHDOP                0.82',
  'listener battery_status':
      'Remaining           84%\nVoltage             15.8 V\nCurrent             12.3 A\nConsumed            864 mAh',
  'ver all':
      'Firmware            PX4 (simulated)\nVehicle             Monosa FC',
};

class Console extends StatefulWidget {
  final Controller m;
  final double inset;
  const Console(this.m, this.inset, {super.key});
  @override
  State<Console> createState() => _ConsoleState();
}

class _ConsoleState extends State<Console> {
  final input = TextEditingController(), scroll = ScrollController();
  final log = ['mavlink status', 'commander status'];
  final history = <String>[];
  int cursor = 0;
  String result(String s) => s == 'help'
      ? [...commands.keys, 'clear'].join('\n')
      : responses[s] ??
            'Unavailable in simulation. Type help for supported commands.';
  void run(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return;
    input.clear();
    setState(() {
      history.add(s);
      cursor = history.length;
      if (s == 'clear') {
        log.clear();
      } else {
        log.add(s);
      }
      if (log.length > 100) log.removeAt(0);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final typing = widget.inset > 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        28,
        typing ? 0 : 28,
        28,
        typing ? widget.inset.clamp(0, 620) + 4 : 28,
      ),
      child: Column(
        spacing: 28,
        children: [
          if (!typing)
            Row(
              spacing: 12,
              children: [
                txt('MAVLink console', 34, white, false, true),
                const Spacer(),
                KeyBox(m, actionLabel('content_copy', 'Copy log'), () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text: log
                          .map((s) => 'nsh> $s\n${result(s)}')
                          .join('\n\n'),
                    ),
                  );
                  if (context.mounted) message(context, 'Log copied');
                }, width: 140),
                KeyBox(
                  m,
                  actionLabel('delete_sweep', 'Clear'),
                  () => setState(log.clear),
                  width: 116,
                ),
              ],
            ),
          Expanded(
            child: Row(
              spacing: 20,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(23, 19, 23, 23),
                    decoration: box(),
                    child: Column(
                      children: [
                        if (!typing) ...[
                          Row(
                            children: [
                              heading('terminal', 'PX4 shell'),
                              const Spacer(),
                              indicator('Simulation'),
                            ],
                          ),
                          const Divider(height: 38, color: line),
                          const SizedBox(height: 12),
                        ],
                        Expanded(
                          child: SingleChildScrollView(
                            controller: scroll,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (log.isEmpty)
                                  txt('Log cleared', 17, muted, true),
                                for (final s in log) ...[
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 56,
                                        child: txt('nsh>', 17, lime, true),
                                      ),
                                      Expanded(child: txt(s, 17, white, true)),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      56,
                                      8,
                                      0,
                                      18,
                                    ),
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          for (final row in result(
                                            s,
                                          ).split('\n').indexed) ...[
                                            if (row.$1 != 0)
                                              const TextSpan(text: '\n'),
                                            if (row.$2.length >= 20 &&
                                                responses.containsKey(s)) ...[
                                              TextSpan(
                                                text: row.$2
                                                    .substring(0, 20)
                                                    .padRight(21),
                                              ),
                                              TextSpan(
                                                text: row.$2.substring(20),
                                                style: const TextStyle(
                                                  color: Color(0xffe1e4e8),
                                                ),
                                              ),
                                            ] else
                                              TextSpan(text: row.$2),
                                          ],
                                        ],
                                      ),
                                      style: const TextStyle(
                                        fontFamily: 'Plex',
                                        letterSpacing: 0,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: muted,
                                        height: 1.875,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        Row(
                          spacing: 12,
                          children: [
                            Expanded(
                              child: Focus(
                                onKeyEvent: (_, e) {
                                  if (e is KeyUpEvent ||
                                      ![
                                        LogicalKeyboardKey.arrowUp,
                                        LogicalKeyboardKey.arrowDown,
                                      ].contains(e.logicalKey)) {
                                    return KeyEventResult.ignored;
                                  }
                                  cursor =
                                      (cursor +
                                              (e.logicalKey ==
                                                      LogicalKeyboardKey.arrowUp
                                                  ? -1
                                                  : 1))
                                          .clamp(0, history.length);
                                  input.text = cursor == history.length
                                      ? ''
                                      : history[cursor];
                                  return KeyEventResult.handled;
                                },
                                child: TextField(
                                  controller: input,
                                  onSubmitted: run,
                                  onTapOutside: (_) =>
                                      FocusScope.of(context).unfocus(),
                                  autocorrect: false,
                                  style: const TextStyle(
                                    fontFamily: 'Plex',
                                    letterSpacing: 0,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: const InputDecoration(
                                    filled: true,
                                    fillColor: Colors.black,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 18,
                                    ),
                                    prefixIcon: Padding(
                                      padding: EdgeInsets.only(
                                        left: 18,
                                        right: 16,
                                      ),
                                      child: Text(
                                        'nsh>',
                                        style: TextStyle(
                                          fontFamily: 'Plex',
                                          letterSpacing: 0,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 17,
                                          color: lime,
                                        ),
                                      ),
                                    ),
                                    prefixIconConstraints: BoxConstraints(),
                                    hintStyle: TextStyle(
                                      fontFamily: 'Plex',
                                      letterSpacing: 0,
                                      fontSize: 16,
                                      color: muted,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.zero,
                                      borderSide: BorderSide(color: edge),
                                    ),
                                    hintText: 'Enter command',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.zero,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.zero,
                                      borderSide: BorderSide(color: white),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            KeyBox(
                              m,
                              actionLabel('send', 'Send'),
                              () => run(input.text),
                              width: 126,
                              height: 57,
                              fill: const Color(0xff202225),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (!typing)
                  Container(
                    width: 300,
                    decoration: box(),
                    padding: const EdgeInsets.all(19),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        txt('Quick commands', 20, white, false, true),
                        const Divider(color: line),
                        for (final e in commands.entries)
                          Expanded(
                            child: KeyBox(
                              m,
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: txt(e.key, 15, white, true),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: txt(e.value, 14, muted),
                                    ),
                                  ],
                                ),
                              ),
                              () => run(e.key),
                              fill: const Color(0xff030404),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
