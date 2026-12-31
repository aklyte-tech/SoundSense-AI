
import 'config/api_config.dart';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';

class AIAssistantPage extends StatefulWidget {
  final String email;

  const AIAssistantPage({
    super.key,
    required this.email,
  });

  @override
  State<AIAssistantPage> createState() => _AIAssistantPageState();
}

class _AIAssistantPageState extends State<AIAssistantPage> {
  final AudioRecorder recorder = AudioRecorder();
  final AudioPlayer audioPlayer = AudioPlayer();
  final TextEditingController textController = TextEditingController();

  bool isRecording = false;
  bool isConverting = false;
  bool isGenerating = false;

  String voiceStatus = 'Ready to record.';
  String textStatus = 'Ready.';
  String convertedText = '';

  Future<void> startRecording() async {
    try {
      final permission = await recorder.hasPermission();

      if (!permission) {
        throw Exception('Microphone permission denied');
      }

      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: '',
      );

      setState(() {
        isRecording = true;
        convertedText = '';
        voiceStatus = 'Recording... Please speak.';
      });

      await Future.delayed(const Duration(seconds: 10));

      if (!mounted || !isRecording) return;

      await stopRecording();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isRecording = false;
        voiceStatus = 'Recording error: $e';
      });
    }
  }

  Future<void> stopRecording() async {
    try {
      final recordingPath = await recorder.stop();

      if (!mounted) return;

      setState(() {
        isRecording = false;
        voiceStatus = 'Uploading and converting voice...';
        isConverting = true;
      });

      if (recordingPath == null) {
        throw Exception('No recording found');
      }

      // Read the browser recording Blob URL.
      final audioResponse = await http.get(
        Uri.parse(recordingPath),
      );

      if (audioResponse.statusCode != 200) {
        throw Exception('Unable to read recorded audio');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          ApiConfig.endpoint('/voice-to-text-api/').toString(),
        ),
      );

      request.fields['email'] = widget.email;

      request.files.add(
        http.MultipartFile.fromBytes(
          'audio',
          audioResponse.bodyBytes,
          filename: 'recording.wav',
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        setState(() {
          convertedText = data['text'] ?? '';
          voiceStatus = 'Voice converted successfully!';
        });
      } else {
        throw Exception(
          data['message'] ?? 'Voice conversion failed',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        voiceStatus = 'Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isConverting = false;
        });
      }
    }
  }

  Future<void> generateVoice() async {
    final text = textController.text.trim();

    if (text.isEmpty) {
      setState(() {
        textStatus = 'Please enter some text.';
      });
      return;
    }

    setState(() {
      isGenerating = true;
      textStatus = 'Generating voice...';
    });

    try {
      final response = await http.post(
        Uri.parse(
          ApiConfig.endpoint('/text-to-voice-api/').toString(),
        ),
        body: {
          'email': widget.email,
          'text': text,
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        final audioUrl = data['audio_url'];

        await audioPlayer.setUrl(audioUrl);
        await audioPlayer.play();

        setState(() {
          textStatus = 'Voice generated successfully!';
        });
      } else {
        throw Exception(
          data['message'] ?? 'Voice generation failed',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        textStatus = 'Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isGenerating = false;
        });
      }
    }
  }

  @override
  void dispose() {
    recorder.dispose();
    audioPlayer.dispose();
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Voice & Text Assistant'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Voice & Text Assistant',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            // VOICE TO TEXT

            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.mic,
                      size: 40,
                      color: Colors.indigo,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Voice to Text',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Record your voice for 10 seconds '
                      'and convert it into text using AI.',
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isRecording ||
                                isConverting ||
                                isGenerating
                            ? null
                            : startRecording,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                        ),
                        child: Text(
                          isRecording
                              ? 'Recording...'
                              : 'Start Recording',
                        ),
                      ),
                    ),

                    if (isRecording || isConverting)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),

                    const SizedBox(height: 12),

                    Text(voiceStatus),

                    if (convertedText.isNotEmpty) ...[
                      const SizedBox(height: 15),

                      const Text(
                        'Converted Text:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.indigo.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SelectableText(convertedText),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // TEXT TO VOICE

            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.volume_up,
                      size: 40,
                      color: Colors.indigo,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Text to Voice',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Enter text and convert it into natural '
                      'speech using AI.',
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: textController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Enter your text here...',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isGenerating ||
                                isRecording ||
                                isConverting
                            ? null
                            : generateVoice,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                        ),
                        child: isGenerating
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Generate Voice'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(textStatus),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



