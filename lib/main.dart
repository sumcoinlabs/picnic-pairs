import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prototype_services/prototype_services.dart';

import 'progress_store.dart';
import 'rules/pair_rules.dart';
import 'ui/picnic_art.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const PicnicPairsApp());
}

class PicnicPairsApp extends StatelessWidget {
  const PicnicPairsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Picnic Pairs',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE85D4C)),
        useMaterial3: true,
      ),
      home: const PicnicStartScreen(),
    );
  }
}

/// Grown-up check used before any purchase or parent setting.
Future<bool> showParentalGate(BuildContext context) async {
  final controller = TextEditingController();
  final passed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: const Text('Ask a grown-up'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('To continue, a grown-up should answer: what is 7 + 5?'),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Answer'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, controller.text.trim() == '12');
            },
            child: const Text('Continue'),
          ),
        ],
      );
    },
  );
  controller.dispose();
  return passed ?? false;
}

class PicnicStartScreen extends StatefulWidget {
  const PicnicStartScreen({super.key});

  @override
  State<PicnicStartScreen> createState() => _PicnicStartScreenState();
}

class _PicnicStartScreenState extends State<PicnicStartScreen> {
  final _store = PicnicProgressStore();
  final _shop = const SimulatedStore();
  PicnicProgress? _progress;
  bool _orchard = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final progress = await _store.load();
    if (mounted) setState(() => _progress = progress);
  }

  Future<void> _buyTheme() async {
    final allowed = await showParentalGate(context);
    if (!allowed || !mounted) return;
    final bought = await _shop.buy(
      context,
      const StoreProduct(
        id: 'theme_pack',
        title: 'Orchard theme pack',
        priceLabel: '\$2.99',
      ),
    );
    if (!bought) return;
    await _store.setThemeOwned(true);
    await _reload();
  }

  Future<void> _parentSettings() async {
    final allowed = await showParentalGate(context);
    if (!allowed || !mounted) return;
    final progress = _progress;
    if (progress == null) return;
    var ads = progress.adsEnabled;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Parent settings'),
              content: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Allow test ads'),
                subtitle: const Text(
                  'Off by default. The peek placement stays hidden unless a grown-up turns this on.',
                ),
                value: ads,
                onChanged: (value) => setDialogState(() => ads = value),
              ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    if (saved == true) {
      await _store.setAdsEnabled(ads);
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return Scaffold(
      body: BlanketBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Picnic Pairs',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3B2A22),
                  ),
                ),
                const SizedBox(height: 8),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xEEFFF8EE),
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Flip two cards on the blanket. Matching picnic friends stay up. There is no timer.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, height: 1.35),
                    ),
                  ),
                ),
                const Spacer(),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xF2FFF8EE),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (progress?.completed == true)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Best level-one picnic: ${progress?.bestMoves ?? '-'} moves.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        if (progress?.themeOwned == true)
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Use orchard theme'),
                            value: _orchard,
                            onChanged: (value) => setState(() => _orchard = value),
                          ),
                        FilledButton(
                          onPressed: progress == null
                              ? null
                              : () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PicnicPlayScreen(
                                        progress: progress,
                                        orchardTheme:
                                            _orchard && progress.themeOwned,
                                      ),
                                    ),
                                  );
                                  await _reload();
                                },
                          child: Text(
                            progress?.board == null
                                ? 'Start the picnic'
                                : 'Continue the picnic',
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonal(
                          onPressed: _buyTheme,
                          child: const Text('Test purchase: \$2.99 theme pack'),
                        ),
                        TextButton(
                          onPressed: _parentSettings,
                          child: const Text('Parent settings'),
                        ),
                        const Text(
                          'No tracking and no data collection. Test purchases stay on this device.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PicnicPlayScreen extends StatefulWidget {
  const PicnicPlayScreen({
    super.key,
    required this.progress,
    required this.orchardTheme,
  });

  final PicnicProgress progress;
  final bool orchardTheme;

  @override
  State<PicnicPlayScreen> createState() => _PicnicPlayScreenState();
}

class _PicnicPlayScreenState extends State<PicnicPlayScreen> {
  final _store = PicnicProgressStore();
  final _ads = const SimulatedAds();
  late PairBoard _board;
  bool _busy = false;
  bool _peeking = false;

  @override
  void initState() {
    super.initState();
    final saved = widget.progress.board;
    _board = saved ?? PairBoard.levelOne();
    // A saved board should not reopen mid-flip.
    if (saved != null) {
      _board.hideMismatches();
    }
  }

  Future<void> _onCard(int index) async {
    if (_busy || _peeking) return;
    final result = _board.flip(index);
    if (result == FlipResult.ignored) return;
    setState(() {});
    await _store.saveBoard(_board);

    if (result == FlipResult.mismatch) {
      _busy = true;
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() {
        _board.hideMismatches();
        _busy = false;
      });
      await _store.saveBoard(_board);
      return;
    }

    if (result == FlipResult.won) {
      await _store.markCompleted(_board.moves);
      if (!mounted) return;
      // Interstitial slot exists, and level one never presents it.
      await InterstitialSlot(_ads).showAfterLevel(context, completedLevel: 1);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PicnicWinScreen(moves: _board.moves),
        ),
      );
    }
  }

  Future<void> _peek() async {
    // Ads stay unavailable unless a parent enabled them.
    if (!widget.progress.adsEnabled) return;
    final earned = await _ads.showRewarded(
      context,
      placement: 'picnic_peek',
      rewardLabel: 'a short peek at every card',
    );
    if (!earned || !mounted) return;
    setState(() {
      _peeking = true;
      _board.revealAll();
    });
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _board.hideUnmatched();
      _peeking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlanketBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const Expanded(
                      child: Text(
                        'Level one',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          backgroundColor: Color(0xEEFFF8EE),
                        ),
                      ),
                    ),
                    Text(
                      'Moves ${_board.moves}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        backgroundColor: Color(0xEEFFF8EE),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _board.cards.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (context, index) {
                      return PicnicCardView(
                        card: _board.cards[index],
                        orchardTheme: widget.orchardTheme,
                        onTap: () => _onCard(index),
                      );
                    },
                  ),
                ),
                if (widget.progress.adsEnabled)
                  FilledButton.tonal(
                    onPressed: _peek,
                    child: const Text('Test ad: peek at all cards'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PicnicWinScreen extends StatelessWidget {
  const PicnicWinScreen({super.key, required this.moves});

  final int moves;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlanketBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xF2FFF8EE),
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'All picnic pairs are found',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'You finished in $moves moves.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    backgroundColor: Color(0xEEFFF8EE),
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () async {
                    final store = PicnicProgressStore();
                    await store.clearBoard();
                    final progress = await store.load();
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => PicnicPlayScreen(
                          progress: PicnicProgress(
                            completed: progress.completed,
                            bestMoves: progress.bestMoves,
                            themeOwned: progress.themeOwned,
                            adsEnabled: progress.adsEnabled,
                            board: null,
                          ),
                          orchardTheme: false,
                        ),
                      ),
                    );
                  },
                  child: const Text('Replay level one'),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF3B2A22),
                    backgroundColor: const Color(0xF2FFF8EE),
                  ),
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Back to start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
