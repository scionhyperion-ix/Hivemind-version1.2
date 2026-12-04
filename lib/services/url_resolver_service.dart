import 'package:http/http.dart' as http;

class UrlResolverService {
  static final UrlResolverService instance = UrlResolverService._();
  UrlResolverService._();

  Future<String> resolve(String url) async {
    try {
      String target = url.trim();
      if (!target.startsWith('http://') && !target.startsWith('https://')) {
        target = 'https://$target';
      }
      final resolved = await _followRedirects(target);
      if (_isDirectImage(resolved)) return resolved;
      final ogImage = await _extractOgImage(resolved);
      if (ogImage != null && ogImage.isNotEmpty) return ogImage;
      return resolved;
    } catch (_) {
      return url;
    }
  }

  Future<String> _followRedirects(String url) async {
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(url))
        ..followRedirects = true
        ..maxRedirects = 5
        ..headers['User-Agent'] = 'Mozilla/5.0 (compatible; bot/1.0)';
      final response = await client.send(request);
      return response.request?.url.toString() ?? url;
    } finally {
      client.close();
    }
  }

  bool _isDirectImage(String url) {
    final lower = url.toLowerCase().split('?').first;
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.avif');
  }

  Future<String?> _extractOgImage(String url) async {
    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 '
                  '(KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final body = response.body;
      final ogDouble = RegExp(
        r'<meta[^>]+property="og:image"[^>]+content="([^"]+)"',
        caseSensitive: false,
      );
      final ogDoubleCF = RegExp(
        r'<meta[^>]+content="([^"]+)"[^>]+property="og:image"',
        caseSensitive: false,
      );
      final ogSingle = RegExp(
        "<meta[^>]+property='og:image'[^>]+content='([^']+)'",
        caseSensitive: false,
      );
      final ogSingleCF = RegExp(
        "<meta[^>]+content='([^']+)'[^>]+property='og:image'",
        caseSensitive: false,
      );

      for (final re in [ogDouble, ogDoubleCF, ogSingle, ogSingleCF]) {
        final m = re.firstMatch(body);
        if (m != null) return _decodeHtmlEntities(m.group(1)!.trim());
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  String _decodeHtmlEntities(String s) {
    return s
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}
