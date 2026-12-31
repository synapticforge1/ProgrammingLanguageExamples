// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

const url = 'https://www.timeanddate.com/worldclock/timezone/utc';
const saved = 'rsc/utc_page.html';

Future<String> fetchLive() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36');
    final resp = await req.close().timeout(const Duration(seconds: 15));
    if (resp.statusCode != 200) throw HttpException('HTTP ${resp.statusCode}');
    return await resp.transform(utf8.decoder).join();
  } finally {
    client.close();
  }
}

Future<void> main(List<String> args) async {
  final offline = Platform.environment['RC_OFFLINE'] == '1' || args.contains('--offline');
  String? page;
  if (!offline) {
    try {
      page = await fetchLive();
    } catch (e) {
      stderr.writeln('live fetch failed, using saved page $saved: $e');
    }
  }
  page ??= File(saved).readAsStringSync();

  final t = RegExp(r'id=ct\s[^>]*>([^<]*)<').firstMatch(page);
  final d = RegExp(r'id=ctdat>([^<]*)<').firstMatch(page);
  if (t == null || d == null) {
    stderr.writeln('time not found in page');
    exit(1);
  }
  print('${d.group(1)} ${t.group(1)} UTC');
}
