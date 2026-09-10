import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/call_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';

class CallHistoryScreen extends ConsumerWidget {
  const CallHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(callHistoryProvider);
    final uid = ref.watch(authProvider).value?.uid;
    return history.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Could not load history: $error')),
      data: (calls) {
        if (calls.isEmpty) {
          return _HistoryEmptyState();
        }
        return FutureBuilder<List<UserModel>>(
          future: ref.read(userServiceProvider).getUsers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Could not load call details'));
            }
            final users = {
              for (final user in snapshot.data ?? <UserModel>[]) user.uid: user,
            };
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(callHistoryProvider),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: calls.length,
                itemBuilder: (context, index) {
                  final call = calls[index];
                  final otherId = call.callerId == uid
                      ? call.receiverId
                      : call.callerId;
                  final other = users[otherId];
                  final incoming = call.receiverId == uid;
                  final statusColor = _statusColor(context, call.status);
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: statusColor.withValues(alpha: 0.12),
                        foregroundColor: statusColor,
                        child: Icon(
                          incoming ? Icons.call_received : Icons.call_made,
                        ),
                      ),
                      title: Text(
                        other?.name ?? otherId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${call.callType == CallType.video ? 'Video' : 'Audio'} · ${call.status.name} · ${_formatDuration(call.duration)}',
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Text(
                        _formatDate(call.startedAt),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  static String _formatDate(DateTime value) {
    final local = value.toLocal();
    return '${local.day}/${local.month} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  static String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return minutes == 0 ? '${remaining}s' : '${minutes}m ${remaining}s';
  }

  static Color _statusColor(BuildContext context, CallStatus status) {
    if (status == CallStatus.completed || status == CallStatus.connected) {
      return Colors.green.shade700;
    }
    if (status == CallStatus.rejected || status == CallStatus.failed) {
      return Theme.of(context).colorScheme.error;
    }
    return Colors.orange.shade800;
  }
}

class _HistoryEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.history_rounded,
          size: 52,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 12),
        Text('No calls yet', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        const Text('Your completed calls will appear here.'),
      ],
    ),
  );
}
