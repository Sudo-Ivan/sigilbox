import 'package:flutter/widgets.dart';
import 'package:simple_icons/simple_icons.dart';

class ServiceIcon {
  const ServiceIcon(
    this.id,
    this.label,
    this.color,
    this.mark,
    this.aliases, {
    this.glyph,
  });

  final String id;
  final String label;
  final int color;
  final String mark;
  final List<String> aliases;
  final IconData? glyph;
}

const _slugs = <String, String>{
  'microsoft': 'microsoft',
  'meta': 'meta',
  'epic': 'epicgames',
  'riot': 'riotgames',
  'blizzard': 'battledotnet',
  'ea': 'ea',
  'x': 'x',
  'login': 'logindotgov',
  'duo': 'duo',
  'proton': 'proton',
  'amex': 'americanexpress',
  'ovh': 'ovh',
  'tuta': 'tuta',
  'stackoverflow': 'stackoverflow',
  'playstation': 'playstation',
  'gog': 'gogdotcom',
  'atlassian': 'atlassian',
  'okta': 'okta',
  'rockstar': 'rockstargames',
  'ubisoft': 'ubisoft',
  'openai': 'openai',
  '1password': 'n1password',
};

const _curated = <ServiceIcon>[
  ServiceIcon('steam', 'Steam', 0xFF1B2838, 'St', ['steam', 'steam guard']),
  ServiceIcon('google', 'Google', 0xFF4285F4, 'G', ['google', 'gmail']),
  ServiceIcon('github', 'GitHub', 0xFF24292F, 'Gh', ['github']),
  ServiceIcon('gitlab', 'GitLab', 0xFFE24329, 'Gl', ['gitlab']),
  ServiceIcon('discord', 'Discord', 0xFF5865F2, 'Ds', ['discord']),
  ServiceIcon('amazon', 'Amazon', 0xFFFF9900, 'Az', ['amazon']),
  ServiceIcon('aws', 'AWS', 0xFFFF9900, 'Aw', ['aws', 'amazon web services']),
  ServiceIcon('microsoft', 'Microsoft', 0xFF00A4EF, 'Ms', [
    'microsoft',
    'outlook',
    'hotmail',
    'azure',
    'xbox',
  ]),
  ServiceIcon('apple', 'Apple', 0xFF111111, 'Ap', ['apple', 'icloud']),
  ServiceIcon('meta', 'Meta', 0xFF0668E1, 'Me', ['facebook', 'meta']),
  ServiceIcon('instagram', 'Instagram', 0xFFE1306C, 'Ig', ['instagram']),
  ServiceIcon('reddit', 'Reddit', 0xFFFF4500, 'Rd', ['reddit']),
  ServiceIcon('twitch', 'Twitch', 0xFF9146FF, 'Tw', ['twitch']),
  ServiceIcon('slack', 'Slack', 0xFF4A154B, 'Sl', ['slack']),
  ServiceIcon('dropbox', 'Dropbox', 0xFF0061FF, 'Db', ['dropbox']),
  ServiceIcon('proton', 'Proton', 0xFF6D4AFF, 'Pr', ['proton', 'protonmail']),
  ServiceIcon('bitwarden', 'Bitwarden', 0xFF175DDC, 'Bw', ['bitwarden']),
  ServiceIcon('1password', '1Password', 0xFF0572EC, '1P', ['1password']),
  ServiceIcon('cloudflare', 'Cloudflare', 0xFFF6821F, 'Cf', ['cloudflare']),
  ServiceIcon('digitalocean', 'DigitalOcean', 0xFF0080FF, 'Do', [
    'digitalocean',
  ]),
  ServiceIcon('docker', 'Docker', 0xFF2496ED, 'Dk', ['docker']),
  ServiceIcon('npm', 'npm', 0xFFCB3837, 'Np', ['npm']),
  ServiceIcon('paypal', 'PayPal', 0xFF003087, 'Pp', ['paypal']),
  ServiceIcon('stripe', 'Stripe', 0xFF635BFF, 'Sp', ['stripe']),
  ServiceIcon('nintendo', 'Nintendo', 0xFFE60012, 'Ni', ['nintendo']),
  ServiceIcon('epic', 'Epic', 0xFF313131, 'Ep', ['epic']),
  ServiceIcon('riot', 'Riot', 0xFFD13639, 'Ri', ['riot']),
  ServiceIcon('blizzard', 'Blizzard', 0xFF00AEFF, 'Bl', [
    'blizzard',
    'battle net',
    'battlenet',
  ]),
  ServiceIcon('ea', 'EA', 0xFF111111, 'Ea', ['ea', 'origin']),
  ServiceIcon('playstation', 'PlayStation', 0xFF003791, 'Ps', [
    'playstation',
    'sony',
  ]),
  ServiceIcon('ubisoft', 'Ubisoft', 0xFF0080FF, 'Ub', ['ubisoft']),
  ServiceIcon('spotify', 'Spotify', 0xFF1DB954, 'Sy', ['spotify']),
  ServiceIcon('netflix', 'Netflix', 0xFFE50914, 'Nf', ['netflix']),
  ServiceIcon('adobe', 'Adobe', 0xFFFF0000, 'Ad', ['adobe']),
  ServiceIcon('zoom', 'Zoom', 0xFF2D8CFF, 'Zm', ['zoom']),
  ServiceIcon('notion', 'Notion', 0xFF111111, 'No', ['notion']),
  ServiceIcon('openai', 'OpenAI', 0xFF10A37F, 'Ai', ['openai', 'chatgpt']),
  ServiceIcon('linkedin', 'LinkedIn', 0xFF0A66C2, 'In', ['linkedin']),
  ServiceIcon('x', 'X', 0xFF111111, 'X', ['twitter', 'x']),
  ServiceIcon('telegram', 'Telegram', 0xFF26A5E4, 'Tg', ['telegram']),
  ServiceIcon('signal', 'Signal', 0xFF3A76F0, 'Sg', ['signal']),
  ServiceIcon('whatsapp', 'WhatsApp', 0xFF25D366, 'Wa', ['whatsapp']),
  ServiceIcon('snapchat', 'Snapchat', 0xFF111111, 'Sc', ['snapchat']),
  ServiceIcon('tiktok', 'TikTok', 0xFF111111, 'Tk', ['tiktok']),
  ServiceIcon('yahoo', 'Yahoo', 0xFF6001D2, 'Yh', ['yahoo']),
  ServiceIcon('fastmail', 'Fastmail', 0xFF243A5E, 'Fm', ['fastmail']),
  ServiceIcon('tuta', 'Tuta', 0xFF850122, 'Tu', ['tuta', 'tutanota']),
  ServiceIcon('bitbucket', 'Bitbucket', 0xFF2684FF, 'Bb', ['bitbucket']),
  ServiceIcon('atlassian', 'Atlassian', 0xFF1868DB, 'At', [
    'atlassian',
    'jira',
  ]),
  ServiceIcon('okta', 'Okta', 0xFF007DC1, 'Ok', ['okta']),
  ServiceIcon('authy', 'Authy', 0xFFEC1C24, 'Au', ['authy']),
  ServiceIcon('duo', 'Duo', 0xFF6BBF4E, 'Du', ['duo']),
  ServiceIcon('salesforce', 'Salesforce', 0xFF00A1E0, 'Sf', ['salesforce']),
  ServiceIcon('heroku', 'Heroku', 0xFF430098, 'Hr', ['heroku']),
  ServiceIcon('vercel', 'Vercel', 0xFF111111, 'Vc', ['vercel']),
  ServiceIcon('linode', 'Linode', 0xFF00A95C, 'Li', ['linode']),
  ServiceIcon('ovh', 'OVH', 0xFF123F6D, 'Ov', ['ovh']),
  ServiceIcon('hetzner', 'Hetzner', 0xFFD50C2D, 'Hz', ['hetzner']),
  ServiceIcon('oracle', 'Oracle', 0xFFC74634, 'Or', ['oracle']),
  ServiceIcon('shopify', 'Shopify', 0xFF96BF48, 'Sh', ['shopify']),
  ServiceIcon('ebay', 'eBay', 0xFFE53238, 'Eb', ['ebay']),
  ServiceIcon('coinbase', 'Coinbase', 0xFF0052FF, 'Cb', ['coinbase']),
  ServiceIcon('binance', 'Binance', 0xFFF3BA2F, 'Bn', ['binance']),
  ServiceIcon('kraken', 'Kraken', 0xFF5741D9, 'Kr', ['kraken']),
  ServiceIcon('firefox', 'Firefox', 0xFFFF7139, 'Fx', ['firefox', 'mozilla']),
  ServiceIcon('namecheap', 'Namecheap', 0xFFDE3723, 'Nc', ['namecheap']),
  ServiceIcon('godaddy', 'GoDaddy', 0xFF1BDBDB, 'Gd', ['godaddy']),
  ServiceIcon('stackoverflow', 'Stack Overflow', 0xFFF48024, 'So', [
    'stackoverflow',
    'stack overflow',
  ]),
  ServiceIcon('chase', 'Chase', 0xFF117ACA, 'Ch', ['chase']),
  ServiceIcon('amex', 'American Express', 0xFF2E77BC, 'Ax', [
    'american express',
    'amex',
  ]),
  ServiceIcon('visa', 'Visa', 0xFF1A1F71, 'Vi', ['visa']),
  ServiceIcon('mastercard', 'Mastercard', 0xFFEB001B, 'Mc', ['mastercard']),
  ServiceIcon('fidelity', 'Fidelity', 0xFF37862D, 'Fd', ['fidelity']),
  ServiceIcon('vanguard', 'Vanguard', 0xFFC41230, 'Vg', ['vanguard']),
  ServiceIcon('robinhood', 'Robinhood', 0xFF00C805, 'Rh', ['robinhood']),
  ServiceIcon('rockstar', 'Rockstar', 0xFFFC4F08, 'Rs', ['rockstar']),
  ServiceIcon('gog', 'GOG', 0xFF86328A, 'Gg', ['gog']),
  ServiceIcon('patreon', 'Patreon', 0xFFFF424D, 'Pa', ['patreon']),
  ServiceIcon('kick', 'Kick', 0xFF53FC18, 'Kk', ['kick']),
  ServiceIcon('youtube', 'YouTube', 0xFFFF0000, 'Yt', ['youtube']),
  ServiceIcon('login', 'Login.gov', 0xFF112F4E, 'Lg', [
    'login gov',
    'logingov',
  ]),
];

