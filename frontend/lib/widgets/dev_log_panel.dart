import 'dart:convert';
import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../services/api_logger.dart';

class DevLogPanel extends StatefulWidget {
  final VoidCallback onClose;
  const DevLogPanel({super.key, required this.onClose});

  @override
  State<DevLogPanel> createState() => _DevLogPanelState();
}

class _DevLogPanelState extends State<DevLogPanel> {
  String _formatJson(Map<String, dynamic>? jsonMap) {
    if (jsonMap == null) return 'null';
    try {
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(jsonMap);
    } catch (e) {
      return jsonMap.toString();
    }
  }

  Color _getStatusColor(int? statusCode) {
    if (statusCode == null) return Colors.grey;
    if (statusCode >= 200 && statusCode < 300) return Colors.greenAccent;
    if (statusCode >= 400) return Colors.redAccent;
    return Colors.orangeAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1E1E1E), // Dark terminal background
      child: SizedBox(
        width: 320,
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFF2D2D2D),
                border: Border(bottom: BorderSide(color: Colors.white12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.terminal, color: MoMoColors.yellow, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'API CONSOLE',
                        style: TextStyle(
                          color: MoMoColors.yellow,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.white54, size: 20),
                        onPressed: () => ApiLogger.instance.clear(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                        onPressed: widget.onClose,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: ApiLogger.instance,
              builder: (context, _) {
                final entries = ApiLogger.instance.entries;
                if (entries.isEmpty) {
                  return const Center(
                    child: Text(
                      'No API calls yet',
                      style: TextStyle(color: Colors.white38),
                    ),
                  );
                }
                
                return ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return _buildLogEntry(entry);
                  },
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildLogEntry(ApiLogEntry entry) {
    final statusColor = _getStatusColor(entry.statusCode);
    
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: entry.isMomoApi ? MoMoColors.yellow.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                entry.method.toUpperCase(),
                style: TextStyle(
                  color: entry.isMomoApi ? MoMoColors.yellow : Colors.blueAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                entry.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (entry.isPending)
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54),
              )
            else
              Text(
                '${entry.statusCode ?? 'ERR'}',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  entry.endpoint,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (entry.durationMs != null)
                Text(
                  '${entry.durationMs}ms',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
            ],
          ),
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.black26,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.requestBody != null) ...[
                  const Text('REQUEST BODY', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    _formatJson(entry.requestBody),
                    style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 12),
                ],
                const Text('RESPONSE', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                if (entry.isPending)
                  const Text('Waiting for response...', style: TextStyle(color: Colors.white38, fontSize: 12, fontFamily: 'monospace'))
                else
                  Text(
                    _formatJson(entry.responseBody),
                    style: TextStyle(color: entry.isError ? Colors.redAccent : Colors.white, fontSize: 12, fontFamily: 'monospace'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
