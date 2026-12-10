import 'package:flutter/foundation.dart';

enum KoraFileKind { image, pdf, any }

enum KoraFileSource { camera, photoLibrary, files }

@immutable
class KoraFileRequest {
  const new({
    required this.source,
    this.kind = KoraFileKind.any,
    this.allowMultiple = false,
    this.maxBytes,
  });

  final KoraFileSource source;
  final KoraFileKind kind;
  final bool allowMultiple;
  final int? maxBytes;
}

@immutable
class KoraPickedFile {
  const new({required this.path, required this.name, required this.sizeBytes});

  final String path;
  final String name;
  final int sizeBytes;
}

sealed class KoraPickResult {
  const new();
}

final class KoraPicked extends KoraPickResult {
  const new(this.files);

  final List<KoraPickedFile> files;
}

final class KoraPickCancelled extends KoraPickResult {
  const new();
}

final class KoraPickDenied extends KoraPickResult {
  const new(this.source);

  final KoraFileSource source;
}

final class KoraPickTooLarge extends KoraPickResult {
  const new(this.file, this.maxBytes);

  final KoraPickedFile file;
  final int maxBytes;
}

abstract interface class KoraFilePicker {
  Future<KoraPickResult> pick(KoraFileRequest request);
}

class MemoryKoraFilePicker implements KoraFilePicker {
  new({this.files = const [], this.denied = const {}});

  List<KoraPickedFile> files;
  Set<KoraFileSource> denied;
  final List<KoraFileRequest> requests = [];

  @override
  Future<KoraPickResult> pick(KoraFileRequest request) async {
    requests.add(request);
    if (denied.contains(request.source)) return KoraPickDenied(request.source);
    if (files.isEmpty) return const KoraPickCancelled();
    final chosen = request.allowMultiple ? files : [files.first];
    final maxBytes = request.maxBytes;
    if (maxBytes != null) {
      for (final file in chosen) {
        if (file.sizeBytes > maxBytes) return KoraPickTooLarge(file, maxBytes);
      }
    }
    return KoraPicked(List.unmodifiable(chosen));
  }
}
