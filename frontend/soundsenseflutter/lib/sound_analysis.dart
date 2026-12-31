
import 'config/api_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';


class SoundAnalysisPage extends StatefulWidget {
  final String email;

  const SoundAnalysisPage({
    super.key,
    required this.email,
  });

  @override
  State<SoundAnalysisPage> createState() => _SoundAnalysisPageState();
}

class _SoundAnalysisPageState extends State<SoundAnalysisPage> {
  PlatformFile? selectedFile;

  final AudioPlayer audioPlayer = AudioPlayer();
  bool isAnalyzing = false;
  Map<String, dynamic>? analysisResult;

  bool isLoading = false;

  // Select audio file
  Future<void> pickAudioFile() async {
    try {
      PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['wav', 'mp3', 'ogg', 'flac', 'm4a'],
      );

      if (file != null) {
        setState(() {
          isLoading = true;
        });

        final audioBytes = await file.readAsBytes();

        await audioPlayer.setAudioSource(
          MyCustomSource(
            audioBytes,
            file.extension ?? '',
          ),
        );

        setState(() {
          selectedFile = file;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio selection error: $e')),
      );
    }
  }


Future<void> analyzeSound() async {
  if (selectedFile == null) return;

  setState(() {
    isAnalyzing = true;
    analysisResult = null;
  });

  try {
    final audioBytes = await selectedFile!.readAsBytes();

    var request = http.MultipartRequest(
      'POST',
      ApiConfig.endpoint('/sound-analysis-api/'),
    );

    request.fields['email'] = widget.email;

    request.files.add(
      http.MultipartFile.fromBytes(
        'audio_file',
        audioBytes,
        filename: selectedFile!.name,
      ),
    );

    var streamedResponse = await request.send();

    var response = await http.Response.fromStream(streamedResponse);

    debugPrint('Django API Response: ${response.body}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      setState(() {
        analysisResult = data;
      });
    } else {
      throw Exception(data['message'] ?? 'Analysis failed');
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Analysis error: $e')),
    );
  } finally {
    if (mounted) {
      setState(() {
        isAnalyzing = false;
      });
    }
  }
}


  Widget _buildIntelligenceCard(Map<String, dynamic> insight) {
    final bool possibleAlert = insight['possible_alert_sound'] == true;
    final alternatives = insight['alternative_interpretations'] is List
        ? insight['alternative_interpretations'] as List
        : const [];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology_alt, color: Colors.indigo),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('AI Sound Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                if (possibleAlert)
                  const Icon(Icons.warning_amber_rounded, color: Colors.deepOrange),
              ],
            ),
            const SizedBox(height: 14),
            _insightLine('Category', insight['category']),
            _insightLine('Confidence assessment', insight['confidence_label']),
            const SizedBox(height: 8),
            Text((insight['explanation'] ?? '').toString()),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: possibleAlert ? Colors.orange.withValues(alpha: 0.10) : Colors.indigo.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Status: ${(insight['alert_level'] ?? 'Informational').toString()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text((insight['alert_message'] ?? '').toString()),
                ],
              ),
            ),
            if (alternatives.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Other possible matches', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              ...alternatives.map((item) {
                if (item is! Map) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(child: Text((item['sound'] ?? 'Unknown').toString())),
                      Text('${item['confidence'] ?? 0}%'),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 12),
            Text(
              (insight['safety_disclaimer'] ?? '').toString(),
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _insightLine(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 145, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text((value ?? 'Unknown').toString())),
        ],
      ),
    );
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SoundSense - Sound Analysis'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            const Text(
              'Sound Analysis',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 3,

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  children: [

                    const Icon(
                      Icons.audio_file,
                      size: 55,
                      color: Colors.indigo,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Upload an Audio File',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton.icon(
                      onPressed: isLoading ? null : pickAudioFile,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Choose Audio'),
                    ),

                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.all(15),
                        child: CircularProgressIndicator(),
                      ),

                    if (selectedFile != null) ...[

                      const SizedBox(height: 15),

                      Text(
                        selectedFile!.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 15),

                      StreamBuilder<PlayerState>(
                        stream: audioPlayer.playerStateStream,

                        builder: (context, snapshot) {
                          final playing =
                              snapshot.data?.playing ?? false;

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [

                              IconButton(
                                icon: Icon(
                                  playing
                                      ? Icons.pause_circle
                                      : Icons.play_circle,
                                  size: 45,
                                  color: Colors.indigo,
                                ),

                                onPressed: () async {
                                  if (playing) {
                                    await audioPlayer.pause();
                                  } else {
                                    await audioPlayer.play();
                                  }
                                },
                              ),

                              const Text('Play Audio'),
                            ],
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                       onPressed: selectedFile == null || isAnalyzing
                        ? null
                        : analyzeSound,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                        ),

                        child: isAnalyzing
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Analyze Sound'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
                        if (analysisResult != null) ...[
              const SizedBox(height: 25),

              const Text(
                'Analysis Summary',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detected Sound: ${analysisResult!['detected_sound']}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Confidence: ${analysisResult!['confidence']}%',
                      ),
                      Text(
                        'Duration: ${analysisResult!['duration']} seconds',
                      ),
                      Text(
                        'Sample Rate: ${analysisResult!['sample_rate']} Hz',
                      ),
                      Text(
                        'Uploaded At: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(analysisResult!['uploaded_at']).toLocal())}',
                      ),
                    ],
                  ),
                ),
              ),

              if (analysisResult!['intelligence'] is Map) ...[
                const SizedBox(height: 18),
                _buildIntelligenceCard(
                  Map<String, dynamic>.from(analysisResult!['intelligence'] as Map),
                ),
              ],

              const SizedBox(height: 20),

              const Text(
                'Top 10 Sound Predictions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...((analysisResult!['results'] as List).map((item) {
                return Card(
                  child: ListTile(
                    title: Text(item['sound'].toString()),
                    trailing: Text(
                      '${item['confidence']}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ),
                );
              }).toList()),
            ],
          ],
        ),
      ),
    );
  }
}

// Audio source for playing selected file bytes
class MyCustomSource extends StreamAudioSource {
  final List<int> audioBytes;
  final String extension;

  MyCustomSource(this.audioBytes, this.extension);

  @override
  Future<StreamAudioResponse> request([
    int? start,
    int? end,
  ]) async {
    start ??= 0;
    end ??= audioBytes.length;

    final contentTypes = {
      'wav': 'audio/wav',
      'mp3': 'audio/mpeg',
      'ogg': 'audio/ogg',
      'flac': 'audio/flac',
      'm4a': 'audio/mp4',
    };

    return StreamAudioResponse(
      sourceLength: audioBytes.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(audioBytes.sublist(start, end)),
      contentType: contentTypes[extension.toLowerCase()] ??
          'application/octet-stream',
    );
  }
}
