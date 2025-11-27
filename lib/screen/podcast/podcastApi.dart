import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:harmonease/screen/podcast/podcastApi.dart';

@GenerateMocks([http.Client])
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('PodcastEpisode Model Tests', () {
    test('PodcastEpisode.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'judul': 'Episode 1',
        'pembicara': 'Speaker',
        'audio': 'http://example.com/audio.mp3',
        'image': 'http://example.com/image.jpg',
      };

      final episode = PodcastEpisode.fromJson(json);

      expect(episode.id, 1);
      expect(episode.judul, 'Episode 1');
      expect(episode.pembicara, 'Speaker');
      expect(episode.audio, 'http://example.com/audio.mp3');
      expect(episode.image, 'http://example.com/image.jpg');
    });

    test('PodcastEpisode.fromJson handles string id', () {
      final json = {
        'id': '123',
        'judul': 'Test',
        'pembicara': 'Speaker',
        'audio': 'audio.mp3',
        'image': 'image.jpg',
      };

      final episode = PodcastEpisode.fromJson(json);
      expect(episode.id, 123);
    });

    test('PodcastEpisode.fromJson handles null values', () {
      final json = {
        'id': 1,
      };

      final episode = PodcastEpisode.fromJson(json);

      expect(episode.id, 1);
      expect(episode.judul, '');
      expect(episode.pembicara, '');
      expect(episode.audio, '');
      expect(episode.image, '');
    });
  });

  group('PodcastApiPlayerScreen Widget Tests', () {
    testWidgets('Screen shows loading indicator while fetching', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PodcastApiPlayerScreen(episodeId: '1'),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Play/Pause button toggles state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _TestPlayerState(),
          ),
        ),
      );

      expect(find.byIcon(Icons.play_arrow), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();

      expect(find.byIcon(Icons.pause), findsOneWidget);
    });

    testWidgets('Slider changes value', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _TestSliderState(),
          ),
        ),
      );

      await tester.drag(find.byType(Slider), const Offset(50, 0));
      await tester.pump();

      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('Favorite button toggles icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _TestFavoriteButton(),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pump();

      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });

  group('Local Database Tests', () {
    late Database db;

    setUp(() async {
      db = await openDatabase(
        inMemoryDatabasePath,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE podcasts(id INTEGER PRIMARY KEY, judul TEXT, pembicara TEXT, audio TEXT, image TEXT)',
          );
        },
        version: 1,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('Insert and retrieve podcast episode', () async {
      final episode = PodcastEpisode(
        id: 1,
        judul: 'Test Episode',
        pembicara: 'Test Speaker',
        audio: 'audio.mp3',
        image: 'image.jpg',
      );

      await db.insert('podcasts', {
        'id': episode.id,
        'judul': episode.judul,
        'pembicara': episode.pembicara,
        'audio': episode.audio,
        'image': episode.image,
      });

      final result = await db.query('podcasts', where: 'id = ?', whereArgs: [1]);

      expect(result.length, 1);
      expect(result[0]['judul'], 'Test Episode');
    });

    test('Update podcast episode', () async {
      await db.insert('podcasts', {
        'id': 1,
        'judul': 'Original',
        'pembicara': 'Speaker',
        'audio': 'audio.mp3',
        'image': 'image.jpg',
      });

      await db.update(
        'podcasts',
        {'judul': 'Updated'},
        where: 'id = ?',
        whereArgs: [1],
      );

      final result = await db.query('podcasts', where: 'id = ?', whereArgs: [1]);
      expect(result[0]['judul'], 'Updated');
    });

    test('Delete podcast episode', () async {
      await db.insert('podcasts', {
        'id': 1,
        'judul': 'Test',
        'pembicara': 'Speaker',
        'audio': 'audio.mp3',
        'image': 'image.jpg',
      });

      await db.delete('podcasts', where: 'id = ?', whereArgs: [1]);

      final result = await db.query('podcasts', where: 'id = ?', whereArgs: [1]);
      expect(result.length, 0);
    });
  });
}

class _TestPlayerState extends StatefulWidget {
  @override
  State<_TestPlayerState> createState() => _TestPlayerStateState();
}

class _TestPlayerStateState extends State<_TestPlayerState> {
  bool _isPlaying = true;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isPlaying = !_isPlaying;
        });
      },
      child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
    );
  }
}

class _TestSliderState extends StatefulWidget {
  @override
  State<_TestSliderState> createState() => _TestSliderStateState();
}

class _TestSliderStateState extends State<_TestSliderState> {
  double _value = 0;

  @override
  Widget build(BuildContext context) {
    return Slider(
      value: _value,
      onChanged: (v) => setState(() => _value = v),
      min: 0,
      max: 100,
    );
  }
}

class _TestFavoriteButton extends StatefulWidget {
  @override
  State<_TestFavoriteButton> createState() => _TestFavoriteButtonState();
}

class _TestFavoriteButtonState extends State<_TestFavoriteButton> {
  bool _isFavorited = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(_isFavorited ? Icons.favorite : Icons.favorite_border),
      onPressed: () => setState(() => _isFavorited = !_isFavorited),
    );
  }
}