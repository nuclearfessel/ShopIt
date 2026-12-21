/// Parsed Using Shopped guide, from the same `docs/usage.md` the site uses.
class GuideDocument {
  const GuideDocument({required this.intro, required this.sections});

  final List<GuideBlock> intro;
  final List<GuideSection> sections;

  List<GuideJump> get jumps => [
    for (final section in sections) GuideJump(section.id, section.title),
  ];
}

class GuideJump {
  const GuideJump(this.id, this.label);

  final String id;
  final String label;
}

class GuideSection {
  const GuideSection({
    required this.id,
    required this.title,
    required this.blocks,
  });

  final String id;
  final String title;
  final List<GuideBlock> blocks;
}

enum GuideBlockKind { body, subhead, bullets, numbered, shot, table }

class GuideBlock {
  const GuideBlock({
    required this.kind,
    this.text = '',
    this.items = const [],
    this.asset = '',
    this.rows = const [],
    this.width = 0,
  });

  final GuideBlockKind kind;
  final String text;
  final List<String> items;
  final String asset;
  final List<List<String>> rows;

  /// Display width from the usage.md `width` attribute, in logical pixels.
  /// Zero means the shot has no declared width.
  final double width;
}

/// Drops the site chrome at the top of usage.md, matching the HTML guide.
String stripGuideChrome(String markdown) {
  var text = markdown.replaceFirst(RegExp(r'^#\s+Using Shopped\s*\n+'), '');
  text = text.replaceFirst(
    RegExp(r'^<p\s+align="center">[\s\S]*?</p>\s*', caseSensitive: false),
    '',
  );
  text = text.replaceFirst(
    RegExp(
      r'^<img\s+src="assets/(?:brand/Graphics/)?readme-banner-dark\.svg"[\s\S]*?>\s*',
      caseSensitive: false,
    ),
    '',
  );
  return text.trim();
}

String guideSlug(String title) {
  final plain = title.replaceAll(RegExp(r'<[^>]+>'), '').toLowerCase();
  return plain
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

/// Maps a usage.md image path onto a Flutter asset.
String guideAssetPath(String src) {
  var path = src.trim();
  if (path.endsWith('.svg')) {
    path = '${path.substring(0, path.length - 4)}.png';
  }
  if (path.startsWith('docs/')) return path;
  return 'docs/$path';
}

GuideDocument parseGuide(String markdown) {
  final lines = stripGuideChrome(markdown).split('\n');
  final intro = <GuideBlock>[];
  final sections = <GuideSection>[];
  var currentTitle = '';
  var currentId = '';
  var currentBlocks = intro;
  final paragraph = <String>[];

  void flushParagraph() {
    if (paragraph.isEmpty) return;
    final text = paragraph.join(' ').trim();
    paragraph.clear();
    if (text.isEmpty) return;
    final shot = _centeredShot(text) ?? _loneShot(text);
    if (shot != null) {
      currentBlocks.add(shot);
      return;
    }
    currentBlocks.add(GuideBlock(kind: GuideBlockKind.body, text: text));
  }

  void startSection(String title) {
    flushParagraph();
    if (currentTitle.isNotEmpty) {
      sections.add(
        GuideSection(id: currentId, title: currentTitle, blocks: currentBlocks),
      );
    }
    currentTitle = title;
    currentId = guideSlug(title);
    currentBlocks = <GuideBlock>[];
  }

  var i = 0;
  while (i < lines.length) {
    final raw = lines[i];
    final line = raw.trimRight();
    final trimmed = line.trim();

    if (trimmed.startsWith('## ')) {
      startSection(trimmed.substring(3).trim());
      i++;
      continue;
    }
    if (trimmed.startsWith('### ')) {
      flushParagraph();
      currentBlocks.add(
        GuideBlock(
          kind: GuideBlockKind.subhead,
          text: trimmed.substring(4).trim(),
        ),
      );
      i++;
      continue;
    }
    if (trimmed.startsWith('<table')) {
      flushParagraph();
      final table = StringBuffer(trimmed);
      while (i + 1 < lines.length && !lines[i].contains('</table>')) {
        i++;
        table.writeln(lines[i]);
      }
      currentBlocks.add(
        GuideBlock(
          kind: GuideBlockKind.table,
          rows: _tableRows(table.toString()),
        ),
      );
      i++;
      continue;
    }
    if (RegExp(r'^\d+\.\s+').hasMatch(trimmed)) {
      flushParagraph();
      final items = <String>[];
      while (i < lines.length &&
          RegExp(r'^\d+\.\s+').hasMatch(lines[i].trim())) {
        items.add(lines[i].trim().replaceFirst(RegExp(r'^\d+\.\s+'), ''));
        i++;
      }
      currentBlocks.add(
        GuideBlock(kind: GuideBlockKind.numbered, items: items),
      );
      continue;
    }
    if (trimmed.startsWith('- ')) {
      flushParagraph();
      final items = <String>[];
      while (i < lines.length && lines[i].trim().startsWith('- ')) {
        items.add(lines[i].trim().substring(2));
        i++;
      }
      currentBlocks.add(GuideBlock(kind: GuideBlockKind.bullets, items: items));
      continue;
    }
    if (trimmed.isEmpty) {
      flushParagraph();
      i++;
      continue;
    }
    paragraph.add(trimmed);
    i++;
  }
  flushParagraph();
  if (currentTitle.isNotEmpty) {
    sections.add(
      GuideSection(id: currentId, title: currentTitle, blocks: currentBlocks),
    );
  }
  return GuideDocument(intro: intro, sections: sections);
}

GuideBlock? _centeredShot(String text) {
  final match = RegExp(
    r'^<p\s+align="center">\s*<img\s+([^>]+)>\s*</p>$',
    caseSensitive: false,
  ).firstMatch(text);
  if (match == null) return null;
  return _shotFromAttrs(match.group(1)!);
}

GuideBlock? _loneShot(String text) {
  final match = RegExp(
    r'^<img\s+([^>]+)>$',
    caseSensitive: false,
  ).firstMatch(text);
  if (match == null) return null;
  return _shotFromAttrs(match.group(1)!);
}

GuideBlock? _shotFromAttrs(String attrs) {
  final src = RegExp(r'src="([^"]+)"').firstMatch(attrs)?.group(1);
  if (src == null) return null;
  final alt = RegExp(r'alt="([^"]*)"').firstMatch(attrs)?.group(1) ?? '';
  final widthAttr = RegExp(r'width="(\d+(?:\.\d+)?)"')
      .firstMatch(attrs)
      ?.group(1);
  return GuideBlock(
    kind: GuideBlockKind.shot,
    text: alt,
    asset: guideAssetPath(src),
    width: widthAttr == null ? 0 : double.parse(widthAttr),
  );
}

List<List<String>> _tableRows(String html) {
  final rows = <List<String>>[];
  for (final row in RegExp(
    r'<tr>([\s\S]*?)</tr>',
    caseSensitive: false,
  ).allMatches(html)) {
    final cells = [
      for (final cell in RegExp(
        r'<t[dh][^>]*>([\s\S]*?)</t[dh]>',
        caseSensitive: false,
      ).allMatches(row.group(1)!))
        cell.group(1)!.trim(),
    ];
    if (cells.isNotEmpty) rows.add(cells);
  }
  return rows;
}
