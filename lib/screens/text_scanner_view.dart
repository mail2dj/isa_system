import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class TextScannerView extends StatefulWidget {
  final List<CameraDescription> cameras;
  const TextScannerView({super.key, required this.cameras});

  @override
  TextScannerViewState createState() => TextScannerViewState();
}

class TextScannerViewState extends State<TextScannerView> {
  late CameraController _controller;

  String _originalText = "종이를 비추고 스캔하기 버튼을 눌러주세요!";
  String _translatedText = "";
  bool _isProcessing = false;

  // 선택 가능한 언어 목록 (영어 추가)
  final Map<String, TextRecognitionScript> _supportedLanguages = {
    '영어': TextRecognitionScript.latin,
    '일본어': TextRecognitionScript.japanese,
    '중국어': TextRecognitionScript.chinese,
  };

  String _selectedLanguage = '영어';
  late TextRecognizer _textRecognizer;

  @override
  void initState() {
    super.initState();
    _initRecognizer();
    _controller = CameraController(widget.cameras[0], ResolutionPreset.high);
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  void _initRecognizer() {
    _textRecognizer =
        TextRecognizer(script: _supportedLanguages[_selectedLanguage]!);
  }

  void _onLanguageChanged(String? newValue) {
    if (newValue != null && newValue != _selectedLanguage) {
      setState(() {
        _selectedLanguage = newValue;
      });
      _textRecognizer.close(); // 기존 리코그나이저 종료
      _initRecognizer(); // 새 언어로 다시 초기화
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _takeAndScan() async {
    if (!_controller.value.isInitialized ||
        _controller.value.isTakingPicture ||
        _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _originalText = "인식 중...";
      _translatedText = "";
    });

    try {
      final image = await _controller.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);

      // 1. 선택된 언어로 텍스트 인식
      final recognizedText = await _textRecognizer.processImage(inputImage);

      // 📝 문장 다듬기: 엔터를 없애고, 쓸데없는 공백 제거
      String extractedText = recognizedText.text.replaceAll('\n', ' ');
      extractedText = extractedText.replaceAll(RegExp(r'\s+'), ' ').trim();

      if (extractedText.isEmpty) {
        setState(() {
          _originalText = "글자를 찾지 못했습니다.";
          _isProcessing = false;
        });
        return;
      }

      // 2. 번역 진행
      setState(() {
        _originalText = extractedText;
        _translatedText = "번역 중...";
      });

      TranslateLanguage sourceLang = TranslateLanguage.english;
      if (_selectedLanguage == '일본어') {
        sourceLang = TranslateLanguage.japanese;
      } else if (_selectedLanguage == '중국어') {
        sourceLang = TranslateLanguage.chinese;
      }

      final translator = OnDeviceTranslator(
        sourceLanguage: sourceLang,
        targetLanguage: TranslateLanguage.korean,
      );

      String translatedResult = await translator.translateText(extractedText);
      translator.close();

      setState(() {
        _originalText = extractedText;
        _translatedText = translatedResult;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _originalText = "에러 발생: $e";
        _translatedText = "";
        _isProcessing = false;
      });
    }
  }

  // 📋 복사 기능
  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text)).then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("클립보드에 복사되었습니다!"), duration: Duration(seconds: 2)),
        );
      }
    });
  }

  // 📤 공유 기능
  void _shareText(String title, String text) {
    Share.share(text, subject: title);
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // 결과 텍스트가 의미있는 내용인지 확인
    bool isResultValid = _originalText != "종이를 비추고 스캔하기 버튼을 눌러주세요!" &&
        _originalText != "인식 중..." &&
        _originalText != "글자를 찾지 못했습니다." &&
        !_originalText.startsWith("에러 발생:");

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("문서 번역 스캐너",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
        elevation: 0,
        actions: [
          // 앱바 우측 수동 언어 선택 드롭다운 박스 (영어/일본/중국어)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedLanguage,
                dropdownColor: Colors.blueAccent,
                icon: const Icon(Icons.language, color: Colors.white),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                onChanged: _onLanguageChanged,
                items: _supportedLanguages.keys
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Center(child: CameraPreview(_controller)),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              width: double.infinity,
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("📄 원문",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueAccent)),
                            if (isResultValid)
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.copy,
                                        size: 20, color: Colors.grey),
                                    onPressed: () =>
                                        _copyToClipboard(_originalText),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    icon: const Icon(Icons.share,
                                        size: 20, color: Colors.grey),
                                    onPressed: () =>
                                        _shareText("원본 텍스트", _originalText),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              )
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _originalText,
                          style: const TextStyle(
                              fontSize: 16, height: 1.5, color: Colors.black87),
                        ),
                        if (_translatedText.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Divider(),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("🇰🇷 번역 (한국어)",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green)),
                              if (_translatedText != "번역 중...")
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.copy,
                                          size: 20, color: Colors.grey),
                                      onPressed: () =>
                                          _copyToClipboard(_translatedText),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    const SizedBox(width: 12),
                                    IconButton(
                                      icon: const Icon(Icons.share,
                                          size: 20, color: Colors.grey),
                                      onPressed: () =>
                                          _shareText("번역 텍스트", _translatedText),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                )
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _translatedText,
                            style: const TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: Colors.black87),
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: SizedBox(
        width: 150,
        height: 50,
        child: FloatingActionButton.extended(
          onPressed: _isProcessing ? null : _takeAndScan,
          backgroundColor: _isProcessing ? Colors.grey : Colors.blueAccent,
          icon: _isProcessing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.camera_alt),
          label: Text(_isProcessing ? "처리 중..." : "스캔하기",
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          elevation: 4,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
