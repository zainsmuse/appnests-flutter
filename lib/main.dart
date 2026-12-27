import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// AppNest Flutter — same design/details as https://appnests.pages.dev
// Navy #0A0F1F · Purple #7F5CFF / #5B3FE0 · Cyan #22D3EE · bg #F4F5FB
const kBase = 'https://appnests.pages.dev';
const kNavy = Color(0xFF0A0F1F);
const kPurple = Color(0xFF7F5CFF);
const kPurpleDeep = Color(0xFF5B3FE0);
const kCyan = Color(0xFF22D3EE);
const kBlueTick = Color(0xFF1D9BF0);

String absUrl(String? u) {
  if (u == null || u.isEmpty) return '';
  if (u.startsWith('http')) return u;
  return '$kBase${u.startsWith('/') ? '' : '/'}$u';
}

class StoreApp {
  final Map<String, dynamic> j;
  StoreApp(this.j);
  String get id => '${j['id'] ?? ''}';
  String get name => '${j['name'] ?? 'App'}';
  String get icon => absUrl('${j['icon'] ?? ''}');
  List<String> get screenshots =>
      ((j['screenshots'] as List?) ?? []).map((e) => absUrl('$e')).toList();
  String get category => '${j['category'] ?? 'Tools'}';
  String get version => '${j['version'] ?? ''}';
  String get size => '${j['size'] ?? ''}';
  String get short => '${j['short'] ?? ''}';
  String get description => '${j['description'] ?? ''}';
  String get developer => '${j['developer'] ?? 'Zain Ullah'}';
  String get packageName => '${j['packageName'] ?? ''}';
  String get minAndroid => '${j['minAndroid'] ?? 'Android 8+'}';
  String get updated => '${j['updated'] ?? ''}';
  String get whatsNew => '${j['whatsNew'] ?? ''}';
  String get permissions => '${j['permissions'] ?? ''}';
  String get sha256 => '${j['sha256'] ?? ''}';
  bool get published => j['published'] != false;
  int get downloads => (j['downloads'] as num?)?.toInt() ?? 0;
  double get rating => (j['rating'] as num?)?.toDouble() ?? 0;
}

class Review {
  final Map<String, dynamic> j;
  Review(this.j);
  String get appId => '${j['appId'] ?? ''}';
  String get name => '${j['name'] ?? ''}';
  int get rating => (j['rating'] as num?)?.toInt() ?? 0;
  String get text => '${j['text'] ?? ''}';
}

class Settings {
  final Map<String, dynamic> j;
  Settings(this.j);
  String s(String k, String d) => (j[k] as String?)?.isNotEmpty == true ? j[k] as String : d;
  String get storeName => s('storeName', 'AppNest');
  String get logo => absUrl(s('logo', '/assets/logo.png'));
  String get tagline => s('tagline',
      'Free Android APK apps by Zain Ullah. Direct download — no account, no ads, verified by owner.');
  String get announcement => s('announcement', '');
  String get supportEmail => s('supportEmail', 'uzain7285@gmail.com');
  String get footerText => s('footerText', 'Free Android APK apps · Direct download · No ads');
  String get officialSite => s('officialSite', 'https://princezain.pages.dev');
  String get ceoName => s('ceoName', 'Zain Ullah');
  String get ceoTitle => s('ceoTitle', 'CEO and Founder');
  String get ceoProfession =>
      s('ceoProfession', 'Software Engineer · Android & Web App Developer');
  String get ceoIntro => s('ceoIntro',
      'I lead AppNest and build simple, fast Android apps. Every app in this store is made by me, and you can download it directly with no account and no ads.');
  String get ceoPhoto => absUrl(s('ceoPhoto', '/assets/ceo.jpg'));
  String get ceoEmail => s('ceoEmail', 'uzain7285@gmail.com');
  String get ceoPhone => s('ceoPhone', '03085801356');
}

class Api {
  static Future<Map<String, dynamic>> getJson(String path, {String? token}) async {
    final r = await http.get(Uri.parse('$kBase$path'), headers: {
      if (token != null) 'authorization': 'Bearer $token',
    }).timeout(const Duration(seconds: 20));
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    if (r.statusCode >= 400) throw Exception(body['error'] ?? 'Error ${r.statusCode}');
    return body;
  }

  static Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> data,
      {String? token}) async {
    final r = await http
        .post(Uri.parse('$kBase$path'),
            headers: {
              'content-type': 'application/json',
              if (token != null) 'authorization': 'Bearer $token',
            },
            body: jsonEncode(data))
        .timeout(const Duration(seconds: 20));
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    if (r.statusCode >= 400) throw Exception(body['error'] ?? 'Error ${r.statusCode}');
    return body;
  }
}

