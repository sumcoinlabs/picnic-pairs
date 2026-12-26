import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_pairs/rules/pair_rules.dart';

void main() {
  test('level one is a 2x3 board of three pairs', () {
    final board = PairBoard.levelOne();
    expect(board.cards, hasLength(6));
    final counts = <PicnicFace, int>{};
    for (final card in board.cards) {
      counts[card.face] = (counts[card.face] ?? 0) + 1;
    }
    expect(counts.values, everyElement(2));
    expect(counts, hasLength(3));
  });

  test('matching faces stay up and count as one move', () {
    final board = PairBoard.levelOne(
      order: const [
        PicnicFace.berry,
        PicnicFace.berry,
        PicnicFace.bunny,
        PicnicFace.bunny,
        PicnicFace.sandwich,
        PicnicFace.sandwich,
      ],
    );

    expect(board.flip(0), FlipResult.first);
    expect(board.flip(1), FlipResult.match);
    expect(board.moves, 1);
    expect(board.cards[0].matched, isTrue);
    expect(board.cards[1].matched, isTrue);
    expect(board.isWon, isFalse);
  });

  test('a mismatch can be turned back down and is not a loss', () {
    final board = PairBoard.levelOne(
      order: const [
        PicnicFace.berry,
        PicnicFace.bunny,
        PicnicFace.berry,
        PicnicFace.bunny,
        PicnicFace.sandwich,
        PicnicFace.sandwich,
      ],
    );

    expect(board.flip(0), FlipResult.first);
    expect(board.flip(1), FlipResult.mismatch);
    expect(board.moves, 1);
    board.hideMismatches();
    expect(board.cards[0].faceUp, isFalse);
    expect(board.cards[1].faceUp, isFalse);
    expect(board.isWon, isFalse);
  });

  test('win when every pair is matched', () {
    final board = PairBoard.levelOne(
      order: const [
        PicnicFace.berry,
        PicnicFace.berry,
        PicnicFace.bunny,
        PicnicFace.bunny,
        PicnicFace.sandwich,
        PicnicFace.sandwich,
      ],
    );

    board.flip(0);
    board.flip(1);
    board.flip(2);
    board.flip(3);
    expect(board.isWon, isFalse);
    board.flip(4);
    expect(board.flip(5), FlipResult.won);
    expect(board.isWon, isTrue);
    expect(board.moves, 3);
  });
}
