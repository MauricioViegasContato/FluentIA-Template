import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/chat_viewmodel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatViewModel()..init(),
      child: MaterialApp(
        title: 'FluentIA - Voice Practice',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<ChatViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('FluentIA — Voice Practice')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'You (recognized):',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      vm.recognizedText ?? '-',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Assistant (reply):',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      vm.replyText ?? '-',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    if (vm.correction != null) ...[
                      const Text(
                        'Correction / Suggestion:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        vm.correction!,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                FloatingActionButton.extended(
                  heroTag: 'record',
                  label: vm.isRecording
                      ? const Text('Recording...')
                      : const Text('Hold to Speak'),
                  icon: Icon(vm.isRecording ? Icons.mic : Icons.mic_none),
                  backgroundColor: vm.isRecording ? Colors.red : null,
                  onPressed: vm.isProcessing
                      ? null
                      : () async {
                          if (!vm.isRecording) {
                            await vm.startRecording();
                          } else {
                            await vm.stopRecordingAndSend();
                          }
                        },
                ),

                ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play reply'),
                  onPressed: vm.replyAudioExists
                      ? () => vm.playReplyAudio()
                      : null,
                ),
              ],
            ),

            const SizedBox(height: 8),
            if (vm.isProcessing) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
