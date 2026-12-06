import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A raster page: [rgb] holds width × height × 3 bytes.
class RasterPage {
  const RasterPage({
    required this.width,
    required this.height,
    required this.rgb,
  });

  final int width;
  final int height;
  final Uint8List rgb;

  /// Drops the alpha channel of raw RGBA bytes (from `ui.Image.toByteData`).
  factory RasterPage.fromRgba(int width, int height, Uint8List rgba) {
    final rgb = Uint8List(width * height * 3);
    for (var i = 0, j = 0; i < rgba.length; i += 4, j += 3) {
      rgb[j] = rgba[i];
      rgb[j + 1] = rgba[i + 1];
      rgb[j + 2] = rgba[i + 2];
    }
    return RasterPage(width: width, height: height, rgb: rgb);
  }
}

/// Minimal PDF 1.4 writer: one full-page image per A4 page. The year PDF is
/// rasterised from Flutter widgets (spec AC 6), so no PDF text shaping of
/// Devanagari is needed and no PDF library is bundled.
class PdfWriter {
  static const double a4Width = 595.28;
  static const double a4Height = 841.89;

  static Uint8List build(List<RasterPage> pages) {
    final out = BytesBuilder(copy: false);
    final offsets = <int>[];
    void add(String s) => out.add(latin1.encode(s));
    void obj(int n, void Function() body) {
      offsets.add(out.length);
      add('$n 0 obj\n');
      body();
      add('\nendobj\n');
    }

    add('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n');
    // Objects: 1 catalog, 2 pages, then per page: page, content, image.
    final kids = [for (var i = 0; i < pages.length; i++) '${3 + i * 3} 0 R'];
    obj(1, () => add('<< /Type /Catalog /Pages 2 0 R >>'));
    obj(
      2,
      () => add(
        '<< /Type /Pages /Kids [${kids.join(' ')}] /Count ${pages.length} >>',
      ),
    );
    for (var i = 0; i < pages.length; i++) {
      final p = pages[i];
      final pageNo = 3 + i * 3;
      final contentNo = pageNo + 1;
      final imageNo = pageNo + 2;
      obj(
        pageNo,
        () => add(
          '<< /Type /Page /Parent 2 0 R '
          '/MediaBox [0 0 $a4Width $a4Height] '
          '/Resources << /XObject << /Im$i $imageNo 0 R >> >> '
          '/Contents $contentNo 0 R >>',
        ),
      );
      final content = latin1.encode(
        'q $a4Width 0 0 $a4Height 0 0 cm /Im$i Do Q',
      );
      obj(contentNo, () {
        add('<< /Length ${content.length} >>\nstream\n');
        out.add(content);
        add('\nendstream');
      });
      final data = ZLibCodec(level: 6).encode(p.rgb);
      obj(imageNo, () {
        add(
          '<< /Type /XObject /Subtype /Image /Width ${p.width} '
          '/Height ${p.height} /ColorSpace /DeviceRGB /BitsPerComponent 8 '
          '/Filter /FlateDecode /Length ${data.length} >>\nstream\n',
        );
        out.add(data);
        add('\nendstream');
      });
    }
    final xref = out.length;
    final count = offsets.length + 1;
    add('xref\n0 $count\n0000000000 65535 f \n');
    for (final o in offsets) {
      add('${o.toString().padLeft(10, '0')} 00000 n \n');
    }
    add('trailer\n<< /Size $count /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
    return out.takeBytes();
  }
}
