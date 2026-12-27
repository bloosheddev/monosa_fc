import 'widget/notice.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'config/style.dart';
import 'util/controller.dart';
import 'util/mavlink.dart';
import 'widget/button.dart';
import 'widget/status_bar.dart';
import 'pages/drone_dashboard.dart';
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
  runApp(
    Monosa(
      receiver: MavlinkReceiver(
        port: const int.fromEnvironment('MAVLINK_PORT', defaultValue: 14550),
      ),
    ),
  );
}

class Monosa extends StatelessWidget {
  final bool connected;
  final MavlinkReceiver? receiver;
  final bool startInFlight;
  const Monosa({
    super.key,
    this.receiver,
    this.connected = false,
    this.startInFlight = false,
  });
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
    home: Dashboard(
      receiver: receiver,
      connected: connected,
      startInFlight: startInFlight,
    ),
  );
}

class Dashboard extends StatefulWidget {
  final bool connected;
  final MavlinkReceiver? receiver;
  final bool startInFlight;
  const Dashboard({
    super.key,
    this.receiver,
    required this.connected,
    this.startInFlight = false,
  });
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with WidgetsBindingObserver {
  final m = Controller();
  static const home = -1, flight = 0, settings = 4, practice = 5;
  late int index;
  bool get connected => widget.connected;

  String? selectedId;
  Vehicle? get vehicle => widget.receiver?.vehicles[selectedId];

  void updateVehicles() {
    if (selectedId != null && vehicle == null) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        m.feedback(FeedbackCue.linkLost);
      }
      selectPage(home);
    } else if (index == home || selectedId != null) {
      setState(() {});
    }
  }

  void openDrone(String id) {
    if (widget.receiver?.vehicles.containsKey(id) != true) return;
    selectedId = id;
    selectPage(flight);
  }

  void selectPage(int next) {
    if (next == home) selectedId = null;
    FocusScope.of(context).unfocus();
    m.reset();
    setState(() => index = next);
  }

  StreamSubscription<dynamic>? sideUpdates;
  bool cameraOnLeft = false;
  @override
  void initState() {
    super.initState();
    index = connected || widget.startInFlight ? flight : home;
    WidgetsBinding.instance.addObserver(this);
    widget.receiver?.addListener(updateVehicles);
    widget.receiver?.start();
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
    if (oldWidget.receiver != widget.receiver) {
      oldWidget.receiver?.removeListener(updateVehicles);
      oldWidget.receiver?.stop();
      selectedId = null;
      widget.receiver?.addListener(updateVehicles);
      widget.receiver?.start();
    }
    if (oldWidget.connected != widget.connected) m.reset();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.receiver?.start();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      if (state == AppLifecycleState.paused ||
          state == AppLifecycleState.detached) {
        widget.receiver?.stop();
      }
      m.reset();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.receiver?.removeListener(updateVehicles);
    widget.receiver?.stop();
    sideUpdates?.cancel();
    m.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const names = ['Flight', 'Map', 'Telemetry', 'Console', 'Settings'],
        icons = ['drone_2', 'map', 'monitoring', 'terminal', 'settings'];
    final atHome = index == home;
    final inPractice = index == practice;
    final VoidCallback? openPractice =
        defaultTargetPlatform == TargetPlatform.android
        ? () => selectPage(practice)
        : null;
    return PopScope(
      canPop: atHome || inPractice,
      // Practice handles its own system Back and returns to Settings.
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !atHome && !inPractice) selectPage(home);
      },
      child: Scaffold(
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
                      child: IndexedStack(
                        index: atHome ? 0 : 1,
                        children: [
                          if (atHome)
                            Padding(
                              padding: EdgeInsets.only(
                                left: left,
                                right: right,
                                bottom: bottom,
                              ),
                              child: NoticeLayer(
                                page: home,
                                child: DroneDashboard(
                                  controller: m,
                                  drones: [
                                    for (final d
                                        in widget.receiver?.vehicles.values ??
                                            const <Vehicle>[])
                                      (
                                        id: d.id,
                                        name: d.name,
                                        transport: d.transport,
                                      ),
                                  ],
                                  status:
                                      widget.receiver?.status ??
                                      'MAVLink discovery is unavailable.',
                                  onOpen: openDrone,
                                  onFlight: () => selectPage(flight),
                                  onSettings: () => selectPage(settings),
                                ),
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                          Row(
                            key: const ValueKey('dashboard'),
                            children: [
                              Expanded(
                                child: NoticeLayer(
                                  page: index,
                                  child: Column(
                                    children: [
                                      VehicleStatus(
                                        left: left,
                                        connected:
                                            (vehicle != null || connected) &&
                                            !inPractice,
                                        droneName: vehicle?.name,
                                        controller: m,
                                        onBack: () => selectPage(
                                          inPractice ? settings : home,
                                        ),
                                        practice: inPractice,
                                      ),
                                      Expanded(
                                        child: IndexedStack(
                                          index: atHome ? null : index,
                                          children: [
                                            Flight(
                                              m,
                                              key: ValueKey(connected),
                                              vehicle: vehicle,
                                              connected: connected,
                                              left: left,
                                              bottom: bottom,
                                            ),
                                            Flight(
                                              m,
                                              map: true,
                                              vehicle: vehicle,
                                              connected: connected,
                                              left: left,
                                              bottom: bottom,
                                            ),
                                            insetPage(
                                              Telemetry(vehicle: vehicle),
                                            ),
                                            if (vehicle != null)
                                              insetPage(
                                                Center(
                                                  child: txt(
                                                    'Console unavailable on a read-only link',
                                                    20,
                                                    muted,
                                                  ),
                                                ),
                                              )
                                            else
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
                                                openPractice: openPractice,
                                              ),
                                            ),
                                            if (inPractice)
                                              insetPage(
                                                Practice(
                                                  m,
                                                  back: () =>
                                                      selectPage(settings),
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
                                foregroundDecoration: const BoxDecoration(
                                  border: Border(left: BorderSide(color: line)),
                                ),
                                child: Column(
                                  children: [
                                    // Keep the tabs at the same height on every page.
                                    const SizedBox(height: 84),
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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
