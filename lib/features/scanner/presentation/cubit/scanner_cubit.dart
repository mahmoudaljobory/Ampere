import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/gemini_service.dart';
import '../../domain/scan_result.dart';

sealed class ScannerState {
  const ScannerState();
}

class ScannerIdle extends ScannerState {
  const ScannerIdle();
}

class ScannerLoading extends ScannerState {
  const ScannerLoading(this.imagePath);
  final String imagePath;
}

class ScannerSuccess extends ScannerState {
  const ScannerSuccess(this.result, this.imagePath);
  final ScanResult result;
  final String imagePath;
}

class ScannerFailure extends ScannerState {
  const ScannerFailure(this.message);
  final String message;
}

class ScannerCubit extends Cubit<ScannerState> {
  ScannerCubit() : super(const ScannerIdle());

  final _picker = ImagePicker();
  final _service = GeminiScanService();

  bool get _cameraUnsupported =>
      !kIsWeb &&
      (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  Future<void> scan({bool fromGallery = false}) async {
    final useGallery = fromGallery || _cameraUnsupported;
    try {
      final XFile? shot = await _picker.pickImage(
        source: useGallery ? ImageSource.gallery : ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (shot == null) return;

      emit(ScannerLoading(shot.path));
      try {
        final bytes = await File(shot.path).readAsBytes();
        final result = await _service.analyzePlate(bytes);
        emit(ScannerSuccess(result, shot.path));
      } on ScanException catch (e) {
        emit(ScannerFailure(e.message));
      } catch (_) {
        emit(const ScannerFailure('حدث خطأ غير متوقع — حاول مجدداً'));
      }
    } catch (_) {
      emit(ScannerFailure(
        useGallery
            ? 'تعذّر فتح المعرض — تأكد من صلاحية الوصول للملفات'
            : 'الكاميرا غير متوفرة على هذا الجهاز — اختر صورة من المعرض',
      ));
    }
  }

  void reset() => emit(const ScannerIdle());
}
