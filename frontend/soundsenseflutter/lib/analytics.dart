import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'config/api_config.dart';

class AnalyticsPage extends StatefulWidget {
  final String email;
  const AnalyticsPage({super.key, required this.email});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  bool loading = true;
  String? error;
  Map<String, dynamic> data = {};

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final uri = ApiConfig.endpoint('/analytics-api/').replace(
        queryParameters: {'email': widget.email},
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      final decoded = jsonDecode(response.body);
      if (response.statusCode != 200 || decoded['success'] != true) {
        throw Exception(decoded['message'] ?? 'Unable to load analytics');
      }
      if (!mounted) return;
      setState(() => data = Map<String, dynamic>.from(decoded));
    } catch (e) {
      if (!mounted) return;
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> openPdfReport() async {
    final uri = ApiConfig.endpoint('/analytics-report.pdf').replace(
      queryParameters: {'email': widget.email},
    );
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the PDF report. Check your connection.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sound Analytics'),
        actions: [
          IconButton(onPressed: loadAnalytics, tooltip: 'Refresh', icon: const Icon(Icons.refresh_rounded)),
          const SizedBox(width: 6),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? _errorView()
              : RefreshIndicator(
                  onRefresh: loadAnalytics,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                    children: [
                      const Text('Your listening activity', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF17213A))),
                      const SizedBox(height: 5),
                      const Text('A summary of the sounds you have analysed.', style: TextStyle(color: Color(0xFF8791A5))),
                      const SizedBox(height: 18),
                      Row(children: [
                        Expanded(child: _metric('Total analyses', '${data['total_analyses'] ?? 0}', Icons.graphic_eq_rounded, const Color(0xFF4263EB))),
                        const SizedBox(width: 10),
                        Expanded(child: _metric('Audio duration', _duration(data['total_duration_seconds']), Icons.schedule_rounded, const Color(0xFF159B83))),
                      ]),
                      const SizedBox(height: 10),
                      _metric('Average clip length', _duration(data['average_duration_seconds']), Icons.timer_outlined, const Color(0xFFE58A35), wide: true),
                      const SizedBox(height: 24),
                      _sectionTitle('Last 7 days'),
                      const SizedBox(height: 12),
                      _dailyChart((data['last_7_days'] as List? ?? []).cast<Map>()),
                      const SizedBox(height: 24),
                      _sectionTitle('Most detected sounds'),
                      const SizedBox(height: 12),
                      _categoryChart((data['top_categories'] as List? ?? []).cast<Map>()),
                      const SizedBox(height: 24),
                      _sectionTitle('Monthly activity'),
                      const SizedBox(height: 10),
                      _monthlyList((data['monthly'] as List? ?? []).cast<Map>()),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: openPdfReport,
                          icon: const Icon(Icons.picture_as_pdf_rounded),
                          label: const Text('Download PDF report', style: TextStyle(fontWeight: FontWeight.w800)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2448B8), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text('Sound classifications are AI estimates and may not always be accurate.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Color(0xFF8993A8))),
                    ],
                  ),
                ),
    );
  }

  Widget _errorView() => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded, size: 46, color: Color(0xFF8993A8)),
            const SizedBox(height: 12),
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            ElevatedButton.icon(onPressed: loadAnalytics, icon: const Icon(Icons.refresh), label: const Text('Try again')),
          ]),
        ),
      );

  Widget _metric(String title, String value, IconData icon, Color color, {bool wide = false}) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE9EDF5))),
      child: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: color)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF8791A5))),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF17213A))),
        ])),
      ]),
    );
  }

  Widget _sectionTitle(String title) => Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF17213A)));

  Widget _dailyChart(List<Map> days) {
    if (days.isEmpty) return _emptyCard('No activity data yet.');
    final maxCount = days.fold<int>(1, (m, item) => (item['count'] as num? ?? 0).toInt() > m ? (item['count'] as num).toInt() : m);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
      decoration: _cardDecoration(),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: days.map((item) {
        final count = (item['count'] as num? ?? 0).toInt();
        final date = DateTime.tryParse('${item['date']}');
        final label = date == null ? '' : ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1];
        return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text('$count', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF52617D))),
          const SizedBox(height: 7),
          Container(height: 90, alignment: Alignment.bottomCenter, child: Container(height: count == 0 ? 5 : 12 + (count / maxCount) * 72, width: 18, decoration: BoxDecoration(color: const Color(0xFF4263EB), borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF8993A8))),
        ]));
      }).toList()),
    );
  }

  Widget _categoryChart(List<Map> categories) {
    if (categories.isEmpty) return _emptyCard('Analyse a few audio clips to see your sound categories.');
    final maxCount = categories.fold<int>(1, (m, item) => (item['count'] as num? ?? 0).toInt() > m ? (item['count'] as num).toInt() : m);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(children: categories.map((item) {
        final count = (item['count'] as num? ?? 0).toInt();
        return Padding(padding: const EdgeInsets.only(bottom: 13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text('${item['sound'] ?? 'Unknown'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF34415D)))), Text('$count', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900))]),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: count / maxCount, minHeight: 8, backgroundColor: const Color(0xFFEDF0F7), color: const Color(0xFF159B83))),
        ]));
      }).toList()),
    );
  }

  Widget _monthlyList(List<Map> months) {
    if (months.isEmpty) return _emptyCard('Monthly statistics will appear after your first analysis.');
    return Container(
      decoration: _cardDecoration(),
      child: Column(children: months.reversed.take(6).map((item) => ListTile(
        dense: true,
        leading: const Icon(Icons.calendar_month_rounded, color: Color(0xFF4263EB)),
        title: Text('${item['month']}', style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Text('${item['count']} analyses', style: const TextStyle(color: Color(0xFF66728A), fontWeight: FontWeight.w700)),
      )).toList()),
    );
  }

  Widget _emptyCard(String text) => Container(padding: const EdgeInsets.all(18), decoration: _cardDecoration(), child: Text(text, style: const TextStyle(color: Color(0xFF8791A5))));
  BoxDecoration _cardDecoration() => BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE9EDF5)));

  String _duration(dynamic raw) {
    final seconds = (raw as num? ?? 0).round();
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remaining = seconds % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${remaining}s';
    return '${remaining}s';
  }
}
