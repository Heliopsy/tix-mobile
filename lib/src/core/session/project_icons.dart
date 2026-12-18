// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/session/session.dart';

part 'project_icons.g.dart';

/// The uploaded icon of project [projectKey] on the active connection, whose
/// digest is [digest]; a new digest reads the new image.
@riverpod
Future<Uint8List> projectIconImage(Ref ref, String projectKey, String digest) =>
    ref.watch(projectsRepositoryProvider).icon(projectKey);
