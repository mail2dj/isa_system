import 'package:flutter/material.dart';

class ObjectDetectorView extends StatelessWidget {
  const ObjectDetectorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title:
            const Text("사물 인식", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.widgets, size: 80, color: Colors.blue[300]),
            const SizedBox(height: 20),
            const Text(
              "사물 인식기 준비 중입니다.",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54),
            ),
            const SizedBox(height: 10),
            const Text(
              "카메라에 비친 이삿짐 물건들을 찾아냅니다.",
              style: TextStyle(fontSize: 16, color: Colors.black38),
            ),
          ],
        ),
      ),
    );
  }
}
