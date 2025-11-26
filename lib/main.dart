import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:player/player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(MaterialApp(home: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final TextEditingController _controller = TextEditingController(
    text:
        // 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        'https://razrab.6fa12b864c11.ru/source/get?path=01992923-20da-7009-954e-79bdf7d5a834&start=2025-11-26T08:35:59.000Z&duration=1399&token=29641027-e417-4595-a928-2f943ee570f2&format=mp4'
  );
  String _videoUrl = '';

  @override
  void initState() {
    super.initState();

    _videoUrl = _controller.text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VLC player Demo')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: TextField(controller: _controller)),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _videoUrl = _controller.text;
                    });
                  },
                  style: ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  child: Icon(Icons.check_rounded),
                ),
              ],
            ),
            SizedBox(height: 16),

            PlayerWidget(playerType: PlayerType.vlc, urlVlcPlayer: _videoUrl),
          ],
        ),
      ),
    );
  }
}