void main() => runApp(const AppNestApp());

class AppNestApp extends StatefulWidget {
  const AppNestApp({super.key});
  @override
  State<AppNestApp> createState() => _AppNestAppState();
}

class _AppNestAppState extends State<AppNestApp> {
  ThemeMode _mode = ThemeMode.dark;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _mode = (p.getString('theme') == 'light')
            ? ThemeMode.light
            : ThemeMode.dark);
      }
    });
  }

  Future<void> _toggleTheme() async {
    final next = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _mode = next);
    final p = await SharedPreferences.getInstance();
    await p.setString('theme', next == ThemeMode.light ? 'light' : 'dark');
  }

  ThemeData _theme(Brightness b) {
    final dark = b == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      scaffoldBackgroundColor: dark ? kNavy : const Color(0xFFF4F5FB),
      colorScheme: ColorScheme.fromSeed(
        seedColor: kPurpleDeep,
        brightness: b,
        surface: dark ? const Color(0xFF121935) : Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
              color: dark ? const Color(0xFF222B4D) : const Color(0xFFE2E5F0)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: kPurpleDeep,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AppNest — Free Android APK Apps',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: _mode,
        home: HomeShell(onToggleTheme: _toggleTheme, isDark: _mode == ThemeMode.dark),
      );
}

// ---------- shared widgets ----------
class VerifiedTick extends StatelessWidget {
  final double size;
  const VerifiedTick({super.key, this.size = 15});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: kBlueTick,
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 1.5),
        ),
        child: Icon(Icons.check, size: size * 0.68, color: Colors.white),
      );
}

class CeoAvatar extends StatelessWidget {
  final String photo;
  final double size;
  final double tick;
  const CeoAvatar({super.key, required this.photo, this.size = 62, this.tick = 15});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                  colors: [kPurple, kPurpleDeep, kCyan],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
            child: ClipOval(
              child: Image.network(photo,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.6),
                  errorBuilder: (_, __, ___) =>
                      Image.asset('assets/ceo.jpg', fit: BoxFit.cover)),
            ),
          ),
          Positioned(right: 1, bottom: 1, child: VerifiedTick(size: tick)),
        ]),
      );
}

class AppIcon extends StatelessWidget {
  final StoreApp app;
  final double size;
  const AppIcon({super.key, required this.app, this.size = 56});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image.network(app.icon,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
                  width: size,
                  height: size,
                  color: kPurpleDeep,
                  alignment: Alignment.center,
                  child: Text(app.name.isEmpty ? 'A' : app.name[0],
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: size * 0.45,
                          fontWeight: FontWeight.bold)),
                )),
      );
}

Widget stars(double rating, {double size = 16}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
          5,
          (i) => Icon(i < rating.round() ? Icons.star : Icons.star_border,
              size: size, color: const Color(0xFFF59E0B))),
    );

Future<void> openUrl(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Could not open link')));
  }
}

