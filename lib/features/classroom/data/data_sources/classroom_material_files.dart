import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/classroom.dart';

/// Only authenticated, app-private temporary content is handed to the OS.
final class ClassroomMaterialFiles {
  const ClassroomMaterialFiles();

  static Future<void> purge() async {
    final root = await getTemporaryDirectory();
    final directory = Directory('${root.path}/classroom_materials');
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  Future<void> open(
    Dio dio,
    ClassMaterial material,
    bool Function() isCurrent,
  ) async {
    const extensions = {
      'PDF': 'pdf',
      'DOCX': 'docx',
      'PPTX': 'pptx',
      'XLSX': 'xlsx',
      'MP4': 'mp4',
      'MP3': 'mp3',
    };
    final extension = extensions[material.fileType];
    if (extension == null) throw const MaterialViewerException();
    final root = await getTemporaryDirectory();
    if (!isCurrent()) throw const MaterialSessionException();
    final directory = await Directory(
      '${root.path}/classroom_materials',
    ).create(recursive: true);
    final unique = await directory.createTemp('material_');
    final file = File('${unique.path}/${material.id}.$extension');
    final cancel = CancelToken();
    try {
      await dio.download(
        '/api/v1/courses/${material.courseId}/materials/${material.id}/view',
        file.path,
        cancelToken: cancel,
        options: Options(followRedirects: false),
        onReceiveProgress: (received, total) {
          if (!isCurrent()) {
            cancel.cancel('Material transfer no longer allowed');
          }
        },
      );
      if (!isCurrent()) throw const MaterialSessionException();
      if (await file.length() == 0) {
        throw const FormatException('Empty material');
      }
      if (!isCurrent()) throw const MaterialSessionException();
      final result = await OpenFile.open(file.path);
      if (result.type != ResultType.done) throw const MaterialViewerException();
      // The viewer may read lazily; retain until session teardown/startup cleanup.
    } catch (_) {
      if (await unique.exists()) await unique.delete(recursive: true);
      rethrow;
    }
  }
}

final class MaterialViewerException implements Exception {
  const MaterialViewerException();
}

final class MaterialSessionException implements Exception {
  const MaterialSessionException();
}
