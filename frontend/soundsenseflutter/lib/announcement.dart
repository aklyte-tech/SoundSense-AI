
import 'config/api_config.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;

class AnnouncementPage extends StatefulWidget {
  final String email;

  const AnnouncementPage({
    super.key,
    required this.email,
  });

  @override
  State<AnnouncementPage> createState() =>
      _AnnouncementPageState();
}

class _AnnouncementPageState extends State<AnnouncementPage> {

  final AudioRecorder recorder = AudioRecorder();
  final AudioPlayer audioPlayer = AudioPlayer();

  PlatformFile? selectedFile;

  Uint8List? recordedBytes;

  String? recordedPath;
  String? audioUrl;

  String transcription = "";
  String importantInformation = "";

  bool isRecording = false;
  bool isProcessing = false;
  bool hasResult = false;

  final String baseUrl = ApiConfig.baseUrl;

  // Start live recording
  Future<void> startRecording() async {

    try {

      bool permission = await recorder.hasPermission();

      if (!permission) {
        showMessage("Microphone permission is required.");
        return;
      }

      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.opus,
        ),
        path: "announcement.webm",
      );

      setState(() {
        isRecording = true;
        selectedFile = null;
        recordedBytes = null;
        hasResult = false;
      });

    } catch (e) {
      showMessage("Recording error: $e");
    }
  }

  // Stop recording
  Future<void> stopRecording() async {

    try {

      recordedPath = await recorder.stop();

      if (recordedPath == null) {
        showMessage("Recording not available.");
        return;
      }

      // Read recorded audio bytes in Flutter Web.
      final response = await http.get(
        Uri.parse(recordedPath!),
      );

      if (response.statusCode != 200) {
        showMessage("Could not read the recording.");
        return;
      }

      setState(() {
        recordedBytes = response.bodyBytes;
        isRecording = false;
      });

    } catch (e) {
      showMessage("Error stopping recording: $e");
    }
  }

  // Select audio file
  Future<void> pickAudio() async {

  PlatformFile? file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: [
      'wav',
      'mp3',
      'm4a',
      'ogg',
      'flac',
      'webm',
    ],
  );

  if (file != null) {
    setState(() {
      selectedFile = file;
      recordedBytes = null;
      hasResult = false;
    });
  }
}

  // Send audio to Django
  Future<void> processAnnouncement() async {

    Uint8List? audioBytes;
    String fileName;

    if (selectedFile != null) {
      audioBytes = await selectedFile!.readAsBytes();
      fileName = selectedFile!.name;
      }else if (recordedBytes != null) {
        audioBytes = recordedBytes;
        fileName = "announcement.webm";

    } else {

      showMessage("Please record or select an audio file.");
      return;
    }

    if (audioBytes == null || audioBytes.isEmpty) {
      showMessage("Audio data is empty.");
      return;
    }

    setState(() {
      isProcessing = true;
      hasResult = false;
    });

    try {

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/announcement-api/'),
      );

      request.fields['email'] = widget.email;

      request.files.add(
        http.MultipartFile.fromBytes(
          'audio_file',
          audioBytes,
          filename: fileName,
        ),
      );

      var streamedResponse = await request.send();

      var response = await http.Response.fromStream(
        streamedResponse,
      );

      var data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {

        setState(() {

          transcription =
              data['full_transcription'] ?? "";

          importantInformation =
              data['important_information'] ?? "";

          audioUrl =
              data['summary_audio_url'];

          hasResult = true;
        });

      } else {

        showMessage(
          data['message'] ?? "Announcement processing failed.",
        );
      }

    } catch (e) {

      showMessage("Error: $e");

    } finally {

      setState(() {
        isProcessing = false;
      });
    }
  }

  // Play generated summary
  Future<void> playSummary() async {

    if (audioUrl == null) return;

    try {

      await audioPlayer.setUrl(audioUrl!);
      await audioPlayer.play();

    } catch (e) {
      showMessage("Audio playback error: $e");
    }
  }

  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    recorder.dispose();
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Announcement"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [

            const Text(
              "Announcement Processing",
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Live Recording
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Column(
                  children: [

                    const Icon(
                      Icons.mic,
                      size: 45,
                      color: Colors.indigo,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "Live Audio Recording",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (isRecording)
                      const Text(
                        "Recording in progress...",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    ElevatedButton.icon(

                      onPressed: isRecording
                          ? stopRecording
                          : startRecording,

                      icon: Icon(
                        isRecording
                            ? Icons.stop
                            : Icons.mic,
                      ),

                      label: Text(
                        isRecording
                            ? "Stop Recording"
                            : "Start Recording",
                      ),
                    ),

                    if (recordedBytes != null)
                      const Text(
                        "Recording completed successfully.",
                        style: TextStyle(color: Colors.green),
                      ),

                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Audio Upload
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Column(
                  children: [

                    const Icon(
                      Icons.upload_file,
                      size: 45,
                      color: Colors.indigo,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "Upload Audio",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton.icon(

                      onPressed: pickAudio,

                      icon: const Icon(Icons.folder_open),

                      label: const Text("Choose Audio File"),
                    ),

                    if (selectedFile != null)
                      Text(
                        "Selected: ${selectedFile!.name}",
                        textAlign: TextAlign.center,
                      ),

                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Process Button
            ElevatedButton.icon(

              onPressed: (isProcessing || isRecording)
                  ? null
                  : processAnnouncement,

              icon: const Icon(Icons.auto_awesome),

              label: Text(
                isProcessing
                    ? "Processing Announcement..."
                    : "Extract Important Information",
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),

            if (isProcessing) ...[

              const SizedBox(height: 20),

              const Center(
                child: CircularProgressIndicator(),
              ),

              const SizedBox(height: 10),

              const Text(
                "Transcribing audio and extracting important information...",
                textAlign: TextAlign.center,
              ),
            ],

            if (hasResult) ...[

              const SizedBox(height: 25),

              // Full Transcription
              resultCard(
                "Full Transcription",
                transcription,
                Icons.description,
              ),

              const SizedBox(height: 15),

              // Important Information
              resultCard(
                "Important Information",
                importantInformation,
                Icons.info_outline,
              ),

              const SizedBox(height: 15),

              // Summary
              resultCard(
                "Summary",
                importantInformation,
                Icons.summarize,
              ),

              const SizedBox(height: 15),

              // Generated Voice
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),

                  child: Column(
                    children: [

                      const Text(
                        "Generated Voice Output",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ElevatedButton.icon(

                        onPressed: playSummary,

                        icon: const Icon(Icons.play_arrow),

                        label: const Text(
                          "Listen to Summary",
                        ),
                      ),

                    ],
                  ),
                ),
              ),

            ],

          ],
        ),
      ),
    );
  }

  Widget resultCard(
    String title,
    String content,
    IconData icon,
  ) {

    return Card(

      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Row(
              children: [

                Icon(icon, color: Colors.indigo),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              ],
            ),

            const Divider(),

            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
              ),
            ),

          ],
        ),
      ),
    );
  }
}
