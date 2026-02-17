import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class CheckOutScreen extends StatefulWidget {
  const CheckOutScreen({super.key});
  @override
  State<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  final _notesCtrl = TextEditingController();
  final _orderCtrl = TextEditingController();
  final _productsCtrl = TextEditingController();
  final _nextStepsCtrl = TextEditingController();
  bool _orderIntent = false;
  bool _isCheckingOut = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _notesCtrl.dispose();
    _orderCtrl.dispose();
    _productsCtrl.dispose();
    _nextStepsCtrl.dispose();
    super.dispose();
  }

  Future<void> _performCheckOut() async {
    setState(() => _isCheckingOut = true);
    final provider = context.read<AppProvider>();
    final products = _productsCtrl.text.trim().isNotEmpty
        ? _productsCtrl.text.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).toList() : <String>[];
    final nextSteps = _nextStepsCtrl.text.trim().isNotEmpty
        ? _nextStepsCtrl.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList() : <String>[];

    final result = await provider.performCheckOut(
      repNotes: _notesCtrl.text.trim(), orderIntent: _orderIntent,
      orderDetails: _orderCtrl.text.trim(), productsDiscussed: products, nextSteps: nextSteps,
    );
    if (mounted) {
      setState(() => _isCheckingOut = false);
      if (result['success'] != false) _showSuccess();
      else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['error'] ?? 'Failed'), backgroundColor: AppTheme.error));
    }
  }

  void _showSuccess() {
    showDialog(context: context, barrierDismissible: false, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 52, height: 52, decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle, color: AppTheme.success, size: 32)),
        const SizedBox(height: 12),
        const Text('Visit Complete!', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        const SizedBox(height: 6),
        const Text('Summary saved & synced.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12), textAlign: TextAlign.center),
      ]),
      actions: [SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: () { Navigator.of(ctx).pop(); Navigator.pushReplacementNamed(context, '/home'); },
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 10)),
        child: const Text('Back to Home', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final visit = provider.activeVisit;
    if (visit == null) return Scaffold(appBar: AppBar(title: const Text('Check Out')), body: const Center(child: Text('No active visit')));

    final d = visit.durationDuration;
    final mm = d.inMinutes.toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Check Out')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(gradient: AppTheme.headerGradient, borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Row(children: [
                const Icon(Icons.store, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(visit.retailerName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                  Text('ID: ${visit.visitId}', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                  child: Text('$mm:$ss', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'monospace'))),
              ]),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _ind(Icons.gps_fixed, visit.locationVerified ? 'GPS OK' : 'No GPS', visit.locationVerified),
                _ind(Icons.mic, visit.autoRecordingStarted ? 'Recorded' : 'No Audio', visit.autoRecordingStarted),
                _ind(Icons.note, visit.transcriptSummary?.isNotEmpty == true ? 'Notes OK' : 'No Notes', visit.transcriptSummary?.isNotEmpty == true),
              ]),
            ]),
          ),
          const SizedBox(height: 12),

          // AI Summary
          if (visit.transcriptSummary != null && visit.transcriptSummary!.isNotEmpty)
            _box(Icons.auto_awesome, const Color(0xFF7B1FA2), 'AI Call Summary', AppTheme.success.withOpacity(0.04), AppTheme.success.withOpacity(0.15),
              Text(visit.transcriptSummary!, style: const TextStyle(fontSize: 12)))
          else
            _box(Icons.info_outline, AppTheme.warning, 'No call notes', AppTheme.warning.withOpacity(0.04), AppTheme.warning.withOpacity(0.15),
              GestureDetector(onTap: () => Navigator.pushNamed(context, '/recorder'),
                child: const Text('Tap to add notes before checkout', style: TextStyle(fontSize: 11, color: AppTheme.primary, decoration: TextDecoration.underline)))),
          const SizedBox(height: 10),

          // Order toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _orderIntent ? AppTheme.success.withOpacity(0.3) : AppTheme.divider)),
            child: Row(children: [
              Icon(Icons.shopping_cart_outlined, color: _orderIntent ? AppTheme.success : AppTheme.textSecondary, size: 18),
              const SizedBox(width: 10),
              const Expanded(child: Text('Order Placed?', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
              SizedBox(height: 28, child: Switch(value: _orderIntent, onChanged: (v) => setState(() => _orderIntent = v), activeColor: AppTheme.success)),
            ]),
          ),
          const SizedBox(height: 8),

          if (_orderIntent) ...[_field(_orderCtrl, 'Order Details', '500 boxes @ Rs 450', Icons.receipt_long, 2), const SizedBox(height: 8)],
          _field(_productsCtrl, 'Products', 'Cadbury, Oreo', Icons.shopping_bag_outlined, 1),
          const SizedBox(height: 8),
          _field(_nextStepsCtrl, 'Next Steps', 'Follow up next week', Icons.flag_outlined, 2),
          const SizedBox(height: 8),
          _field(_notesCtrl, 'Notes', 'Additional notes...', Icons.note_outlined, 2),
          const SizedBox(height: 16),

          SizedBox(height: 46, child: ElevatedButton(
            onPressed: _isCheckingOut ? null : _performCheckOut,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
            child: _isCheckingOut
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.logout, size: 18), SizedBox(width: 8),
                    Text('Check Out & Save', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ]),
          )),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  Widget _ind(IconData icon, String l, bool ok) => Column(children: [
    Icon(icon, color: ok ? Colors.white : Colors.white.withOpacity(0.4), size: 16),
    const SizedBox(height: 3),
    Text(l, style: TextStyle(color: ok ? Colors.white : Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.w600)),
  ]);

  Widget _box(IconData icon, Color ic, String title, Color bg, Color bd, Widget child) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: bd)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: ic, size: 15), const SizedBox(width: 5), Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: ic))]),
      const SizedBox(height: 6), child,
    ]),
  );

  Widget _field(TextEditingController c, String l, String h, IconData i, int lines) => TextField(
    controller: c, maxLines: lines, style: const TextStyle(fontSize: 13),
    decoration: InputDecoration(labelText: l, hintText: h, prefixIcon: Icon(i, size: 16), isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
  );
}
