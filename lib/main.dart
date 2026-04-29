import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

void main() {
  runApp(const MyApp());
}

const String baseUrl = "http://localhost/tugas-232048/";

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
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

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future getData() async {
    var res = await http.get(
      Uri.parse("${baseUrl}api.php?aksi=tampil"),
    );

    setState(() {
      data = jsonDecode(res.body);
    });
  }

  Future hapus(id) async {
    await http.get(
      Uri.parse("${baseUrl}api.php?aksi=hapus&id=$id"),
    );

    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffe9e1ef),

      appBar: AppBar(
        title: const Text("Tugas 7 Database"),
        backgroundColor: Colors.deepPurple.shade200,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple.shade200,
        child: const Icon(Icons.add),
        onPressed: () {},
      ),

      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, i) {
          /// FIX THUMBNAIL
          String gambar =
              "${baseUrl}thumbnail/${data[i]['thumbnail']}?v=${DateTime.now().millisecondsSinceEpoch}";

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoPage(
                    title: data[i]['title'],
                    video: data[i]['video'],
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      gambar,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,

                      /// LOADING
                      loadingBuilder:
                          (context, child, progress) {
                        if (progress == null) return child;

                        return Container(
                          height: 200,
                          color: Colors.grey.shade300,
                          child: const Center(
                            child:
                                CircularProgressIndicator(),
                          ),
                        );
                      },

                      /// ERROR
                      errorBuilder:
                          (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey.shade300,
                          child: const Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.red,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    data[i]['title'],
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () {
                        hapus(data[i]['id']);
                      },
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class VideoPage extends StatefulWidget {
  final String title;
  final String video;

  const VideoPage({
    super.key,
    required this.title,
    required this.video,
  });

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late VideoPlayerController controller;
  bool ready = false;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.networkUrl(
      Uri.parse(baseUrl + "video/" + widget.video),
    )..initialize().then((_) {
        setState(() {
          ready = true;
        });

        controller.play();
        controller.setLooping(true);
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
      backgroundColor: const Color(0xffe9e1ef),

      appBar: AppBar(
        backgroundColor: Colors.deepPurple.shade200,
        title: Text(widget.title),
      ),

      body: ready
          ? Center(
              child: Container(
                width: 280,
                height: 500,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius:
                      BorderRadius.circular(15),
                ),
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(15),
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width:
                          controller.value.size.width,
                      height:
                          controller.value.size.height,
                      child: VideoPlayer(
                        controller,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : const Center(
              child: CircularProgressIndicator(),
            ),
            
    );
  }
}