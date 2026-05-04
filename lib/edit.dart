import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main.dart';

class EditPage extends StatefulWidget {
  final Map data;
  const EditPage({super.key, required this.data});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  final TextEditingController title = TextEditingController();

  html.File? thumbnailFile;
  html.File? videoFile;

  Uint8List? thumbnailBytes;
  Uint8List? videoBytes;

  @override
  void initState() {
    super.initState();
    title.text = widget.data['title'];
  }

  // ================= PICK THUMBNAIL =================
  void pickThumbnail() {
    final input = html.FileUploadInputElement();
    input.accept = 'image/*';
    input.click();

    input.onChange.listen((event) {
      final file = input.files!.first;
      final reader = html.FileReader();

      reader.readAsArrayBuffer(file);

      reader.onLoadEnd.listen((event) {
        setState(() {
          thumbnailFile = file;
          thumbnailBytes = reader.result as Uint8List;
        });
      });
    });
  }

  // ================= PICK VIDEO =================
  void pickVideo() {
    final input = html.FileUploadInputElement();
    input.accept = 'video/*';
    input.click();

    input.onChange.listen((event) {
      final file = input.files!.first;
      final reader = html.FileReader();

      reader.readAsArrayBuffer(file);

      reader.onLoadEnd.listen((event) {
        setState(() {
          videoFile = file;
          videoBytes = reader.result as Uint8List;
        });
      });
    });
  }

  // ================= UPDATE =================
  Future updateData() async {
    var uri = Uri.parse(baseUrl + "update");

    var request = http.MultipartRequest('POST', uri);

    request.fields['id'] = widget.data['id'].toString();
    request.fields['title'] = title.text;

    if (thumbnailBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'thumbnail',
          thumbnailBytes!,
          filename: thumbnailFile!.name,
        ),
      );
    }

    if (videoBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'video',
          videoBytes!,
          filename: videoFile!.name,
        ),
      );
    }

    var response = await request.send();

    if (response.statusCode == 200) {
      Navigator.pop(context);
    } else {
      print("Update gagal");
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Data")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // TITLE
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
                    thumbnailFile?.name ??
                        widget.data['thumbnail'].toString().split('/').last,
                  ),
                ),
                ElevatedButton(
                  onPressed: pickThumbnail,
                  child: const Text("Browse"),
                )
              ],
            ),

            const SizedBox(height: 20),

            // VIDEO
            Row(
              children: [
                Expanded(
                  child: Text(
                    videoFile?.name ??
                        widget.data['video'].toString().split('/').last,
                  ),
                ),
                ElevatedButton(
                  onPressed: pickVideo,
                  child: const Text("Browse"),
                )
              ],
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: updateData,
              child: const Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}