// ---------- shell: Store / CEO / Dashboard ----------
class HomeShell extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;
  const HomeShell({super.key, required this.onToggleTheme, required this.isDark});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  List<StoreApp> _apps = [];
  List<Review> _reviews = [];
  Settings _settings = Settings({});
  Set<String> _favs = {};
  bool _loading = true;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    try {
      final p = await SharedPreferences.getInstance();
      final data = await Api.getJson('/api/apps');
      if (!mounted) return;
      setState(() {
        _apps = ((data['apps'] as List?) ?? [])
            .map((e) => StoreApp(Map<String, dynamic>.from(e as Map)))
            .where((a) => a.published)
            .toList();
        _reviews = ((data['reviews'] as List?) ?? [])
            .map((e) => Review(Map<String, dynamic>.from(e as Map)))
            .toList();
        _settings = Settings(Map<String, dynamic>.from((data['settings'] as Map?) ?? {}));
        _favs = (p.getStringList('favourites') ?? []).toSet();
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!silent || _apps.isEmpty) _error = 'Internet check karo, phir retry karo.\n$e';
      });
    }
  }

  Future<void> _toggleFav(StoreApp app) async {
    final on = !_favs.contains(app.id);
    setState(() => on ? _favs.add(app.id) : _favs.remove(app.id));
    final p = await SharedPreferences.getInstance();
    await p.setStringList('favourites', _favs.toList());
    try {
      await Api.postJson('/api/favourite/${app.id}', {'on': on});
    } catch (_) {/* local favourite stays */}
  }

  void _openApp(StoreApp app) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => AppDetailPage(
                  app: app,
                  reviews: _reviews.where((r) => r.appId == app.id).toList(),
                  allApps: _apps,
                  isFav: _favs.contains(app.id),
                  onToggleFav: () => _toggleFav(app),
                  onOpenApp: _openApp,
                  onChanged: _load,
                )));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      StorePage(
          apps: _apps,
          reviews: _reviews,
          settings: _settings,
          favs: _favs,
          loading: _loading,
          error: _error,
          onRetry: _load,
          onOpenApp: _openApp,
          onToggleFav: _toggleFav,
          onCeo: () => setState(() => _tab = 1)),
      CeoPage(
          apps: _apps, reviews: _reviews, settings: _settings, onOpenApp: _openApp),
      DashboardPage(settings: _settings, onChanged: _load),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: Row(children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset('assets/logo.png', width: 36, height: 36)),
          const SizedBox(width: 10),
          Text(_settings.storeName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        ]),
        actions: [
          IconButton(
              onPressed: widget.onToggleTheme,
              icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode)),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(
              height: 3,
              decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [kPurple, kCyan]))),
        ),
      ),
      body: _loading && _apps.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Store'),
          NavigationDestination(icon: Icon(Icons.verified_user_outlined), label: 'CEO'),
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
        ],
      ),
    );
  }
}

// ---------- Store ----------
class StorePage extends StatefulWidget {
  final List<StoreApp> apps;
  final List<Review> reviews;
  final Settings settings;
  final Set<String> favs;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;
  final void Function(StoreApp) onOpenApp;
  final void Function(StoreApp) onToggleFav;
  final VoidCallback onCeo;
  const StorePage(
      {super.key,
      required this.apps,
      required this.reviews,
      required this.settings,
      required this.favs,
      required this.loading,
      required this.error,
      required this.onRetry,
      required this.onOpenApp,
      required this.onToggleFav,
      required this.onCeo});
  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  String _query = '';
  String _category = 'All';
  String _sort = 'Newest';

