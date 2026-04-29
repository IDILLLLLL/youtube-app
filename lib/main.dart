import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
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

// ================= HOME =================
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

      // ================= TOMBOL + =================
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple.shade200,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const InputPage(),
            ),
          ).then((value) {
            getData();
          });
        },
      ),

      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, i) {
          String gambar =
              "${baseUrl}thumbnail/${data[i]['thumbnail']}";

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
                      errorBuilder:
                          (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey.shade300,
                          child: const Center(
                            child: Icon(Icons.image),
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

// ================= INPUT PAGE =================
class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  TextEditingController title = TextEditingController();

  Uint8List? thumbBytes;
  Uint8List? videoBytes;

  String thumbName = "";
  String videoName = "";

  Future pilihThumbnail() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null) {
      setState(() {
        thumbBytes = result.files.first.bytes;
        thumbName = result.files.first.name;
      });
    }
  }

  Future pilihVideo() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(
      type: FileType.video,
      withData: true,
    );

    if (result != null) {
      setState(() {
        videoBytes = result.files.first.bytes;
        videoName = result.files.first.name;
      });
    }
  }

  Future simpan() async {
    var uri =
        Uri.parse("${baseUrl}api.php?aksi=tambah");

    var request =
        http.MultipartRequest("POST", uri);

    request.fields["title"] = title.text;

    request.files.add(
      http.MultipartFile.fromBytes(
        "thumbnail",
        thumbBytes!,
        filename: thumbName,
      ),
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        "video",
        videoBytes!,
        filename: videoName,
      ),
    );

    await request.send();

    if (mounted) Navigator.pop(context);
  }

  Widget kotak({
    required String text,
    required VoidCallback tap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
      ),
      height: 55,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey),
      ),
      child: Row(
        children: [
          Expanded(child: Text(text)),
          IconButton(
            onPressed: tap,
            icon: const Icon(Icons.add),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffe9e1ef),

      appBar: AppBar(
        title: const Text("Input Data"),
        backgroundColor: Colors.deepPurple.shade200,
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: InputDecoration(
                hintText: "Title",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(height: 15),

            kotak(
              text: thumbName == ""
                  ? "Thumbnail"
                  : thumbName,
              tap: pilihThumbnail,
            ),

            kotak(
              text: videoName == ""
                  ? "Video"
                  : videoName,
              tap: pilihVideo,
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.deepPurple.shade200,
                ),
                onPressed: simpan,
                child: const Text(
                  "Simpan",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ================= VIDEO PAGE =================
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
        title: Text(widget.title),
        backgroundColor: Colors.deepPurple.shade200,
      ),

      body: Center(
        child: ready
            ? SizedBox(
                width: 280,
                height: 500,
                child: VideoPlayer(controller),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}