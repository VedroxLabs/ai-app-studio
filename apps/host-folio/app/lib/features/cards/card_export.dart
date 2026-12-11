import 'dart:typed_data';

import '../data/folio_controller.dart';
import '../data/models.dart';
import 'card_layouts.dart';
import 'card_ops.dart';
import 'card_pages.dart';
import 'card_pdf.dart';

/// Card content for [dinner] from the controller's current data. Deleted
/// guests are gone from the folio, so they never appear on cards.
CardContent cardContent(
  FolioController c,
  Dinner dinner,
  CardLayout layout, {
  String? guestId,
}) {
  final holding = c.edition;
  final seal = holding == null
      ? null
      : (layout.foundingOnly || c.showSeal ? holding.owned : null);
  return CardContent(
    initials: c.initials,
    crest: c.crest,
    date: dinner.date,
    occasion: dinner.occasion,
    menu: [
      for (final course in dinner.courses)
        if (course.dishKeys.isNotEmpty)
          (
            course.name,
            [for (final k in course.dishKeys) c.folio.dishes[k]?.name ?? k],
          ),
    ],
    guestName: guestId == null ? null : c.folio.guests[guestId]?.name,
    thanksNote: dinner.thanksNote,
    seal: seal,
  );
}

/// Guests of [dinner] that still exist, in dinner order.
List<String> cardGuests(FolioController c, Dinner dinner) => [
  for (final g in dinner.guestIds)
    if (c.folio.guests.containsKey(g)) g,
];

/// All faces to print for [layout]: one menu, or one card per guest.
List<CardFace> cardFaces(FolioController c, Dinner dinner, CardLayout layout) {
  if (layout.type == CardType.menu) {
    return [buildFace(layout, cardContent(c, dinner, layout))];
  }
  return [
    for (final g in cardGuests(c, dinner))
      buildFace(layout, cardContent(c, dinner, layout, guestId: g)),
  ];
}

Future<Uint8List> exportCardsPdf(
  FolioController c,
  Dinner dinner,
  CardLayout layout,
  PaperSize paper,
) => buildCardsPdf(paginate(cardFaces(c, dinner, layout), layout.type, paper));
