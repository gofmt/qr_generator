import 'dart:typed_data';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:file_selector/file_selector.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '二维码生成器',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const QrGeneratePage(),
    );
  }
}

class QrGeneratePage extends StatefulWidget {
  const QrGeneratePage({super.key});

  @override
  State<QrGeneratePage> createState() => _QrGeneratePageState();
}

class _QrGeneratePageState extends State<QrGeneratePage> {
  final TextEditingController _textCtrl = TextEditingController();
  final GlobalKey _qrKey = GlobalKey();
  String? qrData;
  double qrSize = 360;

  // 生成二维码
  void generateQr() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("请输入内容")));
      return;
    }
    setState(() {
      qrData = text;
    });
  }

  //   保存代码
  Future<void> saveQrWithSaveDialog() async {
    if (qrData == null) return;
    final boundary =
        _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ImageByteFormat.png);
    final Uint8List pngBytes = byteData!.buffer.asUint8List();

    final saveLoc = await getSaveLocation(
      suggestedName: "qrcode.png",
      acceptedTypeGroups: [
        XTypeGroup(label: "PNG", extensions: ["png"]),
      ],
    );
    if (saveLoc == null) return;

    final xFile = XFile.fromData(pngBytes, mimeType: "image/png");
    await xFile.saveTo(saveLoc.path);

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("保存成功")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("二维码生成工具")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            TextField(
              controller: _textCtrl,
              decoration: const InputDecoration(
                labelText: "输入文字/链接",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: generateQr,
                    child: const Text("生成二维码"),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: saveQrWithSaveDialog,
                  child: const Text("保存图片"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Slider(
              label: "大小：${qrSize.round()}",
              value: qrSize,
              min: 120,
              max: 320,
              onChanged: (v) => setState(() => qrSize = v),
            ),
            const SizedBox(height: 16),
            if (qrData != null)
              RepaintBoundary(
                key: _qrKey,
                child: QrImageView(
                  data: qrData!,
                  size: qrSize,
                  backgroundColor: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
