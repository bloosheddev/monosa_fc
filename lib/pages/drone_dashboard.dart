import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config/style.dart';
import '../util/controller.dart';
import '../widget/button.dart';

class DroneDashboard extends StatelessWidget {
  const DroneDashboard({
    super.key,
    required this.controller,
    required this.drones,
    required this.onOpen,
    required this.status,
    required this.onFlight,
    required this.onSettings,
    required this.onPractice,
  });

  final Controller controller;
  final List<({String id, String name, String transport})> drones;
  final ValueChanged<String> onOpen;
  final String status;
  final VoidCallback onFlight, onSettings;
  final VoidCallback? onPractice;

  Widget _header() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: line)),
    ),
    child: Row(
      spacing: 12,
      children: [
        SvgPicture.string(
          '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="24">'
          '<path fill="white" d="M0 24L6 0H13L17 10L27 0H36L30 24H22L25 11L15 21L11 11L8 24Z"/></svg>',
        ),
        txt('MONOSA', 22, white, false, true),
        const Spacer(),
        KeyBox(
          controller,
          actionLabel('settings', 'Settings'),
          onSettings,
          width: 148,
          height: 56,
          fill: Colors.black,
        ),
      ],
    ),
  );

  Widget _drone(int index) {
    final drone = drones[index];
    return KeyBox(
      controller,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: Row(
            spacing: 20,
            children: [
              sym('drone_2', 32, soft),
              Expanded(child: txt(drone.name, 22, white, false, true)),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: txt(drone.transport, 17, muted, true),
              ),
              RotatedBox(quarterTurns: 3, child: sym('keyboard_arrow_down')),
            ],
          ),
        ),
      ),
      () => onOpen(drone.id),
      key: ValueKey(drone.id),
      cue: FeedbackCue.openVehicle,
      height: 80,
    );
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: Column(
      children: [
        _header(),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  txt('Drone dashboard', 34, white, false, true),
                  Expanded(
                    child: drones.isEmpty
                        ? Center(
                            child: Semantics(
                              liveRegion: true,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 18,
                                children: [
                                  sym('sensors', 56, muted),
                                  txt(status, 22, soft),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: drones.length,
                            itemBuilder: (_, index) => _drone(index),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                          ),
                  ),
                  Row(
                    children: [
                      KeyBox(
                        controller,
                        txt('Open Flight offline', 18, white, false, true),
                        onFlight,
                        width: 224,
                        height: 60,
                        fill: Colors.black,
                      ),
                      const Spacer(),
                      if (onPractice != null)
                        KeyBox(
                          controller,
                          actionLabel('gamepad', 'Practice Mode'),
                          onPractice!,
                          width: 196,
                          height: 60,
                          fill: Colors.black,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
