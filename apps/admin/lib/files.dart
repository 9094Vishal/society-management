import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opening and saving files. Behind a provider so tests can swap it out.
abstract interface class FileService {
  /// Bytes of the .xlsx the admin picked, or null if they cancelled.
  Future<Uint8List?> pickExcel();
  Future<void> save(String fileName, List<int> bytes);
}

class PlatformFileService implements FileService {
  @override
  Future<Uint8List?> pickExcel() async {
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['xlsx']);
    return file?.readAsBytes();
  }

  @override
  Future<void> save(String fileName, List<int> bytes) => FilePicker.saveFile(
        fileName: fileName,
        bytes: Uint8List.fromList(bytes),
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
}

final fileServiceProvider = Provider<FileService>((_) => PlatformFileService());
