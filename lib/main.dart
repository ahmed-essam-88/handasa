import 'package:flutter/material.dart';
import 'ui.dart';

const _accent = Color(0xFFFB923C);

void main() => runApp(const HandasaApp());

class HandasaApp extends StatelessWidget {
  const HandasaApp({super.key});
  @override
  Widget build(BuildContext context) =>
      MaterialApp(debugShowCheckedModeBanner: false, theme: appTheme(_accent), home: const Home());
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool ar = false;
  int mode = 0;
  final len = TextEditingController(text: '4');
  final wid = TextEditingController(text: '3.5');
  final hei = TextEditingController(text: '2.8');
  final openings = TextEditingController(text: '3');
  final tile = TextEditingController(text: '60');
  final waste = TextEditingController(text: '10');
  final thick = TextEditingController(text: '12');
  List<List<String>> results = [];
  S get s => S(ar);

  double n(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;

  void _calc() {
    final l = n(len), w = n(wid), h = n(hei);
    final out = <List<String>>[];
    if (mode == 0) {
      final wall = 2 * (l + w) * h;
      final area = (wall - n(openings)).clamp(0.0, 9999.0);
      final liters = area * 2 / 10;
      out.add([s.t('Wall area', 'مساحة الحوائط'), '${area.toStringAsFixed(1)} m²']);
      out.add([s.t('Paint needed (2 coats)', 'الدهان المطلوب (٢ وش)'), '${liters.toStringAsFixed(1)} L']);
      out.add([s.t('Buy', 'اشتري'), '${(liters / 4).ceil()} × 4L ${s.t('tins', 'علبة')}']);
      out.add([s.t('Ceiling area', 'مساحة السقف'), '${(l * w).toStringAsFixed(1)} m²']);
    } else if (mode == 1) {
      final area = l * w;
      final t = n(tile) / 100;
      if (t <= 0) return;
      final one = t * t;
      final base = area / one;
      final withWaste = (base * (1 + n(waste) / 100)).ceil();
      out.add([s.t('Floor area', 'مساحة الأرضية'), '${area.toStringAsFixed(2)} m²']);
      out.add([s.t('Tiles at ${n(tile).toStringAsFixed(0)} cm', 'بلاط ${n(tile).toStringAsFixed(0)} سم'),
        '${base.ceil()} ${s.t('without waste', 'بدون هدر')}']);
      out.add([s.t('Buy with waste', 'اشتري بالهدر'), '$withWaste ${s.t('tiles', 'بلاطة')}']);
      out.add([s.t('Boxes (4 tiles)', 'كراتين (٤ بلاطات)'), '${(withWaste / 4).ceil()}']);
    } else {
      final m3 = l * w * (n(thick) / 100);
      out.add([s.t('Concrete volume', 'حجم الخرسانة'), '${m3.toStringAsFixed(2)} m³']);
      out.add([s.t('Cement bags (50 kg)', 'شكاير أسمنت (٥٠ كجم)'), '${(m3 * 7).ceil()}']);
      out.add([s.t('Sand', 'رمل'), '${(m3 * 0.45).toStringAsFixed(2)} m³']);
      out.add([s.t('Gravel', 'زلط'), '${(m3 * 0.9).toStringAsFixed(2)} m³']);
    }
    setState(() => results = out);
  }

  @override
  Widget build(BuildContext context) {
    const modes = ['Paint', 'Tiles', 'Concrete'];
    const modesAr = ['دهان', 'بلاط', 'خرسانة'];
    return Screen(
      title: 'HANDASA',
      accent: _accent,
      ar: ar,
      onLang: () => setState(() => ar = !ar),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(s.t('How much do I actually buy?', 'أشتري كام بالظبط؟'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.15)),
          const SizedBox(height: 6),
          Text(
              s.t('Measure the room once, get the paint, tiles or concrete quantity with a waste allowance.',
                  'قيس الأوضة مرة، واعرف كمية الدهان أو البلاط أو الخرسانة مع نسبة الهدر.'),
              style: const TextStyle(color: Color(0xFF9AA3B8), height: 1.5)),
          const SizedBox(height: 16),
          Row(
            children: List.generate(3, (i) {
              final on = mode == i;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6, left: 6),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        mode = i;
                        results = [];
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: on ? _accent.withOpacity(0.16) : Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: on ? _accent : Colors.white.withOpacity(0.10)),
                      ),
                      child: Center(
                        child: Text(ar ? modesAr[i] : modes[i],
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: on ? _accent : const Color(0xFFB9C2D6))),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Column(children: [
              Row(children: [
                Expanded(child: _field(len, s.t('Length', 'الطول'), 'm')),
                const SizedBox(width: 8),
                Expanded(child: _field(wid, s.t('Width', 'العرض'), 'm')),
              ]),
              const SizedBox(height: 10),
              if (mode == 0) ...[
                Row(children: [
                  Expanded(child: _field(hei, s.t('Height', 'الارتفاع'), 'm')),
                  const SizedBox(width: 8),
                  Expanded(child: _field(openings, s.t('Doors+windows', 'أبواب وشبابيك'), 'm²')),
                ]),
              ] else if (mode == 1) ...[
                Row(children: [
                  Expanded(child: _field(tile, s.t('Tile size', 'مقاس البلاطة'), 'cm')),
                  const SizedBox(width: 8),
                  Expanded(child: _field(waste, s.t('Waste', 'الهدر'), '%')),
                ]),
              ] else ...[
                _field(thick, s.t('Thickness', 'السماكة'), 'cm'),
              ],
              const SizedBox(height: 14),
              Solid(label: s.t('Calculate', 'احسب'), accent: _accent, icon: Icons.calculate_outlined, onTap: _calc),
            ]),
          ),
          const SizedBox(height: 18),
          if (results.isEmpty)
            Panel(
                child: Text(s.t('Fill the numbers and press calculate.', 'املأ الأرقام واضغط احسب.'),
                    style: const TextStyle(color: Color(0xFF9AA3B8))))
          else
            Panel(
              accent: _accent,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Label(s.t('Result', 'النتيجة'), accent: _accent),
                const SizedBox(height: 12),
                ...results.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(children: [
                        Expanded(
                            child: Text(r[0],
                                style: const TextStyle(color: Color(0xFFB9C2D6), fontSize: 13))),
                        Text(r[1], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                      ]),
                    )),
              ]),
            ),
          const SizedBox(height: 14),
          Text(
              s.t('Figures are estimates for planning. Check with your supplier before ordering.',
                  'الأرقام تقديرية للتخطيط. راجع المورد قبل الطلب.'),
              style: const TextStyle(color: Color(0xFF5F6779), fontSize: 11, height: 1.5)),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String unit) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: unit),
        onSubmitted: (_) => _calc(),
      );
}