  @override
  Widget build(BuildContext context) {
    if (widget.error != null && widget.apps.isEmpty) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off, size: 56),
          const SizedBox(height: 12),
          Text(widget.error!, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: widget.onRetry, child: const Text('Retry')),
        ]),
      ));
    }
    final cats = ['All', ...{for (final a in widget.apps) a.category}, '♥ Favorites'];
    var list = widget.apps.where((a) {
      final q = _query.toLowerCase();
      final matchQ = q.isEmpty ||
          a.name.toLowerCase().contains(q) ||
          a.category.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q);
      final matchC = _category == 'All' ||
          (_category == '♥ Favorites'
              ? widget.favs.contains(a.id)
              : a.category == _category);
      return matchQ && matchC;
    }).toList();
    if (_sort == 'Most downloaded') list.sort((a, b) => b.downloads - a.downloads);
    if (_sort == 'Highest rated') list.sort((a, b) => b.rating.compareTo(a.rating));
    if (_sort == 'Name A-Z') list.sort((a, b) => a.name.compareTo(b.name));

    final totalDownloads = widget.apps.fold<int>(0, (n, a) => n + a.downloads);
    final avg = widget.reviews.isEmpty
        ? 0.0
        : widget.reviews.fold<int>(0, (n, r) => n + r.rating) / widget.reviews.length;
    final latest = widget.apps.isEmpty ? null : widget.apps.first;
    final s = widget.settings;

    return RefreshIndicator(
      onRefresh: () async => widget.onRetry(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          if (s.announcement.isNotEmpty)
            Card(
                color: kPurpleDeep,
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(s.announcement,
                        style: const TextStyle(color: Colors.white)))),
          // Hero — navy + purple/cyan glow, white pill search (same as web)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: kNavy,
              borderRadius: BorderRadius.circular(24),
              gradient: const RadialGradient(
                  center: Alignment(0.9, -0.9),
                  radius: 1.4,
                  colors: [Color(0xFF3B2A7A), kNavy]),
            ),
            child: Column(children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset('assets/logo.png', width: 84, height: 84)),
              const SizedBox(height: 14),
              Text(s.storeName,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(s.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFC9D2F0), height: 1.4)),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(999)),
                padding: const EdgeInsets.fromLTRB(18, 4, 4, 4),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(color: kNavy),
                      decoration: const InputDecoration(
                        hintText: 'Search apps...',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        filled: false,
                      ),
                    ),
                  ),
                  FilledButton(
                      onPressed: () => setState(() {}), child: const Text('Search')),
                ]),
              ),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _heroStat('${widget.apps.length}', 'Apps'),
                _heroStat('$totalDownloads', 'Downloads'),
                _heroStat(avg == 0 ? 'New' : avg.toStringAsFixed(1), 'Rating'),
                _heroStat('Free', 'No account'),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          if (latest != null)
            Card(
                child: ListTile(
              leading: AppIcon(app: latest, size: 56),
              title: Text('${latest.name} v${latest.version}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  'Latest release · ${latest.whatsNew.isEmpty ? latest.short : latest.whatsNew}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => widget.onOpenApp(latest),
            )),
          const SizedBox(height: 12),
          // CEO strip — small, full details on CEO page
          Card(
              child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CeoAvatar(photo: s.ceoPhoto, size: 62, tick: 15),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('MEET OUR CEO',
                    style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: kPurple)),
                Text(s.ceoName,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                Text('${s.ceoTitle} · ${s.storeName}'),
              ])),
              FilledButton(onPressed: widget.onCeo, child: const Text('View Profile')),
            ]),
          )),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
                children: cats
                    .map((c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: _category == c,
                            selectedColor: kPurpleDeep,
                            labelStyle: TextStyle(
                                color: _category == c ? Colors.white : null),
                            onSelected: (_) => setState(() => _category = c),
                          ),
                        ))
                    .toList()),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Text('All apps (${list.length})',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Spacer(),
            DropdownButton<String>(
              value: _sort,
              underline: const SizedBox(),
              items: const ['Newest', 'Most downloaded', 'Highest rated', 'Name A-Z']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _sort = v ?? 'Newest'),
            ),
          ]),
          if (list.isEmpty)
            const Padding(
                padding: EdgeInsets.all(32),
                child: Text('No apps found. Search change karke dekho.',
                    textAlign: TextAlign.center)),
          ...list.map((a) => _appCard(context, a)),
          const SizedBox(height: 20),
          Text('${s.storeName} — ${s.footerText}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
          TextButton(
              onPressed: () => openUrl(context, s.officialSite),
              child: const Text('Official site: princezain.pages.dev')),
        ],
      ),
    );
  }

  Widget _heroStat(String v, String l) => Column(children: [
        Text(v,
            style: const TextStyle(
                color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
        Text(l, style: const TextStyle(color: Color(0xFF9AA6C6), fontSize: 12)),
      ]);

  Widget _appCard(BuildContext context, StoreApp a) {
    final fav = widget.favs.contains(a.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => widget.onOpenApp(a),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppIcon(app: a),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(a.name,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold))),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => widget.onToggleFav(a),
                  icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                      color: fav ? const Color(0xFFDB2777) : null),
                ),
              ]),
              Text(a.category, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Row(children: [
                stars(a.rating),
                const SizedBox(width: 6),
                Text(a.rating == 0 ? 'No ratings yet' : a.rating.toStringAsFixed(1)),
              ]),
              const SizedBox(height: 6),
              Text(a.short.isEmpty ? a.description : a.short,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                    child: Text(
                        'v${a.version} · ${a.size} · ${a.downloads} downloads',
                        style: Theme.of(context).textTheme.bodySmall)),
                FilledButton(
                    onPressed: () => widget.onOpenApp(a),
                    child: const Text('Download')),
              ]),
            ])),
          ]),
        ),
      ),
    );
  }
}

// ---------- App detail ----------
class AppDetailPage extends StatefulWidget {
  final StoreApp app;
  final List<Review> reviews;
  final List<StoreApp> allApps;
  final bool isFav;
  final VoidCallback onToggleFav;
  final void Function(StoreApp) onOpenApp;
  final VoidCallback onChanged;
  const AppDetailPage(
      {super.key,
      required this.app,
      required this.reviews,
      required this.allApps,
      required this.isFav,
      required this.onToggleFav,
      required this.onOpenApp,
      required this.onChanged});
  @override
  State<AppDetailPage> createState() => _AppDetailPageState();
}

class _AppDetailPageState extends State<AppDetailPage> {
  late bool _fav = widget.isFav;
  int _myRating = 5;
  final _name = TextEditingController();
  final _text = TextEditingController();
  bool _posting = false;

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _download() async {
    // /api/download/<id> counts the download, then redirects to the APK
    // (GitHub Release / KV) — direct download, user stays in AppNest flow.
    await openUrl(context, '$kBase/api/download/${widget.app.id}');
    widget.onChanged();
  }

