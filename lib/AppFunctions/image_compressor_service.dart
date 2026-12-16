import 'dart:typed_data';
import 'package:image/image.dart' as img;

class CompressedImageResult {
  final Uint8List bytes;
  final String mimeType;
  final String formatExtension;
  final int sizeInBytes;

  const CompressedImageResult({
    required this.bytes,
    required this.mimeType,
    required this.formatExtension,
    required this.sizeInBytes,
  });

  String get formattedSize {
    if (sizeInBytes < 1024) {
      return '$sizeInBytes B';
    } else if (sizeInBytes < 1024 * 1024) {
      return '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}

class ImageCompressorService {
  ImageCompressorService._();

  static const int maxTargetSizeBytes = 200 * 1024;

  static CompressedImageResult compressImage(
    Uint8List rawBytes, {
    bool preserveTransparency = false,
    int maxDimension = 1024,
  }) {
    img.Image? decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      return CompressedImageResult(
        bytes: rawBytes,
        mimeType: preserveTransparency ? 'image/png' : 'image/jpeg',
        formatExtension: preserveTransparency ? 'png' : 'jpg',
        sizeInBytes: rawBytes.lengthInBytes,
      );
    }

    if (decoded.width > maxDimension || decoded.height > maxDimension) {
      decoded = img.copyResize(
        decoded,
        width: decoded.width >= decoded.height ? maxDimension : null,
        height: decoded.height > decoded.width ? maxDimension : null,
        interpolation: img.Interpolation.average,
      );
    }

    Uint8List outputBytes;
    String mimeType;
    String extension;

    if (preserveTransparency) {
      mimeType = 'image/png';
      extension = 'png';
      const int currentLevel = 6;
      img.Image currentImg = decoded;

      outputBytes = Uint8List.fromList(img.encodePng(currentImg, level: currentLevel));

      while (outputBytes.lengthInBytes > maxTargetSizeBytes && currentImg.width > 200) {
        final newWidth = (currentImg.width * 0.8).toInt();
        final newHeight = (currentImg.height * 0.8).toInt();
        currentImg = img.copyResize(
          currentImg,
          width: newWidth,
          height: newHeight,
          interpolation: img.Interpolation.average,
        );
        outputBytes = Uint8List.fromList(img.encodePng(currentImg, level: 9));
      }
    } else {
      mimeType = 'image/jpeg';
      extension = 'jpg';
      int quality = 85;
      img.Image currentImg = decoded;

      outputBytes = Uint8List.fromList(img.encodeJpg(currentImg, quality: quality));

      while (outputBytes.lengthInBytes > maxTargetSizeBytes && quality > 20) {
        quality -= 15;
        outputBytes = Uint8List.fromList(img.encodeJpg(currentImg, quality: quality));
      }

      while (outputBytes.lengthInBytes > maxTargetSizeBytes && currentImg.width > 200) {
        final newWidth = (currentImg.width * 0.75).toInt();
        final newHeight = (currentImg.height * 0.75).toInt();
        currentImg = img.copyResize(
          currentImg,
          width: newWidth,
          height: newHeight,
          interpolation: img.Interpolation.average,
        );
        outputBytes = Uint8List.fromList(img.encodeJpg(currentImg, quality: 70));
      }
    }

    return CompressedImageResult(
      bytes: outputBytes,
      mimeType: mimeType,
      formatExtension: extension,
      sizeInBytes: outputBytes.lengthInBytes,
    );
  }
}
