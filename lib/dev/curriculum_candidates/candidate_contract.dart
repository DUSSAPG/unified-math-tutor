// MI-CURR-04: strict JSON reading and the bounded schema evaluator for the
// MI-CURR-03 development candidate package.
//
// A Dart port of the rules in the WSL lab's mi_curriculum/contract_validation.py
// (export commit 49198a1). Nothing here repairs, coerces or defaults a value:
// every problem is a [CandidateContractError]. The schema evaluator implements
// only the keywords the shipped schema uses and refuses any other construct;
// it is not a general JSON Schema implementation.
import 'dart:convert';
import 'dart:typed_data';

/// Resource limits, matching the Python reference validator.
const int candidateMaxBytes = 8 * 1024 * 1024;
const int candidateMaxDepth = 64;
const int candidateMaxNodes = 200000;

/// Largest integer accepted. Every bound in the schema is far below this, and
/// it keeps values exact on every Dart platform.
const int _maxSafeInteger = 9007199254740991;

/// A refusal. [code] is stable and is what tests and the viewer report.
class CandidateContractError implements Exception {
  const CandidateContractError(this.code, [this.path = r'$', this.detail = '']);

  final String code;
  final String path;
  final String detail;

  @override
  String toString() => '$code at $path${detail.isEmpty ? '' : ': $detail'}';
}

Never _fail(String code, [String path = r'$', String detail = '']) =>
    throw CandidateContractError(code, path, detail);

/// Decodes [bytes] as one strict JSON document.
///
/// Refuses: empty or oversized input, a byte-order mark, invalid UTF-8,
/// unpaired escaped surrogates, control characters in strings, duplicate
/// object keys, fractional/exponent/non-finite numbers, oversized integers,
/// excessive depth or node count, and trailing data.
Object? decodeStrictJson(Uint8List bytes) {
  if (bytes.isEmpty || bytes.length > candidateMaxBytes) {
    _fail('resource_limit', r'$', 'empty or oversized input');
  }
  if (bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF) {
    _fail('parse', r'$', 'byte-order mark');
  }
  final String text;
  try {
    text = const Utf8Decoder(allowMalformed: false).convert(bytes);
  } on FormatException {
    _fail('parse', r'$', 'invalid UTF-8');
  }
  return _StrictJsonReader(text).readDocument();
}

class _StrictJsonReader {
  _StrictJsonReader(this.s);

  final String s;
  int i = 0;
  int nodes = 0;

  Object? readDocument() {
    _ws();
    final v = _value(0);
    _ws();
    if (i != s.length) _fail('parse', r'$', 'trailing data');
    return v;
  }

