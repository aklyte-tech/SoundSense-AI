
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'config/api_config.dart';
import 'sound_analysis.dart';

class SoundHistoryPage extends StatefulWidget {
  final String email;

  const SoundHistoryPage({
    super.key,
    required this.email,
  });

  @override
  State<SoundHistoryPage> createState() => _SoundHistoryPageState();
}

class _SoundHistoryPageState extends State<SoundHistoryPage> {
  List<dynamic> history = [];
  bool isLoading = true;
  String? errorMessage;

  static const Color primary = Color(0xFF4263EB);
  static const Color dark = Color(0xFF17213A);
  static const Color background = Color(0xFFF7F8FC);

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final url = ApiConfig.endpoint('/sound-history-api/').replace(
        queryParameters: {'email': widget.email},
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 15),
      );

      debugPrint('History status: ${response.statusCode}');
      debugPrint('History response: ${response.body}');

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid server response');
      }

      if (response.statusCode == 200 && data['success'] == true) {
        final records = data['history'];

        if (!mounted) return;

        setState(() {
          history = records is List ? records : [];
        });
      } else {
        throw Exception(
          data['message']?.toString() ?? 'Unable to load history',
        );
      }
    } catch (e) {
      debugPrint('Sound History Error: $e');

      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  int get uniqueSounds {
    return history
        .whereType<Map>()
        .map((item) => item['detected_sound']?.toString() ?? 'Unknown')
        .toSet()
        .length;
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(date);
    } catch (_) {
      return 'Date unavailable';
    }
  }

  String displayValue(dynamic value, String suffix) {
    if (value == null) return 'N/A';
    return '$value$suffix';
  }

  List<dynamic> getPredictions(dynamic item) {
    if (item is! Map) return [];

    final predictions = item['predictions'];

    if (predictions is List) return predictions;

    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
        title: const Text(
          'Sound History',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh history',
            onPressed: fetchHistory,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: primary),
            )
          : errorMessage != null
              ? _buildError()
              : RefreshIndicator(
                  onRefresh: fetchHistory,
                  color: primary,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(18),
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 850,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Your sound activity',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: dark,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Review your previous AI sound analysis results.',
                                    style: TextStyle(
                                      color: Color(0xFF8993A8),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 22),

                                  // Statistics
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _statCard(
                                          'Total Analyses',
                                          history.length.toString(),
                                          Icons.audio_file_rounded,
                                          const Color(0xFF4263EB),
                                          const Color(0xFFE9EEFF),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _statCard(
                                          'Detected Sounds',
                                          uniqueSounds.toString(),
                                          Icons.graphic_eq_rounded,
                                          const Color(0xFF159B83),
                                          const Color(0xFFE4F7F3),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 25),

                                  
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      const Text(
                                        'Analysis Records',
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF17213A),
                                        ),
                                      ),

                                      SizedBox(
                                        width: 145,
                                        height: 42,
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => SoundAnalysisPage(
                                                  email: widget.email,
                                                ),
                                              ),
                                            ).then((_) => fetchHistory());
                                          },
                                          icon: const Icon(Icons.add_rounded, size: 17),
                                          label: const Text(
                                            'New Analysis',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF4263EB),
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 15),

                                  if (history.isEmpty)
                                    _emptyState()
                                  else
                                    ...history.map((item) {
                                      if (item is! Map) {
                                        return const SizedBox.shrink();
                                      }

                                      return _historyCard(item);
                                    }),

                                  const SizedBox(height: 20),

                                  const Center(
                                    child: Text(
                                      'SoundSense · AI-powered sound intelligence',
                                      style: TextStyle(
                                        color: Color(0xFFA0A9B8),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    Color iconBackground,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9EDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: dark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF8993A8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(Map item) {
    final predictions = getPredictions(item);

    final sound = item['detected_sound']?.toString() ?? 'Unknown';
    final confidence = item['confidence']?.toString() ?? '0';
    final audioName = item['audio_name']?.toString() ?? 'Audio file';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EEFF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.audio_file_rounded,
                  color: primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  audioName,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.graphic_eq_rounded,
                  color: primary,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detected Sound',
                        style: TextStyle(
                          color: Color(0xFF8993A8),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        sound,
                        style: const TextStyle(
                          color: dark,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$confidence%',
                  style: const TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          _detailRow(
            Icons.timer_outlined,
            'Duration',
            displayValue(item['duration'], ' seconds'),
          ),
          _detailRow(
            Icons.settings_input_component_rounded,
            'Sample Rate',
            displayValue(item['sample_rate'], ' Hz'),
          ),
          _detailRow(
            Icons.calendar_today_outlined,
            'Uploaded',
            formatDate(item['uploaded_at']),
          ),

          if (predictions.isNotEmpty) ...[
            const SizedBox(height: 13),
            const Divider(color: Color(0xFFE9EDF5)),
            const SizedBox(height: 8),
            const Text(
              'AI Predictions',
              style: TextStyle(
                color: dark,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),

            ...predictions.map((prediction) {
              if (prediction is! Map) {
                return const SizedBox.shrink();
              }

              final predictionSound =
                  prediction['sound']?.toString() ?? 'Unknown';
              final predictionConfidence =
                  prediction['confidence']?.toString() ?? '0';

              return Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 7,
                      color: primary,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        predictionSound,
                        style: const TextStyle(
                          fontSize: 12,
                          color: dark,
                        ),
                      ),
                    ),
                    Text(
                      '$predictionConfidence%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF8993A8),
            size: 17,
          ),
          const SizedBox(width: 9),
          Text(
            '$title: ',
            style: const TextStyle(
              color: Color(0xFF8993A8),
              fontSize: 12,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: dark,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDF5)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.audio_file_outlined,
            size: 50,
            color: Color(0xFF9AA4B7),
          ),
          SizedBox(height: 12),
          Text(
            'No sound analysis records found.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your previous analyses will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF8993A8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFE05A5A),
              size: 50,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to load sound history',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: fetchHistory,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
