// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/data/models/instance.dart';

/// Asks for a new name for an instance, prefilled with [current]. Answers
/// the name trimmed, or null when cancelled.
Future<String?> showRenameInstanceSheet(
  BuildContext context, {
  required String current,
}) => showTixSheet<String>(
  context,
  builder: (_) => RenameSheet(current: current, required: true),
);

/// Asks for a new label for a connection, prefilled with [current]. An
/// empty label is allowed; the connection then reads as [fallback]. Answers
/// the label trimmed, or null when cancelled.
Future<String?> showRelabelConnectionSheet(
  BuildContext context, {
  required String current,
  required String fallback,
}) => showTixSheet<String>(
  context,
  builder: (_) =>
      RenameSheet(current: current, required: false, fallback: fallback),
);

/// One name field with Save: an instance's name when [required], else a
/// connection's label.
class RenameSheet extends StatefulWidget {
  /// Edits [current]; [required] refuses an empty value.
  const RenameSheet({
    required this.current,
    required this.required,
    this.fallback = '',
    super.key,
  });

  /// The name or label now.
  final String current;

  /// Whether an empty value is refused: an instance's name.
  final bool required;

  /// What a connection reads as without a label.
  final String fallback;

  @override
  State<RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<RenameSheet> {
  late final _name = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _error(AppLocalizations l10n) {
    if (InstanceNames.tooLong(_name.text)) {
      return l10n.renameTooLong(InstanceNames.maxLength);
    }
    if (widget.required && InstanceNames.tidy(_name.text).isEmpty) {
      return l10n.renameInstanceEmpty;
    }
    return null;
  }

  void _save() => Navigator.of(context).pop(InstanceNames.tidy(_name.text));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error(l10n);
    return TixSheetBody(
      title: widget.required
          ? l10n.renameInstanceTitle
          : l10n.renameConnectionTitle,
      actions: [
        TixButton.quiet(
          key: const Key('rename.cancel'),
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TixButton.primary(
          key: const Key('rename.save'),
          label: l10n.manageSave,
          onPressed: error == null ? _save : null,
        ),
      ],
      child: TixTextField(
        fieldKey: const Key('rename.name'),
        label: widget.required
            ? l10n.renameInstanceName
            : l10n.renameConnectionLabel,
        controller: _name,
        autofocus: true,
        textInputAction: TextInputAction.done,
        help: widget.required
            ? l10n.renameInstanceHelp
            : widget.fallback.isEmpty
            ? null
            : l10n.renameConnectionHelp(widget.fallback),
        error: error,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          if (_error(l10n) == null) _save();
        },
      ),
    );
  }
}
