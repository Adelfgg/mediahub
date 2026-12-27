import 'package:flutter/material.dart';

import '../permissions/permission_service.dart';
import '../utils/context_ext.dart';

/// Explains WHY a permission is needed before (or after) the system prompt.
class PermissionExplainer extends StatelessWidget {
  const PermissionExplainer({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.state,
    required this.onRequest,
    required this.onOpenSettings,
  });

  final IconData icon;
  final String title;
  final String message;
  final AppPermissionState state;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blocked = state == AppPermissionState.permanentlyDenied ||
        state == AppPermissionState.restricted;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [context.colors.primary, context.colors.tertiary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Icon(icon, size: 56, color: context.colors.onPrimary),
            ),
            const SizedBox(height: 28),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            if (blocked) ...[
              const SizedBox(height: 12),
              Text(
                l10n.permissionBlockedHint,
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(color: context.colors.error),
              ),
            ],
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: blocked ? onOpenSettings : onRequest,
                icon: Icon(blocked ? Icons.settings_rounded : Icons.lock_open_rounded),
                label: Text(blocked ? l10n.openSettings : l10n.allowAccess),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
