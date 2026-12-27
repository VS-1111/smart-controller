import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const bg = Color(0xFF0E1530), panel = Color(0xFF1A2348), accent = Color(0xFF3DE0D0),
    gold = Color(0xFFFFC857), danger = Color(0xFFFF5C7A);

class SecondScreen extends StatefulWidget {
  const SecondScreen({super.key});
  @override
  State<SecondScreen> createState() => _HomeState();
}

class _HomeState extends State<SecondScreen> {
  int tab = 0, temp = 25, mode = 0, fan = 0;
  String tv = 'SAMSUNG', ac = 'GREE';
  bool acOn = false, signal = false;
  Timer? repeat;

  Future<void> run(Future<bool> Function() send) async {
    feedback();
    setState(() => signal = true);
    final ok = await send();
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    setState(() => signal = false);
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('បញ្ជូនសញ្ញា IR មិនបាន')));
    }
  }

  void acSend() => run(() => sendAc(ac, acOn, temp, mode, fan));
  void acChange(VoidCallback f) {
    setState(() { f(); acOn = true; });
    acSend();
  }

  Widget btn(Widget child, VoidCallback tap,
          {Color color = panel, bool hold = false, double size = 64}) =>
      GestureDetector(
        onLongPressStart: hold
            ? (_) => repeat = Timer.periodic(const Duration(milliseconds: 250), (_) => tap())
            : null,
        onLongPressEnd: hold ? (_) => repeat?.cancel() : null,
        onLongPressCancel: hold ? () => repeat?.cancel() : null,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
              borderRadius: BorderRadius.circular(22),
              enableFeedback: false,
              onTap: tap,
              child: SizedBox(width: size, height: size, child: Center(child: child))),
        ),
      );

  Widget key(String k, Object face, {Color color = panel, bool hold = false}) => btn(
      face is IconData
          ? Icon(face, size: 28)
          : Text('$face', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      () => run(() => sendTv(tv, k)), color: color, hold: hold);

  Widget row(List<Widget> c) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: c));

  Widget chips(List<String> items, String sel, ValueChanged<String> pick) => row([
        for (final i in items)
          ChoiceChip(label: Text(i), selected: i == sel, onSelected: (_) {
            feedback();
            setState(() => pick(i));
          })
      ]);

  List<Widget> tvPage() => [
        chips(['LG', 'SAMSUNG', 'SONY'], tv, (v) => tv = v),
        row([key('power', Icons.power_settings_new, color: danger),
          key('input', Icons.input), key('mute', Icons.volume_off)]),
        row([key('volUp', 'VOL+', hold: true), key('up', Icons.keyboard_arrow_up),
          key('chUp', 'CH+', hold: true)]),
        row([key('left', Icons.keyboard_arrow_left), key('ok', 'OK', color: const Color(0xFF14786F)),
          key('right', Icons.keyboard_arrow_right)]),
        row([key('volDown', 'VOL−', hold: true), key('down', Icons.keyboard_arrow_down),
          key('chDown', 'CH−', hold: true)]),
        row([key('back', Icons.arrow_back), key('home', Icons.home), key('menu', Icons.menu)]),
        const SizedBox(height: 12),
        for (final r in ['123', '456', '789']) row([for (final n in r.split('')) key(n, n)]),
        row([key('0', '0')]),
      ];

  List<Widget> acPage() => [
        chips(['LG', 'GREE'], ac, (v) => ac = v),
        const SizedBox(height: 16),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: acOn ? (temp - 16) / 14 : 0),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) => CustomPaint(
                painter: Dial(v, mode == 3 ? gold : accent), child: child),
            child: SizedBox(
              width: 240, height: 240,
              child: Center(child: Text(acOn ? '$temp°' : 'OFF',
                  style: const TextStyle(fontSize: 68, fontWeight: FontWeight.w200))),
            ),
          ),
        ),
        row([
          btn(const Icon(Icons.remove), () => acChange(() => temp = max(16, temp - 1))),
          btn(const Icon(Icons.power_settings_new), () {
            setState(() => acOn = !acOn);
            acSend();
          }, color: danger, size: 80),
          btn(const Icon(Icons.add), () => acChange(() => temp = min(30, temp + 1))),
        ]),
        const SizedBox(height: 16),
        row([
          for (final (i, m) in [Icons.ac_unit, Icons.water_drop, Icons.air, Icons.wb_sunny].indexed)
            btn(Icon(m, color: mode == i ? bg : Colors.white), () => acChange(() => mode = i),
                color: mode == i ? accent : panel)
        ]),
        row([
          for (final (i, f) in ['Auto', '1', '2', '3'].indexed)
            btn(Text(f), () => acChange(() => fan = i), color: fan == i ? const Color(0xFF14786F) : panel)
        ]),
      ];

  @override
  void dispose() {
    repeat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: bg,
          title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Smart Controller', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            Text('BY: VEASNA', style: TextStyle(fontSize: 12, color: gold)),
          ]),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Icon(Icons.sensors, color: signal ? accent : Colors.white24),
            )
          ],
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: tab == 0 ? tvPage() : acPage()),
        bottomNavigationBar: NavigationBar(
          backgroundColor: panel,
          selectedIndex: tab,
          onDestinationSelected: (i) {
            feedback();
            setState(() => tab = i);
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.tv), label: 'ទូរទស្សន៍'),
            NavigationDestination(icon: Icon(Icons.ac_unit), label: 'ម៉ាស៊ីនត្រជាក់'),
          ],
        ),
      );
}

