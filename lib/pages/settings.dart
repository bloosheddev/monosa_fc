import 'package:flutter/material.dart';
import '../config/style.dart';
import '../util/controller.dart';
import '../widget/button.dart';
import '../widget/stick.dart';

class Settings extends StatelessWidget {
  final Controller m;
  final VoidCallback? openPractice;
  const Settings(this.m, {super.key, this.openPractice});
  Widget card(String icon, String name, List<Widget> children) => Container(
    padding: const EdgeInsets.all(24),
    decoration: box(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [heading(icon, name), ...children],
    ),
  );
  Widget tabs(List<String> labels, int selected, ValueChanged<int> choose) =>
      Row(
        spacing: 10,
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: KeyBox(m, txt(labels[i], 16, white, false, true), () {
                choose(i);
                m.reset();
              }, selected: selected == i),
            ),
        ],
      );
  Widget toggle(String label, bool value, VoidCallback action) => Semantics(
    toggled: value,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        m.update(action);
        m.feedback();
      },
      child: Container(
        height: 58,
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: line)),
        ),
        child: Row(
          children: [
            Expanded(child: txt(label)),
            const SizedBox(width: 12),
            Container(
              width: 54,
              height: 30,
              decoration: box(
                value ? const Color(0xff202225) : panel,
                value ? white : edge,
                2,
              ),
              padding: const EdgeInsets.all(3),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 150),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  color: value ? lime : muted,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: m,
    builder: (_, _) => Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 28,
        children: [
          Row(
            children: [
              txt('Controller settings', 34, white, false, true),
              const Spacer(),
              if (openPractice != null)
                KeyBox(
                  m,
                  txt('Practice Mode', 15, white, false, true),
                  openPractice!,
                  width: 208,
                  height: 44,
                ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Expanded(
                child: card('drone_2', 'Stick layout', [
                  tabs(
                    ['Mode 1', 'Mode 2'],
                    m.mode2 ? 1 : 0,
                    (i) => m.mode2 = i == 1,
                  ),
                  SizedBox(
                    height: 276,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (int i = 0; i < 2; i++)
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 14,
                            children: [
                              Stick(m, i, preview: true),
                              txt(
                                '${m.throttle == i ? "Throttle" : "Pitch"} / ${i == 0 ? "Yaw" : "Roll"}',
                                16,
                                muted,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  toggle('Hold both sticks on release', m.hold, () {
                    m.hold = !m.hold;
                    m.reset();
                  }),
                  toggle('Show stick values', m.show, () => m.show = !m.show),
                ]),
              ),
              Expanded(
                child: Column(
                  spacing: 16,
                  children: [
                    card('tune', 'Stick response', [
                      txt('Sensitivity'),
                      tabs(
                        ['Low', 'Medium', 'High'],
                        m.sensitivity,
                        (i) => m.sensitivity = i,
                      ),
                      txt('Center dead zone'),
                      tabs(['2%', '5%', '10%'], m.zone, (i) => m.zone = i),
                    ]),
                    card('sensors', 'Feedback', [
                      toggle(
                        'Haptic feedback',
                        m.haptic,
                        () => m.haptic = !m.haptic,
                      ),
                      toggle('Audio alerts', m.audio, () => m.audio = !m.audio),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
