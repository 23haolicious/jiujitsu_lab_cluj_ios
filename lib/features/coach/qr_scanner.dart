import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';

class Scanner extends StatefulWidget {
  final VoidCallback onDone;

  const Scanner({super.key, required this.onDone});

  @override
  State<Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> {
  bool busy = false;
  bool success = false;
  String result = '';

  Future<void> scan(String token) async {
    if (busy) return;

    setState(() {
      busy = true;
      success = false;
      result = '';
    });

    try {
      final m = mapOf(
        await store.call('check_in', {'p_token': token}),
      );

      if (!mounted) return;

      HapticFeedback.mediumImpact();

      setState(() {
        success = true;
        result = '${m['name']}\n'
            'Prezență confirmată\n'
            '${m['remaining']} antrenamente rămase';
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;

      HapticFeedback.heavyImpact();

      setState(() {
        success = false;
        result = e.code == 'P0001'
            ? e.message
            : 'Prezența nu a putut fi înregistrată.';
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        success = false;
        result = 'A apărut o eroare. Încearcă din nou.';
      });
    }
  }

  @override
  Widget build(BuildContext c) {
    final statusColor = success ? Colors.greenAccent : const Color(0xFFFF2525);

    return Column(
      children: [
        Expanded(
          child: MobileScanner(
            onDetect: (capture) {
              final code = capture.barcodes.isEmpty
                  ? null
                  : capture.barcodes.first.rawValue;

              if (code != null) {
                scan(code);
              }
            },
          ),
        ),
        if (busy && result.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(),
          ),
        if (result.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  success ? Icons.check_circle_outline : Icons.error_outline,
                  color: statusColor,
                  size: 44,
                ),
                const SizedBox(height: 12),
                Text(
                  result,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        if (busy && result.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FilledButton(
              onPressed: () => setState(() {
                busy = false;
                success = false;
                result = '';
              }),
              child: const Text('Scanează următorul'),
            ),
          ),
        if (!busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Încadrează codul QR al sportivului',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