class Dial extends CustomPainter {
  Dial(this.value, this.color);
  final double value;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(12);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..color = panel;
    canvas.drawArc(r, pi * .75, pi * 1.5, false, p);
    canvas.drawArc(r, pi * .75, pi * 1.5 * value + .01, false, p..color = color);
  }

  @override
  bool shouldRepaint(Dial old) => old.value != value || old.color != color;
}

// ===== IR =====

const _ch = MethodChannel('veasna/ir');
void feedback() => _ch.invokeMethod('feedback');
Future<bool> _send(int freq, List<int> p) async =>
    await _ch.invokeMethod<bool>('send', {'freq': freq, 'pattern': p}) ?? false;

List<int> _bits(int v, int n, int mark, int one, int zero, {bool msb = false}) => [
      for (var i = 0; i < n; i++) ...[mark, (v >> (msb ? n - 1 - i : i)) & 1 == 1 ? one : zero]
    ];

const tvKeys = ['power','volUp','volDown','mute','chUp','chDown','input','up','down',
  'left','right','ok','back','home','menu','1','2','3','4','5','6','7','8','9','0'];

const _codes = {
  'LG': [0x08,0x02,0x03,0x09,0x00,0x01,0x0B,0x40,0x41,0x07,0x06,0x44,0x28,0x7C,0x43,
    0x11,0x12,0x13,0x14,0x15,0x16,0x17,0x18,0x19,0x10],
  'SAMSUNG': [0x02,0x07,0x0B,0x0F,0x12,0x10,0x01,0x60,0x61,0x65,0x62,0x68,0x58,0x79,0x1A,
    0x04,0x05,0x06,0x08,0x09,0x0A,0x0C,0x0D,0x0E,0x11],
  'SONY': [21,18,19,20,16,17,37,116,117,52,51,101,99,96,96,0,1,2,3,4,5,6,7,8,9],
};

Future<bool> sendTv(String brand, String key) {
  final c = _codes[brand]![tvKeys.indexOf(key)];
  if (brand == 'SONY') {
    // SIRC 12-bit, sent 3 times
    final f = [2400, 600];
    for (var i = 0; i < 7; i++) { f.addAll([(c >> i) & 1 == 1 ? 1200 : 600, 600]); }
    for (var i = 0; i < 5; i++) { f.addAll([i == 0 ? 1200 : 600, 600]); }
    f.last = 25000;
    return _send(40000, [...f, ...f, ...f]);
  }
  final lg = brand == 'LG';
  final a = lg ? 0x04 : 0x07;
  final data = a | ((lg ? a ^ 0xFF : a) << 8) | (c << 16) | ((c ^ 0xFF) << 24);
  return _send(38000, [lg ? 9000 : 4500, 4500, ..._bits(data, 32, 560, 1690, 560), 560]);
}

/// mode: 0 cool, 1 dry, 2 fan, 3 heat. fan: 0 auto, 1..3
Future<bool> sendAc(String brand, bool on, int temp, int mode, int fan) {
  if (brand == 'LG') {
    var code = 0x88C0050; // off
    if (on) {
      code = 0x8800000 | ([0, 1, 2, 4][mode] << 12) | ((temp - 15) << 8) | ([5, 0, 2, 4][fan] << 4);
    }
    var sum = 0;
    for (var s = 4; s < 20; s += 4) { sum += (code >> s) & 0xF; }
    code = (code & ~0xF) | (sum & 0xF);
    return _send(38000, [8500, 4250, ..._bits(code, 28, 550, 1600, 550, msb: true), 550]);
  }
  // GREE (YAW1F family)
  final b = [
    [1, 2, 3, 4][mode] | (on ? 8 : 0) | (fan << 4),
    temp - 16, on ? 0x60 : 0x20, 0x50, 0, 0x20, 0, 0,
  ];
  var sum = 10;
  for (var i = 0; i < 4; i++) { sum += b[i] & 0xF; }
  for (var i = 4; i < 7; i++) { sum += b[i] >> 4; }
  b[7] = (sum & 0xF) << 4;
  List<int> bytes(int from) =>
      [for (var i = from; i < from + 4; i++) ..._bits(b[i], 8, 620, 1600, 540)];
  return _send(38000, [9000, 4500, ...bytes(0), ..._bits(2, 3, 620, 1600, 540),
    620, 19000, ...bytes(4), 620]);
}