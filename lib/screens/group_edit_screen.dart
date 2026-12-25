import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/dose_group.dart';
import '../services/med_store.dart';

/// グループの追加・編集。
class GroupEditScreen extends StatefulWidget {
  const GroupEditScreen({super.key, required this.store, this.group});

  final MedStore store;
  final DoseGroup? group;

  @override
  State<GroupEditScreen> createState() => _GroupEditScreenState();
}

class _GroupEditScreenState extends State<GroupEditScreen> {
  late final DoseGroup? _old = widget.group;
  late final _name = TextEditingController(text: _old?.name);
  late final Set<String> _selected = {...?_old?.medicineIds};
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty || _selected.isEmpty) {
      setState(() => _submitted = true);
      return;
    }
    widget.store.saveGroup(
      DoseGroup(
        id: _old?.id ?? widget.store.newId(),
        name: name,
        medicineIds: [
          for (final m in widget.store.medicines)
            if (_selected.contains(m.id)) m.id,
        ],
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteMedicineTitle(_old!.name)),
        content: Text(l.deleteGroupBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    widget.store.deleteGroup(_old!.id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_old == null ? l.addGroup : l.editGroup),
        actions: [
          if (_old != null)
            IconButton(
              onPressed: _delete,
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.groupName,
              border: const OutlineInputBorder(),
              errorText: _submitted && _name.text.trim().isEmpty
                  ? l.errName
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final name in l.groupPresets.split(','))
                ActionChip(
                  label: Text(name),
                  onPressed: () => setState(() => _name.text = name),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.groupMedicines, style: theme.textTheme.titleMedium),
          if (_submitted && _selected.isEmpty)
            Text(
              l.errGroupEmpty,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          for (final m in widget.store.medicines)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _selected.contains(m.id),
              onChanged: (v) => setState(
                () => v! ? _selected.add(m.id) : _selected.remove(m.id),
              ),
              title: Text(m.name),
              subtitle: Text(
                [
                  if (!m.canEvaluate) l.notEvaluated,
                  m.doseLabel,
                  m.usage,
                  m.hospital,
                ].where((s) => s.isNotEmpty).join(' ・ '),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(l.save)),
          const SizedBox(height: 16),
          Text(l.groupNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
