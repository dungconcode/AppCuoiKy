import 'package:material_ui/material_ui.dart';

const _ink = Color(0xff18343f);
const _cream = Color(0xfff4e8c8);
final midnightTheme = ThemeData.dark(useMaterial3: true).copyWith(
  scaffoldBackgroundColor: _ink,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xff68d2af),
    brightness: Brightness.dark,
  ),
  textTheme: ThemeData.dark(useMaterial3: true).textTheme.apply(
    fontFamily: 'Creepster',
    fontFamilyFallback: const <String>['GrenzeGotisch'],
  ),
  iconButtonTheme: const IconButtonThemeData(
    style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(48, 48))),
  ),
);

class ArtButton extends StatelessWidget {
  const ArtButton(
    this.label,
    this.press, {
    super.key,
    this.primary = false,
    this.skin,
  });
  final String label;
  final VoidCallback? press;
  final bool primary;
  final String? skin;
  @override
  Widget build(BuildContext context) {
    final file =
        skin ??
        'btn_${primary ? 'primary' : 'secondary'}_${press == null ? 'disabled' : 'normal'}';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        image: DecorationImage(
          fit: BoxFit.fill,
          image: AssetImage('assets/ui/buttons/$file.png'),
        ),
      ),
      child: TextButton(
        onPressed: press,
        style: TextButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          foregroundColor: primary ? _ink : Colors.white,
        ),
        child: Text(label),
      ),
    );
  }
}

class ScenePage extends StatelessWidget {
  const ScenePage({
    super.key,
    required this.scene,
    required this.children,
    this.title,
    this.align = MainAxisAlignment.end,
  });
  final String scene;
  final String? title;
  final List<Widget> children;
  final MainAxisAlignment align;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/backgrounds/bg_$scene.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (box.maxHeight - 32)
                    .clamp(0.0, double.infinity)
                    .toDouble(),
              ),
              child: Column(
                mainAxisAlignment: align,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class CheckoutMenu extends StatelessWidget {
  const CheckoutMenu({
    super.key,
    required this.play,
    required this.resume,
    required this.records,
    required this.settings,
    this.summary,
  });
  final VoidCallback play, records, settings;
  final VoidCallback? resume;
  final String? summary;
  @override
  Widget build(BuildContext context) => ScenePage(
    scene: 'menu',
    align: MainAxisAlignment.spaceBetween,
    children: [
      const Text(
        'MIDNIGHT\nCHECKOUT',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w900,
          height: 1.05,
        ),
      ),
      Column(
        children: [
          if (summary != null) Text(summary!),
          if (resume != null) ArtButton('Chơi tiếp', resume, primary: true),
          ArtButton(
            resume == null ? 'Chơi' : 'Chọn ca',
            play,
            primary: resume == null,
          ),
          Row(
            children: [
              Expanded(child: ArtButton('Kỷ lục', records)),
              Expanded(child: ArtButton('Cài đặt', settings)),
            ],
          ),
        ],
      ),
    ],
  );
}

class ShiftPause extends StatelessWidget {
  const ShiftPause({
    super.key,
    required this.backdrop,
    required this.metrics,
    required this.resume,
    required this.restart,
    required this.settings,
    required this.leave,
  });
  final Widget backdrop;
  final String metrics;
  final VoidCallback resume, restart, settings, leave;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeSemantics(child: IgnorePointer(child: backdrop)),
      const ModalBarrier(dismissible: false, color: Color(0x9910202c)),
      SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 25),
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/ui/panels/pause_glass_frame.png'),
                  fit: BoxFit.fill,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(
                          'assets/ui/panels/pause_title_plate.png',
                        ),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: const Text(
                      'TẠM DỪNG',
                      style: TextStyle(
                        color: _cream,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(metrics, textAlign: TextAlign.center),
                  ArtButton('Tiếp tục', resume, skin: 'pause_resume'),
                  ArtButton('Chơi lại', restart, skin: 'pause_secondary'),
                  ArtButton('Cài đặt', settings, skin: 'pause_secondary'),
                  ArtButton('Lưu và thoát', leave, skin: 'pause_leave'),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class ShiftSettings extends StatelessWidget {
  const ShiftSettings({
    super.key,
    required this.sound,
    required this.vibration,
    required this.reduceMotion,
    required this.onSound,
    required this.onVibration,
    required this.onMotion,
    required this.close,
  });
  final bool sound, vibration, reduceMotion;
  final ValueChanged<bool> onSound, onVibration, onMotion;
  final VoidCallback close;
  @override
  Widget build(BuildContext context) => ScenePage(
    scene: 'selection',
    title: 'Cài đặt',
    align: MainAxisAlignment.spaceAround,
    children: [
      Column(
        children: [
          SwitchListTile(
            title: const Text('Âm thanh'),
            value: sound,
            onChanged: onSound,
          ),
          SwitchListTile(
            title: const Text('Rung'),
            value: vibration,
            onChanged: onVibration,
          ),
          SwitchListTile(
            title: const Text('Giảm chuyển động'),
            value: reduceMotion,
            onChanged: onMotion,
          ),
          const ListTile(
            title: Text('Điều khiển'),
            subtitle: Text('Giữ joystick để di chuyển, hoặc vuốt trên lưới.'),
          ),
        ],
      ),
      ArtButton('Quay lại', close),
    ],
  );
}

class ShiftReceipt extends StatelessWidget {
  const ShiftReceipt({
    super.key,
    required this.title,
    required this.lines,
    this.manager = false,
  });
  final String title;
  final List<String> lines;
  final bool manager;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      image: DecorationImage(
        image: AssetImage(
          'assets/ui/panels/${manager ? 'manager_certificate' : 'result'}.png',
        ),
        fit: BoxFit.fill,
      ),
    ),
    child: DefaultTextStyle(
      style: const TextStyle(color: _ink, fontSize: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (manager)
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/ui/badges/manager_badge.png',
                height: 32,
              ),
            ),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          for (final line in lines)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(line)),
        ],
      ),
    ),
  );
}
