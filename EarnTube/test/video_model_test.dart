import 'package:earntube/features/legacy/models/video.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses API numbers and duration without inventing upload dates', () {
    final video = VideoModel.fromJson({
      'id': '42',
      'title': 'A video',
      'views': '1200',
      'duration': 3661,
      'is_short': 1,
      'channel': {'name': 'EarnTube', 'avatar_url': 'https://example.com/avatar.png'},
    });

    expect(video.id, 42);
    expect(video.views, 1200);
    expect(video.duration, '1:01:01');
    expect(video.isShort, isTrue);
    expect(video.uploadedAt, isNull);
  });

  test('rejects records without a valid id', () {
    expect(
      () => VideoModel.fromJson({'id': 0}),
      throwsA(isA<FormatException>()),
    );
  });
}
