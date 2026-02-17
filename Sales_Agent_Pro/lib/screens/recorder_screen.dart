import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});
  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  final _notesCtrl = TextEditingController();
  final _productsCtrl = TextEditingController();
  bool _isAnalyzing = false;
  Map<String, dynamic>? _result;
  String? _error;
  String _lang = 'hi';

  final _languages = {'hi': 'Hindi', 'en': 'English', 'ta': 'Tamil', 'te': 'Telugu', 'mr': 'Marathi',
    'bn': 'Bengali', 'gu': 'Gujarati', 'kn': 'Kannada', 'ml': 'Malayalam', 'pa': 'Punjabi'};

  @override
  void initState() { super.initState(); _notesCtrl.addListener(() => setState(() {})); }

  @override
  void dispose() { _notesCtrl.dispose(); _productsCtrl.dispose(); super.dispose(); }

  Future<void> _analyze() async {
    if (_notesCtrl.text.trim().isEmpty) return;
    setState(() { _isAnalyzing = true; _error = null; });
    final products = _productsCtrl.text.trim().isNotEmpty
        ? _productsCtrl.text.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).toList() : <String>[];
    try {
      final result = await context.read<AppProvider>().transcribeAudio(
        language: _lang, notes: _notesCtrl.text.trim(), productsDiscussed: products);
      if (mounted) setState(() { _result = result; _isAnalyzing = false;
        if (result['success'] == false) _error = result['error'] ?? 'Failed'; });
    } catch (e) { if (mounted) setState(() { _isAnalyzing = false; _error = e.toString(); }); }
  }

  void _saveAndGoBack() {
    if (_result != null) {
      context.read<AppProvider>().updateTranscriptSummary(_result!['ai_summary']?.toString() ?? _notesCtrl.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved!'), backgroundColor: AppTheme.success));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final visit = provider.activeVisit;
    final hasNotes = _notesCtrl.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Call Notes'), actions: [
        if (_result != null) TextButton.icon(onPressed: _saveAndGoBack,
          icon: const Icon(Icons.check, color: AppTheme.success, size: 18),
          label: const Text('Save', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.w700, fontSize: 12))),
      ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (visit != null) Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.04), borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.primary.withOpacity(0.12))),
            child: Row(children: [
              const Icon(Icons.store, color: AppTheme.primary, size: 16), const SizedBox(width: 8),
              Expanded(child: Text(visit.retailerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
              if (provider.isAutoRecording) Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                  const SizedBox(width: 3), const Text('REC', style: TextStyle(fontSize: 9, color: Colors.red, fontWeight: FontWeight.w700)),
                ])),
            ]),
          ),

          if (provider.isAutoRecording) Container(
            padding: const EdgeInsets.all(8), margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.04), borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.success.withOpacity(0.15))),
            child: const Row(children: [
              Icon(Icons.mic, color: AppTheme.success, size: 15), SizedBox(width: 6),
              Expanded(child: Text('Audio recording active. Add notes for AI analysis.', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary))),
            ]),
          ),

          const Text('Conversation Notes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 2),
          const Text('Type or paste the retailer conversation', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(controller: _notesCtrl, maxLines: 6, style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Agent: Good morning! Diwali offer...\nRetailer: Price?\nAgent: Rs 450/box\nRetailer: 500 boxes.',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12), contentPadding: const EdgeInsets.all(12))),
          const SizedBox(height: 10),

          Row(children: [
            SizedBox(width: 120, child: DropdownButtonFormField<String>(
              value: _lang,
              decoration: const InputDecoration(labelText: 'Language', prefixIcon: Icon(Icons.language, size: 15), isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
              items: _languages.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontSize: 12)))).toList(),
              onChanged: (v) => setState(() => _lang = v ?? 'hi'),
              style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
            )),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _productsCtrl, style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(labelText: 'Products', hintText: 'Cadbury, Oreo',
                prefixIcon: Icon(Icons.shopping_bag_outlined, size: 15), isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)))),
          ]),
          const SizedBox(height: 14),

          if (_error != null) Container(
            padding: const EdgeInsets.all(8), margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.04), borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.error.withOpacity(0.15))),
            child: Row(children: [
              const Icon(Icons.error_outline, color: AppTheme.error, size: 15), const SizedBox(width: 6),
              Expanded(child: Text(_error!, style: const TextStyle(fontSize: 11, color: AppTheme.error))),
            ]),
          ),

          SizedBox(height: 44, child: ElevatedButton.icon(
            onPressed: hasNotes && !_isAnalyzing ? _analyze : null,
            icon: _isAnalyzing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.auto_awesome, size: 16),
            label: Text(_isAnalyzing ? 'Analyzing...' : hasNotes ? 'Analyze & Sync' : 'Type notes to enable',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7B1FA2), foregroundColor: Colors.white,
              disabledBackgroundColor: AppTheme.divider, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
          )),
          const SizedBox(height: 12),

          if (_result != null && _result!['success'] != false) _buildResults(),
        ]),
      ),
    );
  }

  Widget _buildResults() {
    final r = _result!;
    final intent = r['order_intent_level']?.toString() ?? '';
    final isHot = intent == 'Hot';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isHot ? AppTheme.error.withOpacity(0.25) : AppTheme.success.withOpacity(0.25))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_awesome, color: Color(0xFF7B1FA2), size: 16), const SizedBox(width: 6),
          const Text('AI Analysis', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const Spacer(),
          if (r['salesforce_synced'] == true) Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: AppTheme.success, borderRadius: BorderRadius.circular(6)),
            child: const Text('SF Synced', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700))),
        ]),
        const Divider(height: 16),
        if (r['ai_summary'] != null) ...[Text(r['ai_summary'].toString(), style: const TextStyle(fontSize: 12)), const SizedBox(height: 10)],
        Wrap(spacing: 6, runSpacing: 4, children: [
          if (intent.isNotEmpty) _chip('Intent: $intent', isHot ? AppTheme.error : intent == 'Warm' ? AppTheme.warning : AppTheme.textSecondary),
          if (r['estimated_value_inr'] != null && r['estimated_value_inr'] != 0) _chip('Rs ${r['estimated_value_inr']}', AppTheme.success),
          if (r['sentiment'] != null) _chip('${r['sentiment']}', AppTheme.primary),
          if (r['opportunity_created'] == true) _chip('SF Opp Created', AppTheme.success),
        ]),
        if (r['next_steps'] != null && (r['next_steps'] as List).isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text('Next Steps', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 4),
          ...((r['next_steps'] as List).map((s) => Padding(padding: const EdgeInsets.only(top: 2),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text(' \u2022 ', style: TextStyle(color: Color(0xFF7B1FA2), fontWeight: FontWeight.w700, fontSize: 12)),
              Expanded(child: Text(s.toString(), style: const TextStyle(fontSize: 11))),
            ])))),
        ],
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, height: 38, child: ElevatedButton.icon(
          onPressed: _saveAndGoBack,
          icon: const Icon(Icons.check_circle, size: 16),
          label: const Text('Save & Go Back', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success, foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
        )),
      ]),
    );
  }

  Widget _chip(String l, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(6), border: Border.all(color: c.withOpacity(0.15))),
    child: Text(l, style: TextStyle(fontSize: 10, color: c, fontWeight: FontWeight.w600)),
  );
}
