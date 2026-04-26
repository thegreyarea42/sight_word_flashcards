import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sight_word.dart';
import '../providers/sight_word_provider.dart';
import '../widgets/word_card.dart';
import 'word_management_screen.dart';

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key});

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  // Stable snapshot used for the current swiper session.
  // Updated only when the screen first loads or the user manually resets.
  List<SightWord> _queue = [];
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Populate the snapshot once on first load.
    if (!_initialised) {
      _queue = ref.read(flashcardQueueProvider);
      _initialised = true;
    }
  }

  void _refreshQueue() {
    setState(() {
      _queue = ref.read(flashcardQueueProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch so we know when words change (e.g. after editing from settings).
    ref.watch(sightWordsProvider);

    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: const Text(
          'Sight Words Practice',
          style: TextStyle(
            fontFamily: 'Century Gothic',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.blueGrey[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh queue',
            onPressed: _refreshQueue,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WordManagementScreen()),
              );
              // Refresh queue after returning from settings
              _refreshQueue();
            },
          ),
        ],
      ),
      body: _queue.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'No words to practice!\nAdd some in settings.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Century Gothic',
                      fontSize: 24,
                      color: Colors.blueGrey[400],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.settings),
                    label: const Text(
                      'Go to Settings',
                      style: TextStyle(fontFamily: 'Century Gothic'),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WordManagementScreen(),
                        ),
                      );
                      _refreshQueue();
                    },
                  ),
                ],
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Expanded(
                      child: CardSwiper(
                        cardsCount: _queue.length,
                        numberOfCardsDisplayed: _queue.length == 1 ? 1 : 2,
                        cardBuilder: (context, index, pctX, pctY) {
                          // Guard against stale index on rapid swipes
                          if (index < 0 || index >= _queue.length) {
                            return const SizedBox.shrink();
                          }
                          return WordCard(word: _queue[index]);
                        },
                        onSwipe: (previousIndex, currentIndex, direction) {
                          // Guard bounds — queue is stable but be safe
                          if (previousIndex < 0 ||
                              previousIndex >= _queue.length) {
                            return true;
                          }
                          final word = _queue[previousIndex];
                          final notifier = ref.read(
                            sightWordsProvider.notifier,
                          );
                          if (direction == CardSwiperDirection.right) {
                            notifier.markAsKnown(word.id);
                          } else if (direction == CardSwiperDirection.left) {
                            notifier.markAsPractice(word.id);
                          }
                          return true;
                        },
                        allowedSwipeDirection:
                            const AllowedSwipeDirection.symmetric(
                              horizontal: true,
                              vertical: false,
                            ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.arrow_back, color: Colors.redAccent),
                            SizedBox(width: 8),
                            Text(
                              'Practice',
                              style: TextStyle(
                                fontFamily: 'Century Gothic',
                                fontSize: 18,
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Known',
                              style: TextStyle(
                                fontFamily: 'Century Gothic',
                                fontSize: 18,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, color: Colors.green),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }
}
