import 'package:flutter_test/flutter_test.dart';
import 'package:mediahub/features/streams/data/m3u_parser.dart';

void main() {
  test('parses EXTINF attributes, EXTGRP, EXTVLCOPT, and pipe headers', () {
    const sample = '''
#EXTM3U url-tvg="https://epg.example.com/guide.xml"
#EXTINF:-1 tvg-id="ch1" tvg-name="News One" tvg-logo="https://img/1.png" group-title="News",News HD
#EXTVLCOPT:http-user-agent=CustomUA/1.0
#EXTVLCOPT:http-referrer=https://ref.example.com
http://stream.example.com/live/1.m3u8
#EXTINF:-1 group-title="",Sports Live
#EXTGRP:Sports
http://stream.example.com/live/2.ts|User-Agent=PipeUA%2F2.0&Referer=https://pipe.ref
#EXTINF:-1,Plain Channel
https://stream.example.com/3.mp4
''';

    final parsed = parseM3uContent(sample);
    expect(parsed.epgUrl, 'https://epg.example.com/guide.xml');
    expect(parsed.channels, hasLength(3));

    final c1 = parsed.channels[0];
    expect(c1.name, 'News HD');
    expect(c1.tvgId, 'ch1');
    expect(c1.tvgName, 'News One');
    expect(c1.logo, 'https://img/1.png');
    expect(c1.groupTitle, 'News');
    expect(c1.userAgent, 'CustomUA/1.0');
    expect(c1.referrer, 'https://ref.example.com');
    expect(c1.url, 'http://stream.example.com/live/1.m3u8');

    final c2 = parsed.channels[1];
    expect(c2.name, 'Sports Live');
    expect(c2.groupTitle, 'Sports');
    expect(c2.url, 'http://stream.example.com/live/2.ts');
    expect(c2.userAgent, 'PipeUA/2.0');
    expect(c2.referrer, 'https://pipe.ref');

    final c3 = parsed.channels[2];
    expect(c3.name, 'Plain Channel');
    expect(c3.url, 'https://stream.example.com/3.mp4');
  });

  test('handles 10,000+ channels cleanly and quickly', () {
    final buf = StringBuffer('#EXTM3U\n');
    for (var i = 0; i < 10500; i++) {
      buf.writeln('#EXTINF:-1 tvg-id="id$i" group-title="Group ${i % 25}",Channel $i');
      buf.writeln('http://iptv.local/live/$i.ts');
    }
    final parsed = parseM3uContent(buf.toString());
    expect(parsed.channels.length, 10500);
    expect(parsed.channels.last.groupTitle, 'Group 24');
  });
}
