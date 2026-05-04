import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

// BASE URL
const String baseUrl = kIsWeb
    ? "http://localhost/tugas_232048/api.php?method="
    : "http://10.0.2.2/tugas_232048/api.php?method=";

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  TextEditingController title = TextEditingController();

  Uint8List? thumbnailBytes;
  Uint8List? videoBytes;

  String thumbnailName = "";
  String videoName = "";

  final picker = ImagePicker();

  // PICK IMAGE
  Future pickThumbnail() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      thumbnailBytes = await image.readAsBytes();
      thumbnailName = image.name;

      setState(() {});
    }
  }

  // PICK VIDEO
  Future pickVideo() async {
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);

    if (video != null) {
      videoBytes = await video.readAsBytes();
      videoName = video.name;

      setState(() {});
    }
  }

  // ================= SIMPAN =================
  Future saveData() async {
    print("TOMBOL DIKLIK"); // 🔥 DEBUG

    var uri = Uri.parse(baseUrl + "insert");

    var request = http.MultipartRequest("POST", uri);

    request.fields['title'] = title.text;

    if (thumbnailBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'thumbnail',
          thumbnailBytes!,
          filename: thumbnailName,
        ),
      );
    }

    if (videoBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'video',
          videoBytes!,
          filename: videoName,
        ),
      );
    }

    var response = await request.send();

    var res = await http.Response.fromStream(response);

    print(res.body); // 🔥 lihat response API

    if (response.statusCode == 200) {
      Navigator.pop(context); // 🔥 WAJIB biar refresh
    } else {
      print("GAGAL SIMPAN");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Data")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            const SizedBox(height: 20),

            // THUMBNAIL
            Row(
              children: [
                Expanded(
                  child: Text(
                    thumbnailName.isEmpty
                        ? "Belum pilih thumbnail"
                        : thumbnailName,
                  ),
                ),
                ElevatedButton(
                  onPressed: pickThumbnail,
                  child: const Text("Browse"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // VIDEO
            Row(
              children: [
                Expanded(
                  child: Text(
                    videoName.isEmpty
                        ? "Belum pilih video"
                        : videoName,
                  ),
                ),
                ElevatedButton(
                  onPressed: pickVideo,
                  child: const Text("Browse"),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // BUTTON SIMPAN
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveData, // 🔥 INI YANG PENTING
                child: const Text("Simpan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}