final List<ServiceIcon> serviceIcons = () {
  final glyphs = SimpleIcons.values;
  final colors = SimpleIconColors.values;
  final list = <ServiceIcon>[
    for (final icon in _curated)
      ServiceIcon(
        icon.id,
        icon.label,
        colors[_slugs[icon.id] ?? icon.id]?.toARGB32() ?? icon.color,
        icon.mark,
        icon.aliases,
        glyph: glyphs[_slugs[icon.id] ?? icon.id],
      ),
  ];
  final taken = {for (final icon in _curated) _slugs[icon.id] ?? icon.id};
  for (final entry in glyphs.entries) {
    if (taken.contains(entry.key)) continue;
    final slug = entry.key;
    list.add(
      ServiceIcon(
        slug,
        slug,
        (colors[slug] ?? const Color(0xFF111111)).toARGB32(),
        slug.substring(0, 1).toUpperCase(),
        const [],
        glyph: entry.value,
      ),
    );
  }
  return list;
}();

final Map<String, ServiceIcon> _byId = {
  for (final icon in serviceIcons) icon.id: icon,
};

ServiceIcon? serviceById(String id) => _byId[id];

ServiceIcon? detectService(String text) => _match(_fold(text));

ServiceIcon? iconFor({
  required String issuer,
  required String name,
  required bool steam,
  String? choice,
}) {
  final key = '${choice ?? ''}\n$steam\n$issuer\n$name';
  if (_iconCache.containsKey(key)) return _iconCache[key];
  final ServiceIcon? icon;
  if (choice == 'generic') {
    icon = null;
  } else if (choice != null && choice.isNotEmpty && choice != 'auto') {
    icon = serviceById(choice);
  } else if (steam) {
    icon = serviceById('steam');
  } else {
    icon = detectService('$issuer $name');
  }
  _iconCache[key] = icon;
  return icon;
}

