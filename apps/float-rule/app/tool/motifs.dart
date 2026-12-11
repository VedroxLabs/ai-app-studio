/// Original peerie (small repeating) motifs for Float Rule, drawn for this
/// game by the studio. `#` = contrast stitch, `.` = main stitch.
///
/// Each tile repeats sideways to fill a row, and tiles stack in bands to
/// make a level's chart, the way Fair Isle yokes are built from bands.
/// A tile row is checked as a ring, so any repeat or crop of it keeps the
/// float limit the tile is rated for.
library;

class Tile {
  const Tile(this.name, this.rows);

  final String name;
  final List<String> rows;

  int get width => rows.first.length;
  int get height => rows.length;

  /// Longest run of one colour when the tile repeats sideways.
  int get longestFloat {
    var longest = 0;
    for (final row in rows) {
      final w = row.length;
      for (var i = 0; i < w; i++) {
        var len = 1;
        while (len < 2 * w && row[(i + len) % w] == row[i]) {
          len++;
        }
        if (len > longest) longest = len;
      }
    }
    return longest;
  }
}

const List<Tile> tiles = [
  // Geometric.
  Tile('Seed', ['#...', '..#.']),
  Tile('Moss', ['#.', '.#']),
  Tile('Checks', ['##..', '..##']),
  Tile('Ring', ['.##.', '#..#', '#..#', '.##.']),
  Tile('Lattice', ['..#.', '.#.#', '#...', '.#.#']),
  Tile('Zigzag', ['##..', '.##.', '..##', '#..#']),
  Tile('Diamond', ['#..#..', '#.#.#.', '##...#', '#.#.#.', '#..#..']),
  Tile('Ladder', ['#..#..', '##.##.', '#..#..']),
  Tile('Pebble', ['.##.#.', '#..#.#', '.##.#.']),
  Tile('Cross', ['.#..', '###.', '.#..']),
  Tile('Chain', ['#.#.', '.#..', '#.#.']),
  // Nature.
  Tile('Fir', ['.#..', '###.', '#.#.']),
  Tile('Wave', ['###...', '.###..', '..###.', '.###..']),
  Tile('Ripple', ['##..#.', '.##..#', '#.##..']),
  Tile('Rain', ['#...', '.#..', '..#.', '...#']),
  Tile('Flower', ['#.#.#.', '.###..', '##.##.', '.###..', '#.#.#.']),
  // An X-shaped flake with side sparks (redrawn: the first version was
  // Diamond shifted by 3 stitches).
  Tile('Snowflake', ['#...#.', '.#.#..', '#.#..#', '.#.#..', '#...#.']),
  Tile('Leaf', ['..##', '.##.', '##..', '#...']),
  Tile('Bird', ['#.#..', '.#..#']),
  Tile('Twig', ['.#.', '##.', '.##']),
  Tile('Pine', ['..#..#', '.###..', '#.#.##', '..#..#']),
  Tile('Fern', ['#.#..#', '.##.#.', '#.#..#']),
  // One-row borders between bands.
  Tile('Dots', ['#.']),
  Tile('Dashes', ['##..']),
  Tile('Ticks', ['#..']),
  Tile('Bars', ['###...']),
];
