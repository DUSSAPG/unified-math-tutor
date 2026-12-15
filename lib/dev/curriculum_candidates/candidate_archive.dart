// MI-CURR-04: strict reader for the deterministic MI-CURR-03 candidate ZIP.
//
// The package is written with stored (uncompressed) entries, sorted names and
// fixed metadata, so this reader accepts only that form. It refuses
// compression, encryption, data descriptors, ZIP64, archive or entry
// comments, extra fields, nested or traversal names, duplicate names, gaps or
// overlaps between entries, and CRC or size mismatches. Nothing is extracted
// to the filesystem.
import 'dart:convert';
import 'dart:typed_data';

import 'candidate_contract.dart';

const int _localSig = 0x04034b50;
const int _centralSig = 0x02014b50;
const int _endSig = 0x06054b50;
const int _maxEntries = 16;

/// Reads every entry of a stored-only ZIP into memory, in archive order.
Map<String, Uint8List> readStoredZip(Uint8List zip) {
  Never bad(String detail) =>
      throw CandidateContractError('archive', r'$', detail);

  final data = ByteData.sublistView(zip);
  int u16(int o) {
    if (o < 0 || o + 2 > zip.length) bad('truncated archive');
    return data.getUint16(o, Endian.little);
  }

  int u32(int o) {
    if (o < 0 || o + 4 > zip.length) bad('truncated archive');
    return data.getUint32(o, Endian.little);
  }

  // End of central directory: fixed 22 bytes, no archive comment allowed.
  if (zip.length < 22) bad('truncated archive');
  final eocd = zip.length - 22;
  if (u32(eocd) != _endSig) bad('missing end record or archive comment');
  if (u16(eocd + 4) != 0 || u16(eocd + 6) != 0) bad('multi-disk archive');
  final onDisk = u16(eocd + 8);
  final total = u16(eocd + 10);
  final cdSize = u32(eocd + 12);
  final cdOffset = u32(eocd + 16);
  if (u16(eocd + 20) != 0) bad('archive comment');
  if (onDisk != total || total == 0 || total > _maxEntries) {
    bad('unsupported entry count');
  }
  if (cdOffset == 0xFFFFFFFF || cdSize == 0xFFFFFFFF) bad('ZIP64');
  if (cdOffset + cdSize != eocd) bad('central directory bounds');

  final out = <String, Uint8List>{}; // insertion-ordered
  var cursor = cdOffset;
  var expectedLocal = 0; // entries must tile [0, cdOffset) with no gaps.
  for (var n = 0; n < total; n++) {
    if (u32(cursor) != _centralSig) bad('central header');
    final flags = u16(cursor + 8);
    final method = u16(cursor + 10);
    final crc = u32(cursor + 16);
    final compSize = u32(cursor + 20);
    final size = u32(cursor + 24);
    final nameLen = u16(cursor + 28);
    final extraLen = u16(cursor + 30);
    final commentLen = u16(cursor + 32);
    final disk = u16(cursor + 34);
    final localOffset = u32(cursor + 42);
    if (flags != 0) bad('encryption, data descriptor or flags set');
    if (method != 0) bad('unsupported compression');
    if (compSize != size || size == 0xFFFFFFFF) bad('size mismatch or ZIP64');
    if (extraLen != 0 || commentLen != 0 || disk != 0) {
      bad('extra field, entry comment or disk number');
    }
    if (cursor + 46 + nameLen > eocd) bad('truncated central directory');
    final nameBytes = zip.sublist(cursor + 46, cursor + 46 + nameLen);
    final name = _safeName(nameBytes) ?? bad('unsafe entry name');
    if (out.containsKey(name)) bad('duplicate entry name');
    cursor += 46 + nameLen;

    if (localOffset != expectedLocal) bad('gap or overlap between entries');
    if (u32(localOffset) != _localSig) bad('local header');
    if (u16(localOffset + 6) != flags ||
        u16(localOffset + 8) != method ||
        u32(localOffset + 14) != crc ||
        u32(localOffset + 18) != compSize ||
        u32(localOffset + 22) != size ||
        u16(localOffset + 26) != nameLen ||
        u16(localOffset + 28) != 0) {
      bad('local header disagrees with central directory');
    }
    final localName = localOffset + 30;
    for (var k = 0; k < nameLen; k++) {
      if (localName + k >= zip.length || zip[localName + k] != nameBytes[k]) {
        bad('local name disagrees with central directory');
      }
    }
    final start = localName + nameLen;
    final end = start + size;
    if (end > cdOffset) bad('entry data overruns central directory');
    final body = Uint8List.sublistView(zip, start, end);
    if (crc32(body) != crc) bad('CRC mismatch');
    out[name] = Uint8List.fromList(body);
    expectedLocal = end;
  }
  if (cursor != eocd) bad('central directory size');
  if (expectedLocal != cdOffset) bad('unlisted data before central directory');
  return out;
}

/// Plain ASCII file name with no directory, traversal or hidden component.
String? _safeName(Uint8List bytes) {
  if (bytes.isEmpty || bytes.length > 128) return null;
  for (final b in bytes) {
    final ok = (b >= 0x30 && b <= 0x39) ||
        (b >= 0x41 && b <= 0x5A) ||
        (b >= 0x61 && b <= 0x7A) ||
        b == 0x2E ||
        b == 0x2D ||
        b == 0x5F;
    if (!ok) return null;
  }
  final name = ascii.decode(bytes);
  if (name.startsWith('.') || name.contains('..')) return null;
  return name;
}

final Uint32List _crcTable = () {
  final t = Uint32List(256);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    t[n] = c;
  }
  return t;
}();

/// CRC-32 (IEEE 802.3), as used by ZIP.
int crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}
