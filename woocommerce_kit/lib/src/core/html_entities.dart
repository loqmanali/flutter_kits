// ponytail: the entities WordPress produces in names and messages, plus every
// numeric one. A full HTML5 table would need a dependency.
const _named = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
  'ndash': '–',
  'mdash': '—',
  'lsquo': '‘',
  'rsquo': '’',
  'ldquo': '“',
  'rdquo': '”',
  'hellip': '…',
  'times': '×',
  'copy': '©',
  'reg': '®',
  'trade': '™',
};

final _entity = RegExp(r'&(#x[0-9a-fA-F]{1,6}|#[0-9]{1,7}|[a-zA-Z]+);');

/// Decodes HTML entities once. Unknown ones are left as they are.
String unescapeHtml(String input) => input.replaceAllMapped(_entity, (match) {
  final name = match[1]!;
  if (!name.startsWith('#')) return _named[name] ?? match[0]!;
  final hex = name.startsWith('#x');
  final code = int.parse(name.substring(hex ? 2 : 1), radix: hex ? 16 : 10);
  return code <= 0x10ffff ? String.fromCharCode(code) : match[0]!;
});
