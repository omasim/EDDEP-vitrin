import 'dart:convert';

/// The file name (without extension) under which a recording of [text] is
/// looked up in `assets/audio/lila/`: an 8-digit hexadecimal FNV-1a hash of the
/// sentence. The same sentence always gets the same name, so a recording
/// keeps matching as long as the sentence is unchanged; when the words change
/// the recording no longer matches and the device voice speaks instead.
String voiceIdOf(String text) {
  int hash = 0x811c9dc5;
  for (final int byte in utf8.encode(text.trim())) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
