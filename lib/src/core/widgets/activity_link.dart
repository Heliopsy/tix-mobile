// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/router/routes.dart';
import 'package:tix_mobile/src/core/session/access.dart';
import 'package:tix_mobile/src/core/session/integrations.dart';
import 'package:tix_mobile/src/data/models/scopes.dart';

/// Opens Activity narrowed to [filter], for a task, a project or a person;
/// drawn only for a reader who may read the audit log on a server that
/// answers the activity filter.
class ActivityLink extends ConsumerWidget {
  /// A link to Activity narrowed to [filter], labelled [label].
  const ActivityLink({
    required this.filter,
    required this.label,
    this.from = '',
    this.iconOnly = false,
    super.key,
  });

  /// The activity filter expression, such as `task:INFRA-5`.
  final String filter;

  /// What the link says, or its tooltip when [iconOnly].
  final String label;

  /// The project the reader comes from, offered there as a quick filter.
  final String from;

  /// Whether it is an icon button, for a page header.
  final bool iconOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canRead =
        ref.watch(currentAccessProvider).value?.can(Scopes.auditRead) ?? false;
    final supported = ref.watch(activityFilterSupportedProvider).value ?? false;
    if (!canRead || !supported) return const SizedBox.shrink();
    void open() => context.go(Routes.activityFiltered(filter, from: from));
    if (iconOnly) {
      return TixIconButton(
        icon: Icons.history,
        tooltip: label,
        onPressed: open,
      );
    }
    return TixButton.quiet(
      label: label,
      icon: Icons.history,
      size: TixButtonSize.small,
      onPressed: open,
    );
  }
}