  void _ws() {
    while (i < s.length) {
      final c = s.codeUnitAt(i);
      if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D) {
        i++;
      } else {
        break;
      }
    }
  }

  Never _truncated() => _fail('parse', r'$', 'malformed or truncated JSON');

  Object? _value(int depth) {
    if (depth > candidateMaxDepth || ++nodes > candidateMaxNodes) {
      _fail('resource_limit', r'$', 'depth or node limit');
    }
    if (i >= s.length) _truncated();
    final c = s.codeUnitAt(i);
    switch (c) {
      case 0x7B: // {
        return _object(depth);
      case 0x5B: // [
        return _array(depth);
      case 0x22: // "
        return _string();
      case 0x74: // t
        return _literal('true', true);
      case 0x66: // f
        return _literal('false', false);
      case 0x6E: // n
        return _literal('null', null);
      default:
        if (c == 0x2D || (c >= 0x30 && c <= 0x39)) return _integer();
        _truncated();
    }
  }

  Object? _literal(String word, Object? value) {
    if (!s.startsWith(word, i)) _truncated();
    i += word.length;
    return value;
  }

  Map<String, Object?> _object(int depth) {
    i++; // {
    final out = <String, Object?>{}; // insertion-ordered
    _ws();
    if (i < s.length && s.codeUnitAt(i) == 0x7D) {
      i++;
      return out;
    }
    while (true) {
      _ws();
      if (i >= s.length || s.codeUnitAt(i) != 0x22) _truncated();
      final key = _string();
      if (out.containsKey(key)) {
        _fail('parse', r'$', 'duplicate object key');
      }
      _ws();
      if (i >= s.length || s.codeUnitAt(i) != 0x3A) _truncated();
      i++;
      _ws();
      out[key] = _value(depth + 1);
      _ws();
      if (i >= s.length) _truncated();
      final c = s.codeUnitAt(i++);
      if (c == 0x7D) return out;
      if (c != 0x2C) _truncated();
    }
  }

  List<Object?> _array(int depth) {
    i++; // [
    final out = <Object?>[];
    _ws();
    if (i < s.length && s.codeUnitAt(i) == 0x5D) {
      i++;
      return out;
    }
    while (true) {
      _ws();
      out.add(_value(depth + 1));
      _ws();
      if (i >= s.length) _truncated();
      final c = s.codeUnitAt(i++);
      if (c == 0x5D) return out;
      if (c != 0x2C) _truncated();
    }
  }

  String _string() {
    i++; // opening quote
    final b = StringBuffer();
    while (true) {
      if (i >= s.length) _truncated();
      final c = s.codeUnitAt(i++);
      if (c == 0x22) return b.toString();
      if (c < 0x20) _fail('parse', r'$', 'control character in string');
      if (c != 0x5C) {
        b.writeCharCode(c);
        continue;
      }
      if (i >= s.length) _truncated();
      final e = s.codeUnitAt(i++);
      switch (e) {
        case 0x22:
          b.writeCharCode(0x22);
        case 0x5C:
          b.writeCharCode(0x5C);
        case 0x2F:
          b.writeCharCode(0x2F);
        case 0x62:
          b.writeCharCode(0x08);
        case 0x66:
          b.writeCharCode(0x0C);
        case 0x6E:
          b.writeCharCode(0x0A);
        case 0x72:
          b.writeCharCode(0x0D);
        case 0x74:
          b.writeCharCode(0x09);
        case 0x75:
          final u = _hex4();
          if (u >= 0xD800 && u <= 0xDBFF) {
            // A high surrogate must be followed by an escaped low surrogate.
            if (i + 6 > s.length ||
                s.codeUnitAt(i) != 0x5C ||
                s.codeUnitAt(i + 1) != 0x75) {
              _fail('parse', r'$', 'unpaired surrogate escape');
            }
            i += 2;
            final lo = _hex4();
            if (lo < 0xDC00 || lo > 0xDFFF) {
              _fail('parse', r'$', 'unpaired surrogate escape');
            }
            b.writeCharCode(u);
            b.writeCharCode(lo);
          } else if (u >= 0xDC00 && u <= 0xDFFF) {
            _fail('parse', r'$', 'unpaired surrogate escape');
          } else {
            b.writeCharCode(u);
          }
        default:
          _fail('parse', r'$', 'invalid escape');
      }
    }
  }

  int _hex4() {
    if (i + 4 > s.length) _truncated();
    final v = int.tryParse(s.substring(i, i + 4), radix: 16);
    if (v == null || s.substring(i, i + 4).contains(RegExp('[^0-9a-fA-F]'))) {
      _fail('parse', r'$', 'invalid unicode escape');
    }
    i += 4;
    return v;
  }

  int _integer() {
    final start = i;
    if (s.codeUnitAt(i) == 0x2D) i++;
    if (i >= s.length) _truncated();
    final first = s.codeUnitAt(i);
    if (first == 0x30) {
      i++;
    } else if (first >= 0x31 && first <= 0x39) {
      while (i < s.length) {
        final c = s.codeUnitAt(i);
        if (c < 0x30 || c > 0x39) break;
        i++;
      }
    } else {
      _truncated();
    }
    if (i < s.length) {
      final c = s.codeUnitAt(i);
      if (c == 0x2E || c == 0x65 || c == 0x45) {
        _fail('parse', r'$', 'non-integer JSON number');
      }
      if (c >= 0x30 && c <= 0x39) _fail('parse', r'$', 'leading zero');
    }
    final text = s.substring(start, i);
    if (text.length > 100) {
      _fail('resource_limit', r'$', 'integer encoding too long');
    }
    final big = BigInt.parse(text);
    if (big.abs() > BigInt.from(_maxSafeInteger)) {
      _fail('resource_limit', r'$', 'integer out of range');
    }
    return big.toInt();
  }
}

