import 'package:flutter/foundation.dart';

enum BrickFileKind { image, pdf, any }

enum BrickFileSource { camera, photoLibrary, files }

@immutable
class BrickFileRequest {
  const new({
    required this.source,
    this.kind = BrickFileKind.any,
    this.allowMultiple = false,
    this.maxBytes,
  });

  final BrickFileSource source;
  final BrickFileKind kind;
  final bool allowMultiple;
  final int? maxBytes;
}

@immutable
class BrickPickedFile {
  const new({required this.path, required this.name, required this.sizeBytes});

  final String path;
  final String name;
  final int sizeBytes;
}

sealed class BrickPickResult {
  const new();
}

final class BrickPicked extends BrickPickResult {
  const new(this.files);

  final List<BrickPickedFile> files;
}

final class BrickPickCancelled extends BrickPickResult {
  const new();
}

final class BrickPickDenied extends BrickPickResult {
  const new(this.source);

  final BrickFileSource source;
}

final class BrickPickTooLarge extends BrickPickResult {
  const new(this.file, this.maxBytes);

  final BrickPickedFile file;
  final int maxBytes;
}

abstract interface class BrickFilePicker {
  Future<BrickPickResult> pick(BrickFileRequest request);
}

class MemoryBrickFilePicker implements BrickFilePicker {
  new({this.files = const [], this.denied = const {}});

  List<BrickPickedFile> files;
  Set<BrickFileSource> denied;
  final List<BrickFileRequest> requests = [];

  @override
  Future<BrickPickResult> pick(BrickFileRequest request) async {
    requests.add(request);
    if (denied.contains(request.source)) return BrickPickDenied(request.source);
    if (files.isEmpty) return const BrickPickCancelled();
    final chosen = request.allowMultiple ? files : [files.first];
    final maxBytes = request.maxBytes;
    if (maxBytes != null) {
      for (final file in chosen) {
        if (file.sizeBytes > maxBytes) return BrickPickTooLarge(file, maxBytes);
      }
    }
    return BrickPicked(List.unmodifiable(chosen));
  }
}
