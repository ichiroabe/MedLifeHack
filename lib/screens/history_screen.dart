import 'package:flutter/material.dart';

import '../dialogs/pick_past_time.dart';
import '../l10n/app_localizations.dart';
import '../models/dose.dart';
import '../services/format.dart';
import '../services/med_store.dart';

/// 投与記録の一覧（新しい順）。時刻の修正と削除ができる。
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.store});

  final MedStore store;

  Future<void> _edit(BuildContext context, Dose dose) async {
    final time = await pickPastTime(context, dose.time);
    if (time != null) await store.updateDose(dose.copyWith(time: time));
  }

  void _delete(BuildContext context, Dose dose) {
    final l = AppLocalizations.of(context);
    store.deleteDose(dose.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(l.doseDeleted),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () => store.restoreDose(dose),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final doses = store.doses;
    return Scaffold(
      appBar: AppBar(title: Text(l.navHistory)),
      body: doses.isEmpty
          ? Center(child: Text(l.emptyHistory))
          : ListView.builder(
              itemCount: doses.length,
              itemBuilder: (context, i) {
                final dose = doses[i];
                final medicine = store.medicineById(dose.medicineId);
                final detail = [
                  medicine?.doseLabel ?? '',
                  medicine?.hospital ?? '',
                ].where((s) => s.isNotEmpty).join(' ・ ');
                final newDay =
                    i == 0 ||
                    !DateUtils.isSameDay(doses[i - 1].time, dose.time);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (newDay)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text(
                          formatDate(l, dose.time),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ListTile(
                      leading: Text(
                        formatTime(dose.time),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      title: Text(medicine?.name ?? ''),
                      subtitle: detail.isEmpty ? null : Text(detail),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _edit(context, dose),
                            tooltip: l.editTime,
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            onPressed: () => _delete(context, dose),
                            tooltip: l.delete,
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
