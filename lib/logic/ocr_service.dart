import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// OCRで使う文字体系。メニューの言語に合わせて選ぶ。
enum OcrScript { latin, japanese, chinese, korean }

extension OcrScriptX on OcrScript {
  String get label {
    switch (this) {
      case OcrScript.latin:
        return '英・欧文 (ABC)';
      case OcrScript.japanese:
        return '日本語';
      case OcrScript.chinese:
        return '中国語';
      case OcrScript.korean:
        return '韓国語';
    }
  }

  TextRecognitionScript get _script {
    switch (this) {
      case OcrScript.latin:
        return TextRecognitionScript.latin;
      case OcrScript.japanese:
        return TextRecognitionScript.japanese;
      case OcrScript.chinese:
        return TextRecognitionScript.chinese;
      case OcrScript.korean:
        return TextRecognitionScript.korean;
    }
  }
}

/// 端末内（オフライン）でOCRを行うラッパー。ML Kit を使用。
class OcrService {
  /// [imagePath] の画像から [script] でテキストを抽出して返す。
  static Future<String> recognize(String imagePath, OcrScript script) async {
    final recognizer = TextRecognizer(script: script._script);
    try {
      final input = InputImage.fromFilePath(imagePath);
      final result = await recognizer.processImage(input);
      return result.text;
    } finally {
      await recognizer.close();
    }
  }
}
