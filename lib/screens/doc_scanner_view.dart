import 'package:flutter/material.dart';

class DocScannerView extends StatelessWidget {
  const DocScannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title:
            const Text("문서 스캐너", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.document_scanner, size: 80, color: Colors.blue[300]),
            const SizedBox(height: 20),
            const Text(
              "문서 스캐너 준비 중입니다.",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54),
            ),
            const SizedBox(height: 10),
            const Text(
              "문서의 테두리를 자동으로 인식해서 자릅니다.",
              style: TextStyle(fontSize: 16, color: Colors.black38),
            ),
          ],
        ),
      ),
    );
  }
}
