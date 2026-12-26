import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine.dart';

/// 薬の入力欄の状態。手入力と写真からの取り込みで共用する。
class MedicineFormController {
  MedicineFormController({
    String name = '',
    String doseLabel = '',
    String usage = '',
    String hospital = '',
    String summary = '',
    int? intervalMinutes,
    int? maxPer24h,
    bool tracked = true,
  }) : name = TextEditingController(text: name),
       dose = TextEditingController(text: doseLabel),
       usage = TextEditingController(text: usage),
       hospital = TextEditingController(text: hospital),
       summary = TextEditingController(text: summary),
       // 間隔は薬ごとに違うため、もっともらしい初期値は入れず必ず入力してもらう
       hours = TextEditingController(
         text: intervalMinutes == null ? '' : '${intervalMinutes ~/ 60}',
       ),
       minutes = TextEditingController(text: '${(intervalMinutes ?? 0) % 60}'),
       max = TextEditingController(text: maxPer24h?.toString() ?? ''),
       tracked = ValueNotifier(tracked);

  final TextEditingController name;
  final TextEditingController dose;
  final TextEditingController usage;
  final TextEditingController hospital;

  /// 薬の概要。入力欄は編集画面にだけある。
  final TextEditingController summary;
  final TextEditingController hours;
  final TextEditingController minutes;
  final TextEditingController max;
  final ValueNotifier<bool> tracked;

  static int _int(TextEditingController c) => int.tryParse(c.text) ?? 0;
  int get intervalMinutes => _int(hours) * 60 + _int(minutes);

  Medicine toMedicine(String id) => Medicine(
    id: id,
    name: name.text.trim(),
    doseLabel: dose.text.trim(),
    usage: usage.text.trim(),
    hospital: hospital.text.trim(),
    summary: summary.text.trim(),
    intervalMinutes: intervalMinutes < 1 ? null : intervalMinutes,
    maxPer24h: int.tryParse(max.text),
    tracked: tracked.value,
  );

  void dispose() {
    for (final c in [
      name,
      dose,
      usage,
      hospital,
      summary,
      hours,
      minutes,
      max,
    ]) {
      c.dispose();
    }
    tracked.dispose();
  }
}

/// 薬の入力欄一式。検証するには [Form] の中に置く。
class MedicineFormFields extends StatelessWidget {
  const MedicineFormFields({super.key, required this.controller});

  final MedicineFormController controller;

  Widget _number(
    TextEditingController controller,
    String label,
    String? Function(String?) validator, {
    int digits = 3,
  }) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(digits),
    ],
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    validator: validator,
  );

  Widget _text(
    TextEditingController controller,
    String label, {
    String? hint,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      border: const OutlineInputBorder(),
    ),
    validator: validator,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = controller;
    const gap = SizedBox(height: 16);
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: c.tracked,
          builder: (_, tracked, _) => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: tracked,
            onChanged: (v) => c.tracked.value = v,
            title: Text(l.trackMedicine),
            subtitle: Text(l.trackMedicineBody),
          ),
        ),
        gap,
        _text(
          c.name,
          l.fieldName,
          validator: (v) => v!.trim().isEmpty ? l.errName : null,
        ),
        gap,
        _text(c.dose, l.fieldDose, hint: l.fieldDoseHint),
        gap,
        _text(c.usage, l.fieldUsage, hint: l.fieldUsageHint),
        gap,
        _text(c.hospital, l.fieldHospital, hint: l.fieldHospitalHint),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _number(
                c.hours,
                l.fieldIntervalHours,
                (_) => c.tracked.value && c.intervalMinutes < 1
                    ? l.errInterval
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _number(
                c.minutes,
                l.fieldIntervalMinutes,
                (v) => (int.tryParse(v!) ?? 0) > 59 ? l.errMinutes : null,
                digits: 2,
              ),
            ),
          ],
        ),
        gap,
        _number(
          c.max,
          l.fieldMax,
          (v) => v!.isNotEmpty && int.parse(v) < 1 ? l.errMax : null,
          digits: 2,
        ),
      ],
    );
  }
}
