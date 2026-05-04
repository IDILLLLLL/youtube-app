import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'add.dart';
import 'edit.dart';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

// BASE URL
const String baseUrl = kIsWeb
    ? "http://localhost/tugas_232048/api.php?method="
    : "http://10.0.2.2/tugas_232048/api.php?method=";

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List data = [];

  Future getData() async {
    final res = await http.get(Uri.parse(baseUrl + "get"));

    if (res.statusCode == 200) {
      setState(() {
        data = jsonDecode(res.body);
      });
    }
  }

  Future deleteData(int id) async {
    await http.post(
      Uri.parse(baseUrl + "delete"),
      body: {"id": id.toString()},
    );
    getData();
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tugas 7 Database")),

      body: data.isEmpty
          ? const Center(child: Text("Belum ada data"))
          : ListView.builder(
              itemCount: data.length,
              itemBuilder: (_, i) {
                var item = data[i];

                return GestureDetector(
                  // TAP → PLAY VIDEO
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            VideoPage(url: item['video']),
                      ),
                    );
                  },

                  // LONG PRESS → EDIT / DELETE
                  onLongPress: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (_) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text("Edit"),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EditPage(data: item),
                                  ),
                                ).then((_) => getData());
                              },
                            ),
                            ListTile(
                              title: const Text("Hapus"),
                              onTap: () {
                                Navigator.pop(context);
                                deleteData(item['id']);
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },

                  child: Card(
                    margin: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.network(
                          item['thumbnail'],
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image, size: 100),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            item['title'],
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPage()),
          ).then((_) => getData());
        },
      ),
    );
  }
}

// ================= VIDEO PLAYER =================
class VideoPage extends StatefulWidget {
  final String url;

  const VideoPage({super.key, required this.url});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late VideoPlayerController controller;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.network(widget.url)
      ..initialize().then((_) {
        setState(() {});
        controller.play();
      });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Play Video")),
      body: Center(
        child: controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              )
            : const CircularProgressIndicator(),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            controller.value.isPlaying
                ? controller.pause()
                : controller.play();
          });
        },
        child: Icon(
          controller.value.isPlaying
              ? Icons.pause
              : Icons.play_arrow,
        ),
      ),
    );
  }
}