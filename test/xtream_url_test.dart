import 'package:flutter_test/flutter_test.dart';
import 'package:mediahub/features/streams/domain/stream_models.dart';

void main() {
  test('builds Xtream live, movie, and series URLs correctly', () {
    const account = XtreamAccount(
      id: 'acc-1',
      label: 'Demo',
      serverUrl: 'http://panel.example.com:8080///',
      username: 'alice',
      password: 'secret',
    );

    expect(
      account.liveUrl(123, ext: 'ts'),
      'http://panel.example.com:8080/live/alice/secret/123.ts',
    );
    expect(
      account.liveUrl(123, ext: '.m3u8'),
      'http://panel.example.com:8080/live/alice/secret/123.m3u8',
    );
    expect(
      account.movieUrl(456, 'mkv'),
      'http://panel.example.com:8080/movie/alice/secret/456.mkv',
    );
    expect(
      account.seriesEpisodeUrl('789', 'mp4'),
      'http://panel.example.com:8080/series/alice/secret/789.mp4',
    );
  });
}
