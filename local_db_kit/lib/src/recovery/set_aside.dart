import 'dart:io';

import 'package:path/path.dart' as p;

// File moves that set an undecryptable database aside. Setting aside never
// deletes a database or side file; only the explicit [wipeDatabase] does.

/// Files holding pages of the same database. Left behind, they would be applied
/// to the replacement file.
const List<String> _sidecarSuffixes = ['-wal', '-shm', '-journal'];

/// Marker written (and flushed) before anything moves; holds only the name of
/// the target directory.
const String _pendingSuffix = '.quarantine-pending';

final RegExp _stampPattern = RegExp(r'^\.quarantine-\d{8}T\d{6}Z(?:-\d+)?$');

/// Moves [file] and its side files into a new
/// `<name>.quarantine-<UTC stamp>[-n]` directory beside it.
///
/// Crash-safe: the directory is claimed and recorded in a marker before the
/// first move, and [finishInterruptedSetAside] completes the rest. A failed
/// move throws [FileSystemException] and leaves the marker for that retry.
void setAside(File file) {
  final dir = _claimDir(file);
  _marker(file)
    ..createSync(exclusive: true)
    ..writeAsStringSync(p.basename(dir.path), flush: true);
  _moveInto(file, dir);
  _marker(file).deleteSync();
}

/// Finishes a [setAside] that was interrupted. Must run before [file] is probed
/// or opened, so a database is never opened without its WAL.
void finishInterruptedSetAside(File file) {
  final marker = _marker(file);
  if (!marker.existsSync()) return;
  final named = marker.readAsStringSync().trim();
  Directory dir;
  if (_isTargetName(file, named)) {
    dir = Directory(p.join(file.parent.path, named));
  } else {
    // Empty or garbled: the crash came before the name was flushed, so nothing
    // had moved yet.
    dir = _claimDir(file);
    marker.writeAsStringSync(p.basename(dir.path), flush: true);
  }
  // The main file moves last, so finding it there means the moves completed
  // and whatever is beside [file] now is newer.
  if (!File(p.join(dir.path, p.basename(file.path))).existsSync()) {
    _moveInto(file, dir);
  }
  marker.deleteSync();
}

/// Number of files held in the set-aside directories of [file].
int setAsideFileCount(File file) => _setAsideDirs(
  file,
).fold(0, (sum, dir) => sum + dir.listSync().whereType<File>().length);

Iterable<Directory> _setAsideDirs(File file) {
  if (!file.parent.existsSync()) return const [];
  return file.parent.listSync().whereType<Directory>().where(
    (dir) => _isTargetName(file, p.basename(dir.path)),
  );
}

/// Deletes [file], its side files, the pending marker and every set-aside copy
/// of it. For an explicit wipe only, never for recovery.
void wipeDatabase(File file) {
  // The marker goes first, so an interrupted wipe cannot make the next open
  // move what is left into a new copy.
  for (final target in [
    _marker(file),
    for (final suffix in _sidecarSuffixes) File('${file.path}$suffix'),
    file,
  ]) {
    if (target.existsSync()) target.deleteSync();
  }
  for (final dir in _setAsideDirs(file)) {
    dir.deleteSync(recursive: true);
  }
}

File _marker(File file) => File('${file.path}$_pendingSuffix');

bool _isTargetName(File file, String name) {
  final base = p.basename(file.path);
  return name == p.basename(name) &&
      name.startsWith(base) &&
      _stampPattern.hasMatch(name.substring(base.length));
}

/// Creates a new, empty target directory, skipping any name already taken.
Directory _claimDir(File file) {
  final now = DateTime.now().toUtc();
  String two(int value) => value.toString().padLeft(2, '0');
  final stamp =
      '${now.year.toString().padLeft(4, '0')}'
      '${two(now.month)}${two(now.day)}T${two(now.hour)}'
      '${two(now.minute)}${two(now.second)}Z';
  for (var n = 0; ; n++) {
    final path = '${file.path}.quarantine-$stamp${n == 0 ? '' : '-$n'}';
    if (FileSystemEntity.typeSync(path) != FileSystemEntityType.notFound) {
      continue;
    }
    return Directory(path)..createSync();
  }
}

/// Moves whatever is still beside [file] into [dir], side files first and the
/// main file last. Safe to repeat.
void _moveInto(File file, Directory dir) {
  dir.createSync();
  for (final source in [
    for (final suffix in _sidecarSuffixes) File('${file.path}$suffix'),
    file,
  ]) {
    if (source.existsSync()) {
      source.renameSync(p.join(dir.path, p.basename(source.path)));
    }
  }
}