  Future<void> _postReview() async {
    if (_name.text.trim().isEmpty || _text.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name aur review likho')));
      return;
    }
    setState(() => _posting = true);
    try {
      await Api.postJson('/api/reviews', {
        'appId': widget.app.id,
        'name': _name.text.trim(),
        'rating': _myRating,
        'text': _text.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Review posted ✓')));
      widget.onChanged();
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.app;
    final related = widget.allApps.where((x) => x.id != a.id).take(3).toList();
    return Scaffold(
      appBar: AppBar(title: Text(a.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppIcon(app: a, size: 96),
          const SizedBox(width: 16),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.name,
                style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
            Text('${a.developer} · ${a.category}'),
            if (a.packageName.isNotEmpty)
              Text(a.packageName, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Row(children: [
              stars(a.rating, size: 19),
              const SizedBox(width: 6),
              Text(a.rating == 0
                  ? 'No ratings yet'
                  : '${a.rating.toStringAsFixed(1)} (${widget.reviews.length} reviews)'),
            ]),
            const Row(children: [
              Icon(Icons.verified, size: 16, color: Color(0xFF047857)),
              SizedBox(width: 4),
              Text('Verified by owner',
                  style: TextStyle(color: Color(0xFF047857))),
            ]),
          ])),
        ]),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: FilledButton.icon(
            onPressed: _download,
            icon: const Icon(Icons.download),
            label: Text('Download APK${a.size.isEmpty ? '' : ' (${a.size})'}',
                style: const TextStyle(fontSize: 16)),
          )),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () {
              setState(() => _fav = !_fav);
              widget.onToggleFav();
            },
            icon: Icon(_fav ? Icons.favorite : Icons.favorite_border,
                color: _fav ? const Color(0xFFDB2777) : null),
            label: Text(_fav ? 'Saved' : 'Save'),
          ),
        ]),
        const SizedBox(height: 16),
        Card(
            child: Padding(
          padding: const EdgeInsets.all(14),
          child: Wrap(spacing: 22, runSpacing: 12, children: [
            _stat('${a.downloads}', 'Downloads'),
            _stat(a.rating == 0 ? 'New' : a.rating.toStringAsFixed(1), 'Rating'),
            _stat(a.size, 'Size'),
            _stat(a.minAndroid, 'Android'),
            _stat('v${a.version}', 'Version'),
            _stat(a.category, 'Category'),
          ]),
        )),
        if (a.screenshots.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text('Preview pictures',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SizedBox(
            height: 300,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: a.screenshots.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                        child: InteractiveViewer(
                            child: Image.network(a.screenshots[i])))),
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(a.screenshots[i],
                        width: 150, height: 300, fit: BoxFit.cover)),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text('About this app',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(a.description, style: const TextStyle(height: 1.5)),
        if (a.whatsNew.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text("What's new", style: TextStyle(fontWeight: FontWeight.bold)),
          Text(a.whatsNew),
        ],
        const SizedBox(height: 16),
        Card(
            child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('App info', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _info('Developer', a.developer),
            _info('Package', a.packageName),
            _info('Version', a.version),
            _info('Size', a.size),
            _info('Updated', a.updated),
            _info('Permissions', a.permissions),
            if (a.sha256.isNotEmpty) _info('SHA-256', a.sha256),
          ]),
        )),
        const SizedBox(height: 16),
        const Card(
            child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
              'How to install: Download APK, phir phone settings mein "Install unknown apps" allow karke install karo.'),
        )),
        const SizedBox(height: 22),
        const Text('Ratings & reviews',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (widget.reviews.isEmpty) const Text('No reviews yet — pehla review tum do.'),
        ...widget.reviews.reversed.map((r) => Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(r.name.isEmpty ? '?' : r.name[0])),
                title: Row(children: [
                  Expanded(child: Text(r.name)),
                  stars(r.rating.toDouble(), size: 14),
                ]),
                subtitle: Text(r.text),
              ),
            )),
        const SizedBox(height: 16),
        const Text('Write a review', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
            children: List.generate(
                5,
                (i) => IconButton(
                      onPressed: () => setState(() => _myRating = i + 1),
                      icon: Icon(i < _myRating ? Icons.star : Icons.star_border,
                          color: const Color(0xFFF59E0B), size: 30),
                    ))),
        TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Your name')),
        const SizedBox(height: 10),
        TextField(
            controller: _text,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Review')),
        const SizedBox(height: 12),
        FilledButton(
            onPressed: _posting ? null : _postReview,
            child: Text(_posting ? 'Posting...' : 'Publish review')),
        if (related.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('More apps you may like',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          ...related.map((x) => Card(
                child: ListTile(
                  leading: AppIcon(app: x, size: 48),
                  title: Text(x.name),
                  subtitle: Text('${x.category} · v${x.version}'),
                  trailing: stars(x.rating, size: 14),
                  onTap: () => widget.onOpenApp(x),
                ),
              )),
        ],
      ]),
    );
  }

  Widget _stat(String v, String l) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(v.isEmpty ? '—' : v,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(l, style: Theme.of(context).textTheme.bodySmall),
      ]);

  Widget _info(String k, String v) => v.isEmpty
      ? const SizedBox()
      : Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 110, child: Text(k)),
            Expanded(child: SelectableText(v)),
          ]),
        );
}