/// The closed, bounded schema subset used by `contract.schema.json`.
class CandidateSchema {
  /// Builds an evaluator after checking the schema uses only supported,
  /// closed constructs. Throws `schema_definition` otherwise.
  CandidateSchema(Object? schema) : _root = _asSchemaMap(schema) {
    _inspect(_root);
    final defs = _root[r'$defs'];
    _defs = defs is Map<String, Object?> ? defs : const {};
  }

  static const Set<String> supportedKeywords = {
    r'$schema', r'$id', r'$defs', r'$ref', 'title', 'type', 'const', 'enum', //
    'oneOf', 'anyOf', 'properties', 'required', 'additionalProperties', //
    'items', 'minItems', 'maxItems', 'minLength', 'maxLength', 'pattern', //
    'minimum', 'maximum',
  };

  final Map<String, Object?> _root;
  late final Map<String, Object?> _defs;
  final Map<String, RegExp> _patterns = {};

  static Map<String, Object?> _asSchemaMap(Object? node) {
    if (node is! Map<String, Object?>) {
      _fail('schema_definition', r'$', 'schema node is not an object');
    }
    return node;
  }

  static void _inspect(Object? raw) {
    final node = _asSchemaMap(raw);
    for (final k in node.keys) {
      if (!supportedKeywords.contains(k)) {
        _fail('schema_definition', r'$', 'unsupported schema construct "$k"');
      }
    }
    for (final k in const ['properties', r'$defs']) {
      final m = node[k];
      if (m == null) continue;
      if (m is! Map<String, Object?>) _fail('schema_definition');
      m.values.forEach(_inspect);
    }
    for (final k in const ['oneOf', 'anyOf']) {
      final l = node[k];
      if (l == null) continue;
      if (l is! List) _fail('schema_definition');
      l.forEach(_inspect);
    }
    if (node.containsKey('items')) _inspect(node['items']);
    if (node['type'] == 'object' && node['additionalProperties'] != false) {
      _fail('schema_definition', r'$', 'open object');
    }
  }

  /// Validates [value]; throws [CandidateContractError] with code `schema`
  /// (or `schema_definition` for a bad reference).
  void validate(Object? value) => _visit(value, _root, r'$');

  static bool _sameType(Object? a, Object? b) {
    if (a == null || b == null) return a == null && b == null;
    if (a is bool || b is bool) return a is bool && b is bool;
    if (a is int || b is int) return a is int && b is int;
    if (a is String || b is String) return a is String && b is String;
    if (a is List || b is List) return a is List && b is List;
    if (a is Map || b is Map) return a is Map && b is Map;
    return false;
  }

