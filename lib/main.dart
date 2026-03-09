import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import 'screens/text_scanner_view.dart';
import 'screens/doc_scanner_view.dart';
import 'screens/object_detector_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();

  runApp(MaterialApp(
    home: MainAppScreens(cameras: cameras),
    debugShowCheckedModeBanner: false,
  ));
}

class MainAppScreens extends StatefulWidget {
  final List<CameraDescription> cameras;

  const MainAppScreens({super.key, required this.cameras});

  @override
  State<MainAppScreens> createState() => _MainAppScreensState();
}

class _MainAppScreensState extends State<MainAppScreens> {
  int _currentIndex = 0;

  // 탭 변경 가능한 화면들 라우팅 리스트
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // 앱이 켜질 때 세팅한 카메라를 각 화면에 필요한 대로 넘겨줍니다.
    _screens = [
      TextScannerView(cameras: widget.cameras), // 기존 텍스트 스캐너
      const DocScannerView(), // (준비중) 문서 스캐너
      const ObjectDetectorView(), // (준비중) 사물 인식기
    ];
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.translate),
            label: '문자 번역',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.document_scanner),
            label: '문서 스캔',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.widgets),
            label: '사물 인식',
          ),
        ],
      ),
    );
  }
}