// ---------- CEO ----------
class CeoPage extends StatelessWidget {
  final List<StoreApp> apps;
  final List<Review> reviews;
  final Settings settings;
  final void Function(StoreApp) onOpenApp;
  const CeoPage(
      {super.key,
      required this.apps,
      required this.reviews,
      required this.settings,
      required this.onOpenApp});

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final totalDownloads = apps.fold<int>(0, (n, a) => n + a.downloads);
    final avg = reviews.isEmpty
        ? 0.0
        : reviews.fold<int>(0, (n, r) => n + r.rating) / reviews.length;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 28), children: [
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          Container(
            height: 152,
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: kNavy,
              gradient: RadialGradient(
                  center: Alignment(0.9, -0.9),
                  radius: 1.5,
                  colors: [Color(0xFF3B2A7A), kNavy]),
            ),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.asset('assets/logo.png', width: 34, height: 34)),
                  const SizedBox(width: 8),
                  Text(s.storeName,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.white54),
                        borderRadius: BorderRadius.circular(999)),
                    child: const Text('OFFICIAL PROFILE',
                        style: TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ]),
          ),
          Transform.translate(
            offset: const Offset(0, -62),
            child: CeoAvatar(photo: s.ceoPhoto, size: 140, tick: 24),
          ),
          Transform.translate(
            offset: const Offset(0, -48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(children: [
                Text(s.ceoName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.bold)),
                Text('${s.ceoTitle} · ${s.storeName}',
                    style: const TextStyle(
                        color: kPurple, fontWeight: FontWeight.w600, fontSize: 16)),
                Text(s.ceoProfession, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(s.ceoIntro,
                    textAlign: TextAlign.center,
                    style: const TextStyle(height: 1.5)),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: const [
                  Chip(label: Text('Android apps')),
                  Chip(label: Text('Web apps')),
                  Chip(label: Text('Free APK downloads')),
                  Chip(label: Text('No ads')),
                ]),
                const SizedBox(height: 18),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  FilledButton.icon(
                      onPressed: () => openUrl(context, 'mailto:${s.ceoEmail}'),
                      icon: const Icon(Icons.email_outlined),
                      label: const Text('Email the CEO')),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                      onPressed: () => openUrl(context, 'tel:${s.ceoPhone}'),
                      icon: const Icon(Icons.call_outlined),
                      label: const Text('Call')),
                ]),
                const SizedBox(height: 20),
                Wrap(spacing: 12, runSpacing: 12, children: [
                  _tile(context, '${apps.length}', 'Apps published'),
                  _tile(context, '$totalDownloads', 'Total downloads'),
                  _tile(context, avg == 0 ? 'New' : avg.toStringAsFixed(1),
                      'Average rating'),
                  _tile(context, '${reviews.length}', 'Reviews'),
                ]),
              ]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Card(
          child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Professional details',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _row('Full name', s.ceoName),
          _row('Role', s.ceoTitle),
          _row('Profession', 'Software Engineer'),
          _row('Store', s.storeName),
          _row('Developer status', 'Verified developer'),
          _row('Contact email', s.ceoEmail),
          _row('Phone', s.ceoPhone),
          _row('Official site', s.officialSite),
        ]),
      )),
      const SizedBox(height: 16),
      const Text('Apps by Zain Ullah',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      ...apps.map((a) => Card(
            child: ListTile(
              leading: AppIcon(app: a, size: 52),
              title: Text(a.name),
              subtitle: Text('${a.category} · v${a.version}'),
              trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    stars(a.rating, size: 13),
                    Text('${a.downloads} downloads',
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
              onTap: () => onOpenApp(a),
            ),
          )),
    ]);
  }

  Widget _tile(BuildContext context, String v, String l) => Container(
        width: 140,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Text(v,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          Text(l, textAlign: TextAlign.center),
        ]),
      );

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 140, child: Text(k)),
          Expanded(child: SelectableText(v)),
        ]),
      );
}

