import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'sales_guards.dart';
import 'widgets/manager_override_dialog.dart';

/// Roles that may give refunds and discounts on their own. Matches what
/// «Персонал» promises: «Старший кассир — кассир + возвраты и скидки».
/// A plain cashier can still do both, with a senior's login and PIN — the
/// same online check that approves a sale past stock.
const seniorRoles = {'owner', 'admin', 'manager', 'senior_cashier'};

bool canApproveAlone(String role) => seniorRoles.contains(role);

/// True when [role] may go ahead now, or a senior approved it in the PIN
/// dialog. False when the dialog was cancelled or the till has no PIN check
/// wired (not activated), which also blocks the action.
Future<bool> approveIfNeeded(
  BuildContext context, {
  required String role,
  required String reason,
}) async {
  if (canApproveAlone(role)) return true;
  final service = context.read<SalesGuards>().overrideService;
  if (service == null) return false;
  final approver = await ManagerOverrideDialog.show(context, service: service, subtitle: reason);
  return approver != null;
}