String? storedIcon(String? choice) {
  final text = choice?.trim() ?? '';
  if (text.isEmpty || text == 'auto') return null;
  if (text == 'generic') return 'generic';
  if (serviceById(text) == null) return null;
  return text;
}

final _foldPattern = RegExp(r'[^a-z0-9]+');

class _Alias {
  const _Alias(this.icon, this.folded, this.compact);

  final ServiceIcon icon;
  final String folded;
  final String compact;
}

final List<_Alias> _aliases = () {
  final list = <_Alias>[
    for (final icon in serviceIcons)
      for (final alias in icon.aliases)
        if (_fold(alias).isNotEmpty)
          _Alias(icon, _fold(alias), _fold(alias).replaceAll(' ', '')),
  ];
  list.sort((a, b) => b.folded.length.compareTo(a.folded.length));
  return list;
}();

final _iconCache = <String, ServiceIcon?>{};

ServiceIcon? _match(String hay) {
  if (hay.isEmpty) return null;
  final compact = hay.replaceAll(' ', '');
  final exact = compact.length > 2 ? _byId[compact] : null;
  if (exact != null) return exact;
  final spaced = ' $hay ';
  for (final alias in _aliases) {
    if (spaced.contains(' ${alias.folded} ')) return alias.icon;
    if (alias.folded.length < 5 || alias.folded.contains(' ')) continue;
    if (compact.contains(alias.compact)) return alias.icon;
  }
  return null;
}

String _fold(String value) {
  return value.toLowerCase().replaceAll(_foldPattern, ' ').trim();
}
