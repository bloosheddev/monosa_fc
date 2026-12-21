import 'widget/notice.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'config/style.dart';
import 'util/controller.dart';
import 'widget/button.dart';
import 'widget/status_bar.dart';
import 'pages/flight.dart';
import 'pages/telemetry.dart';
import 'pages/settings.dart';
import 'pages/practice.dart';
import 'pages/console.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const Monosa(connected: bool.fromEnvironment('MONOSA_DEMO')));
}

class Monosa extends StatelessWidget {
  final bool connected;
  const Monosa({super.key, this.connected = false});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Monosa FC',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Space',
      scaffoldBackgroundColor: Colors.black,
      colorSchemeSeed: lime,
    ),
    home: Dashboard(connected: connected),
  );
}

class Dashboard extends StatefulWidget {
  final bool connected;
  const Dashboard({super.key, required this.connected});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with WidgetsBindingObserver {
  final m = Controller();
  int index = 0;
  void selectPage(int next) {
    FocusScope.of(context).unfocus();
    m.reset();
    setState(() => index = next);
  }

  StreamSubscription<dynamic>? sideUpdates;
  bool cameraOnLeft = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      sideUpdates = const EventChannel('monosa/cameraOnLeft')
          .receiveBroadcastStream()
          .listen(
            (value) {
              if (mounted) setState(() => cameraOnLeft = value == true);
            },
            onError: (Object _) {
              if (mounted) setState(() => cameraOnLeft = false);
            },
          );
    }
  }

  @override
  void didUpdateWidget(Dashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.connected != widget.connected) m.reset();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      m.reset();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    sideUpdates?.cancel();
    m.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const names = ['Flight', 'Map', 'Telemetry', 'Console', 'Settings'],
        icons = ['drone_2', 'map', 'monitoring', 'terminal', 'settings'];
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, b) {
          final portrait = b.maxHeight > b.maxWidth;
          final w = portrait ? b.maxHeight : b.maxWidth,
              h = portrait ? b.maxWidth : b.maxHeight;
          if (h <= 0) return const SizedBox.shrink();
          final insets = MediaQuery.viewPaddingOf(context);
          final safe = portrait
              ? EdgeInsets.fromLTRB(
                  insets.top,
                  insets.right,
                  insets.bottom,
                  insets.left,
                )
              : insets;
          // Scale controls uniformly, then give all remaining space to the pages.
          final scale = math.min(
            (w - safe.horizontal) / 1280,
            (h - safe.vertical) / 800,
          );
          if (scale <= 0) return const SizedBox.shrink();
          final width = w / scale;
          final height = h / scale;
          final left = safe.left / scale;
          final bottom = safe.bottom / scale;
          final right = cameraOnLeft && !portrait && safe.left > 0
              ? 0.0
              : safe.right / scale;
          Widget insetPage(Widget page) => Padding(
            padding: EdgeInsets.only(left: left, bottom: bottom),
            child: page,
          );
          final keyboard = MediaQuery.viewInsetsOf(context).bottom;
          return RotatedBox(
            quarterTurns: portrait ? 1 : 0,
            child: FittedBox(
              child: SizedBox(
                width: width,
                height: height,
                child: MediaQuery.withNoTextScaling(
                  child: Padding(
                    padding: EdgeInsets.only(top: safe.top / scale),
                    child: Row(
                      key: const ValueKey('dashboard'),
                      children: [
                        Expanded(
                          child: NoticeLayer(
                            page: index,
                            child: Column(
                              children: [
                                VehicleStatus(
                                  left: left,
                                  connected: widget.connected && index != 5,
                                  practice: index == 5,
                                ),
                                Expanded(
                                  child: IndexedStack(
                                    index: index,
                                    children: [
                                      Flight(
                                        m,
                                        key: ValueKey(widget.connected),
                                        connected: widget.connected,
                                        left: left,
                                        bottom: bottom,
                                      ),
                                      Flight(
                                        m,
                                        map: true,
                                        connected: widget.connected,
                                        left: left,
                                        bottom: bottom,
                                      ),
                                      insetPage(const Telemetry()),
                                      insetPage(
                                        Console(
                                          m,
                                          math.max(
                                            0,
                                            keyboard / scale - bottom,
                                          ),
                                        ),
                                      ),
                                      insetPage(
                                        Settings(
                                          m,
                                          openPractice:
                                              defaultTargetPlatform ==
                                                  TargetPlatform.android
                                              ? () => selectPage(5)
                                              : null,
                                        ),
                                      ),
                                      if (index == 5)
                                        insetPage(
                                          Practice(
                                            m,
                                            back: () => selectPage(4),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          key: const ValueKey('navigation'),
                          width: 104 + right,
                          padding: EdgeInsets.only(
                            right: right,
                            bottom: bottom,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(left: BorderSide(color: line)),
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 72),
                              const Spacer(),
                              for (int i = 0; i < 5; i++)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: KeyBox(
                                    m,
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      spacing: 6,
                                      children: [
                                        sym(
                                          icons[i],
                                          24,
                                          index == i ? white : soft,
                                        ),
                                        txt(
                                          names[i],
                                          13,
                                          index == i ? white : soft,
                                        ),
                                      ],
                                    ),
                                    () => selectPage(i),
                                    selected: index == i,
                                    width: 80,
                                    height: 80,
                                  ),
                                ),
                              const Spacer(),
                              sym('sensors', 24, lime),
                              const SizedBox(height: 6),
                              txt('v0.1', 12, muted, true),
                              const SizedBox(height: 26),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
