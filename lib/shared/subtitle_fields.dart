/// The separator placed between subtitle fields.
const String subtitleFieldSeparator = ' · ';

/// Builds a one-line subtitle from optional fields (MI-PRODUCT-06).
///
/// Each field is trimmed, and any separator dots at its edges are removed
/// (some translated copy carries a leading "· " from an older layout). Empty
/// fields are dropped, and [subtitleFieldSeparator] appears only *between*
/// the fields that remain. Returns an empty string when nothing remains.
String joinSubtitleFields(Iterable<String?> fields) => fields
    .map((f) => (f ?? '').replaceAll(_edgeSeparators, ''))
    .where((f) => f.isNotEmpty)
    .join(subtitleFieldSeparator);

final RegExp _edgeSeparators = RegExp(r'^[\s·•]+|[\s·•]+$');
