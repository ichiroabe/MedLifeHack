import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// グラフの棒1本分。
class CountBar {
  const CountBar({
    required this.axisLabel,
    required this.name,
    required this.count,
  });

  /// 軸に出す短いラベル。空なら出さない。
  final String axisLabel;

  /// タップ時と表で使う完全な名前。
  final String name;
  final int count;
}

/// 投与回数の棒グラフ。棒をタップすると値を表示し、下に表も出せる。
class CountBarChart extends StatefulWidget {
  const CountBarChart({super.key, required this.title, required this.bars});

  final String title;
  final List<CountBar> bars;

  @override
  State<CountBarChart> createState() => _CountBarChartState();
}

class _CountBarChartState extends State<CountBarChart> {
  static const _axisWidth = 28.0;
  int? _selected;

  void _select(Offset position, double width) {
    final slot = (width - _axisWidth) / widget.bars.length;
    final i = ((position.dx - _axisWidth) / slot).floor();
    setState(() => _selected = i.clamp(0, widget.bars.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final selected = _selected == null ? null : widget.bars[_selected!];
    final nonZero = widget.bars.where((b) => b.count > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: theme.textTheme.titleMedium),
        // 選択の有無で高さが変わらないよう、常に1行分を確保する
        Text(
          selected == null
              ? ''
              : '${selected.name}  ${l.timesCount(selected.count)}',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            onTapDown: (d) => _select(d.localPosition, constraints.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _select(d.localPosition, constraints.maxWidth),
            child: Semantics(
              label: [
                widget.title,
                for (final b in nonZero) '${b.name} ${l.timesCount(b.count)}',
              ].join(', '),
              child: CustomPaint(
                size: Size(constraints.maxWidth, 180),
                painter: _BarPainter(
                  bars: widget.bars,
                  selected: _selected,
                  axisWidth: _axisWidth,
                  color: dark
                      ? const Color(0xFF338CED)
                      : const Color(0xFF257DE0),
                  grid: theme.colorScheme.outlineVariant,
                  highlight: theme.colorScheme.onSurface.withValues(
                    alpha: 0.08,
                  ),
                  labelStyle: theme.textTheme.labelSmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
        ExpansionTile(
          title: Text(l.showTable, style: theme.textTheme.bodyMedium),
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          children: [
            for (final b in nonZero)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text(b.name), Text(l.timesCount(b.count))],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.bars,
    required this.selected,
    required this.axisWidth,
    required this.color,
    required this.grid,
    required this.highlight,
    required this.labelStyle,
  });

  final List<CountBar> bars;
  final int? selected;
  final double axisWidth;
  final Color color;
  final Color grid;
  final Color highlight;
  final TextStyle labelStyle;

  /// 目盛りが整数で4本以内に収まる刻み幅（1, 2, 5, 10, 20, 50 ...）。
  static int _tickStep(int max) {
    for (var unit = 1; ; unit *= 10) {
      for (final n in const [1, 2, 5]) {
        if (max <= n * unit * 4) return n * unit;
      }
    }
  }

  TextPainter _text(String s) => TextPainter(
    text: TextSpan(text: s, style: labelStyle),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0;
    final bottom = size.height - 20;
    final max = bars.fold(1, (m, b) => math.max(m, b.count));
    final step = _tickStep(max);
    final axisMax = (max / step).ceil() * step;
    double y(int v) => bottom - (bottom - top) * v / axisMax;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var v = 0; v <= axisMax; v += step) {
      canvas.drawLine(
        Offset(axisWidth, y(v)),
        Offset(size.width, y(v)),
        gridPaint,
      );
      final t = _text('$v');
      t.paint(canvas, Offset(axisWidth - 6 - t.width, y(v) - t.height / 2));
    }

    final slot = (size.width - axisWidth) / bars.length;
    final barWidth = math.min(24.0, slot - 2);
    for (var i = 0; i < bars.length; i++) {
      final center = axisWidth + slot * (i + 0.5);
      if (i == selected) {
        canvas.drawRect(
          Rect.fromLTRB(center - slot / 2, top, center + slot / 2, bottom),
          Paint()..color = highlight,
        );
      }
      final bar = bars[i];
      if (bar.count > 0) {
        const r = Radius.circular(4);
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            center - barWidth / 2,
            y(bar.count),
            center + barWidth / 2,
            bottom,
            topLeft: r,
            topRight: r,
          ),
          Paint()..color = color,
        );
      }
      if (bar.axisLabel.isNotEmpty) {
        final t = _text(bar.axisLabel);
        t.paint(canvas, Offset(center - t.width / 2, bottom + 4));
      }
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => true;
}