// ---------- Dashboard (owner login) ----------
class DashboardPage extends StatefulWidget {
  final Settings settings;
  final VoidCallback onChanged;
  const DashboardPage({super.key, required this.settings, required this.onChanged});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Email intentionally NOT prefilled — manual entry (owner's rule).
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPass = false;
  bool _busy = false;
  String? _token;
  Map<String, dynamic>? _admin;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final t = p.getString('adminToken');
      if (t != null && t.isNotEmpty) {
        _token = t;
        _loadAdmin();
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _msg('Email aur password likho');
      return;
    }
    setState(() => _busy = true);
    try {
      final r = await Api.postJson('/api/login',
          {'email': _email.text.trim(), 'password': _password.text});
      _token = '${r['token']}';
      final p = await SharedPreferences.getInstance();
      await p.setString('adminToken', _token!);
      await _loadAdmin();
    } catch (e) {
      _msg('$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadAdmin() async {
    try {
      final data = await Api.getJson('/api/admin', token: _token);
      if (mounted) setState(() => _admin = data);
    } catch (_) {
      if (mounted) {
        setState(() {
          _token = null;
          _admin = null;
        });
        _msg('Session khatam, dobara login karo');
      }
    }
  }

  Future<void> _logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('adminToken');
    setState(() {
      _token = null;
      _admin = null;
      _password.clear();
    });
  }

  void _msg(String m) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }
  }

  Future<void> _togglePublish(StoreApp a) async {
    try {
      await Api.postJson('/api/apps/${a.id}/toggle', {}, token: _token);
      await _loadAdmin();
      widget.onChanged();
    } catch (e) {
      _msg('$e');
    }
  }

  Future<void> _deleteReview(String id) async {
    try {
      final r = await http.delete(Uri.parse('$kBase/api/reviews/$id'),
          headers: {'authorization': 'Bearer $_token'});
      if (r.statusCode >= 400) throw Exception('Delete failed');
      await _loadAdmin();
      widget.onChanged();
    } catch (e) {
      _msg('$e');
    }
  }

  Future<void> _changeLogin() async {
    final email = TextEditingController();
    final pass = TextEditingController();
    final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Login info change karo'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'New email')),
                const SizedBox(height: 10),
                TextField(
                    controller: pass,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'New password')),
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Save')),
              ],
            ));
    if (ok != true) return;
    try {
      final r = await Api.postJson('/api/change-login',
          {'email': email.text.trim(), 'password': pass.text},
          token: _token);
      _token = '${r['token']}';
      final p = await SharedPreferences.getInstance();
      await p.setString('adminToken', _token!);
      _msg('Login change ho gaya, database mein save hai');
    } catch (e) {
      _msg('$e');
    }
  }

  Future<void> _storeDetail() async {
    final s = widget.settings;
    final name = TextEditingController(text: s.storeName);
    final tagline = TextEditingController(text: s.tagline);
    final announcement = TextEditingController(text: s.announcement);
    final ceoName = TextEditingController(text: s.ceoName);
    final ceoIntro = TextEditingController(text: s.ceoIntro);
    final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Store Detail'),
              content: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Store name')),
                const SizedBox(height: 10),
                TextField(
                    controller: tagline,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Tagline')),
                const SizedBox(height: 10),
                TextField(
                    controller: announcement,
                    decoration: const InputDecoration(
                        labelText: 'Announcement (khali = hide)')),
                const SizedBox(height: 10),
                TextField(
                    controller: ceoName,
                    decoration: const InputDecoration(labelText: 'CEO name')),
                const SizedBox(height: 10),
                TextField(
                    controller: ceoIntro,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'CEO intro')),
                const SizedBox(height: 8),
                const Text(
                    'Logo / CEO photo upload web dashboard se hota hai, yahan details edit hoti hain.',
                    style: TextStyle(fontSize: 12)),
              ])),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Save')),
              ],
            ));
    if (ok != true) return;
    try {
      await Api.postJson(
          '/api/settings',
          {
            'storeName': name.text.trim(),
            'tagline': tagline.text.trim(),
            'announcement': announcement.text.trim(),
            'ceoName': ceoName.text.trim(),
            'ceoIntro': ceoIntro.text.trim(),
          },
          token: _token);
      _msg('Store Detail save ho gaya');
      widget.onChanged();
    } catch (e) {
      _msg('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_token == null || _admin == null) return _loginView(context);
    final admin = _admin!;
    final apps = ((admin['apps'] as List?) ?? [])
        .map((e) => StoreApp(Map<String, dynamic>.from(e as Map)))
        .toList();
    final reviews = ((admin['reviews'] as List?) ?? [])
        .map((e) => Review(Map<String, dynamic>.from(e as Map)))
        .toList();
    final s = widget.settings;
    return RefreshIndicator(
      onRefresh: _loadAdmin,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 28), children: [
        Card(
            color: kNavy,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                CeoAvatar(photo: s.ceoPhoto, size: 54, tick: 13),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(s.ceoName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      Text('${s.ceoTitle} · Owner dashboard',
                          style: const TextStyle(color: Color(0xFFC9D2F0))),
                    ])),
                IconButton(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout, color: Colors.white)),
              ]),
            )),
        const SizedBox(height: 14),
        Wrap(spacing: 12, runSpacing: 12, children: [
          _kpi(context, '${apps.where((a) => a.published).length}', 'Published apps'),
          _kpi(context, '${admin['totalDownloads'] ?? 0}', 'Total downloads'),
          _kpi(context, '${admin['weekDownloads'] ?? 0}', 'Downloads (7 days)'),
          _kpi(
              context,
              (admin['avgRating'] as num?) == null ||
                      (admin['avgRating'] as num) == 0
                  ? '0.0 ★'
                  : '${(admin['avgRating'] as num).toStringAsFixed(1)} ★',
              'Avg rating'),
          _kpi(context, '${admin['totalReviews'] ?? 0}', 'Reviews'),
          _kpi(context, admin['persistent'] == true ? 'Live' : 'Memory',
              'Database'),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: FilledButton.icon(
                  onPressed: _storeDetail,
                  icon: const Icon(Icons.storefront_outlined),
                  label: const Text('Store Detail'))),
          const SizedBox(width: 10),
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: _changeLogin,
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('Login change'))),
        ]),
        const SizedBox(height: 10),
        OutlinedButton.icon(
            onPressed: () => openUrl(context, '$kBase/#dashboard'),
            icon: const Icon(Icons.open_in_browser),
            label: const Text('Add / Edit App — web dashboard')),
        const SizedBox(height: 22),
        const Text('Your Apps',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...apps.map((a) => Card(
              child: ListTile(
                leading: AppIcon(app: a, size: 48),
                title: Text(a.name),
                subtitle: Text(
                    'v${a.version} · ${a.downloads} downloads · ${a.published ? 'Published' : 'Draft'}'),
                trailing: TextButton(
                    onPressed: () => _togglePublish(a),
                    child: Text(a.published ? 'Unpublish' : 'Publish')),
              ),
            )),
        const SizedBox(height: 22),
        const Text('Recent reviews',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (reviews.isEmpty) const Text('No reviews yet.'),
        ...reviews.reversed.take(20).map((r) => Card(
              child: ListTile(
                title: Row(children: [
                  Expanded(child: Text('${r.name} · ${r.appId}')),
                  stars(r.rating.toDouble(), size: 13),
                ]),
                subtitle: Text(r.text),
                trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteReview('${r.j['id'] ?? ''}')),
              ),
            )),
      ]),
    );
  }

  Widget _kpi(BuildContext context, String v, String l) => SizedBox(
        width: (MediaQuery.of(context).size.width - 56) / 2,
        child: Card(
            child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(v,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold, color: kPurple)),
          ]),
        )),
      );

  Widget _loginView(BuildContext context) {
    final s = widget.settings;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset('assets/logo.png', width: 64, height: 64)),
              const SizedBox(height: 14),
              const Text('Admin Login',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text('Owner only — ${s.storeName} dashboard'),
              const SizedBox(height: 20),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                    labelText: 'Email', hintText: 'Admin email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: !_showPass,
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _showPass = !_showPass),
                    icon: Icon(
                        _showPass ? Icons.visibility_off : Icons.visibility),
                  ),
                ),
                onSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      onPressed: _busy ? null : _login,
                      child: Text(_busy ? 'Login ho raha hai...' : 'Login'))),
            ]),
          ),
        ),
      ),
    );
  }
}
