import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

import 'add.dart';
import 'edit.dart';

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

    final res = await http.get(
      Uri.parse(baseUrl + "get"),
    );

    if (res.statusCode == 200) {

      setState(() {
        data = jsonDecode(res.body);
      });

    }
  }

  Future deleteData(int id) async {

    await http.post(
      Uri.parse(baseUrl + "delete"),
      body: {
        "id": id.toString(),
      },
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

      appBar: AppBar(
        title: const Text("Tugas"),
      ),

      body: data.isEmpty
          ? const Center(
              child: Text("Belum ada data"),
            )
          : Padding(

              padding: const EdgeInsets.all(10),

              child: GridView.builder(

                itemCount: data.length,

                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(

                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.9,

                ),

                itemBuilder: (_, i) {

                  var item = data[i];

                  return GestureDetector(

                    // PLAY VIDEO
                    onTap: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VideoPage(
                            url: item['video'],
                          ),
                        ),
                      );

                    },

                    // EDIT DELETE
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

                                onTap: () async {

                                  Navigator.pop(context);

                                  bool? confirm =
                                      await showDialog(

                                    context: context,

                                    builder: (context) {

                                      return AlertDialog(

                                        title:
                                            const Text("Konfirmasi"),

                                        content: const Text(
                                          "Yakin ingin menghapus data ini?",
                                        ),

                                        actions: [

                                          TextButton(

                                            onPressed: () {

                                              Navigator.pop(
                                                context,
                                                false,
                                              );

                                            },

                                            child:
                                                const Text("No"),
                                          ),

                                          TextButton(

                                            onPressed: () {

                                              Navigator.pop(
                                                context,
                                                true,
                                              );

                                            },

                                            child:
                                                const Text("Yes"),
                                          ),

                                        ],
                                      );
                                    },
                                  );

                                  if (confirm == true) {

                                    deleteData(
                                      int.parse(
                                        item['id'].toString(),
                                      ),
                                    );

                                  }
                                },
                              ),

                            ],
                          );
                        },
                      );
                    },

                    child: Card(

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Expanded(

                            child: ClipRRect(

                              borderRadius:
                                  const BorderRadius.vertical(
                                top: Radius.circular(15),
                              ),

                              child: Image.network(

                                item['thumbnail'],

                                width: double.infinity,

                                fit: BoxFit.cover,

                                errorBuilder:
                                    (_, __, ___) =>
                                        const Icon(
                                  Icons.image,
                                  size: 80,
                                ),
                              ),
                            ),
                          ),

                          Padding(

                            padding:
                                const EdgeInsets.all(10),

                            child: Text(

                              item['title'],

                              maxLines: 1,

                              overflow:
                                  TextOverflow.ellipsis,

                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),

                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

      floatingActionButton: FloatingActionButton(

        child: const Icon(Icons.add),

        onPressed: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddPage(),
            ),
          ).then((_) => getData());

        },
      ),
    );
  }
}

// ================= VIDEO PAGE =================

class VideoPage extends StatefulWidget {

  final String url;

  const VideoPage({
    super.key,
    required this.url,
  });

  @override
  State<VideoPage> createState() =>
      _VideoPageState();
}

class _VideoPageState
    extends State<VideoPage> {

  late VideoPlayerController controller;

  @override
  void initState() {

    super.initState();

    controller =
        VideoPlayerController.network(
      widget.url,
    )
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

      appBar: AppBar(
        title: const Text("Play Video"),
      ),

      body: Center(

        child: controller.value.isInitialized

            ? AspectRatio(

                aspectRatio:
                    controller.value.aspectRatio,

                child: VideoPlayer(controller),
              )

            : const CircularProgressIndicator(),
      ),

      floatingActionButton:
          FloatingActionButton(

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