  /// Type-strict deep equality (a bool never equals an int).
  static bool jsonEquals(Object? a, Object? b) {
    if (!_sameType(a, b)) return false;
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var k = 0; k < a.length; k++) {
        if (!jsonEquals(a[k], b[k])) return false;
      }
      return true;
    }
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final e in a.entries) {
        if (!b.containsKey(e.key) || !jsonEquals(e.value, b[e.key])) {
          return false;
        }
      }
      return true;
    }
    return a == b;
  }

  static bool _isType(Object? x, Object? type) => switch (type) {
        'object' => x is Map,
        'array' => x is List,
        'string' => x is String,
        'integer' => x is int,
        'boolean' => x is bool,
        'null' => x == null,
        _ => false,
      };

  void _visit(Object? x, Map<String, Object?> s, String path) {
    final ref = s[r'$ref'];
    if (ref != null) {
      const prefix = r'#/$defs/';
      if (ref is! String ||
          !ref.startsWith(prefix) ||
          !_defs.containsKey(ref.substring(prefix.length))) {
        _fail('schema_definition', path, 'unresolvable reference');
      }
      return _visit(
          x, _defs[ref.substring(prefix.length)] as Map<String, Object?>, path);
    }
    if (s.containsKey('const') && !jsonEquals(x, s['const'])) {
      _fail('schema', path, 'constant mismatch');
    }
    if (s.containsKey('type') && !_isType(x, s['type'])) {
      _fail('schema', path, 'wrong value type');
    }
    final en = s['enum'];
    if (en is List && !en.any((e) => jsonEquals(x, e))) {
      _fail('schema', path, 'unsupported enum');
    }
    for (final key in const ['oneOf', 'anyOf']) {
      final alts = s[key];
      if (alts is! List) continue;
      var matches = 0;
      for (final raw in alts) {
        final alt = raw as Map<String, Object?>;
        // Closed object alternatives are dispatched by exact key set, as in
        // the reference validator.
        if (x is Map && alt['type'] == 'object') {
          final props = alt['properties'] as Map<String, Object?>;
          final required = (alt['required'] as List).cast<String>();
          if (x.keys.any((k) => !props.containsKey(k)) ||
              !required.every(x.containsKey)) {
            continue;
          }
          final kind = props['kind'];
          if (kind is Map && kind.containsKey('const') &&
              !jsonEquals(x['kind'], kind['const'])) {
            continue;
          }
        }
        try {
          _visit(x, alt, path);
          matches++;
        } on CandidateContractError catch (e) {
          if (e.code != 'schema') rethrow;
        }
      }
      if (matches == 0 || (key == 'oneOf' && matches != 1)) {
        _fail('schema', path, 'no unique supported alternative');
      }
    }
    final type = s['type'];
    if (x is Map && type == 'object') {
      final props = s['properties'] as Map<String, Object?>? ?? const {};
      final required = (s['required'] as List?)?.cast<String>() ?? const [];
      for (final k in x.keys) {
        if (!props.containsKey(k)) {
          _fail('schema', '$path.$k', 'unsupported field');
        }
      }
      for (final k in required) {
        if (!x.containsKey(k)) {
          _fail('schema', '$path.$k', 'missing required field');
        }
      }
      for (final e in x.entries) {
        _visit(e.value, props[e.key] as Map<String, Object?>,
            '$path.${e.key}');
      }
    } else if (x is List && type == 'array') {
      final min = s['minItems'] as int? ?? 0;
      final max = s['maxItems'] as int? ?? candidateMaxNodes;
      if (x.length < min || x.length > max) {
        _fail('schema', path, 'array length');
      }
      final items = s['items'] as Map<String, Object?>;
      for (var k = 0; k < x.length; k++) {
        _visit(x[k], items, '$path[$k]');
      }
    } else if (x is String && type == 'string') {
      // Lengths count Unicode scalars, as Python's len() does.
      final n = x.runes.length;
      final min = s['minLength'] as int? ?? 0;
      final max = s['maxLength'] as int? ?? candidateMaxBytes;
      if (n < min || n > max) _fail('schema', path, 'string length');
      final p = s['pattern'];
      if (p is String) {
        final re = _patterns.putIfAbsent(p, () => RegExp(p));
        if (!re.hasMatch(x)) _fail('schema', path, 'invalid string format');
      }
    } else if (x is int && type == 'integer') {
      final min = s['minimum'] as int?;
      final max = s['maximum'] as int?;
      if ((min != null && x < min) || (max != null && x > max)) {
        _fail('schema', path, 'integer range');
      }
    }
  }
}
