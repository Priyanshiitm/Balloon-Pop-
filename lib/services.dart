import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved settings and stars.
class Store {
  static SharedPreferences? _p;

  static Future<void> init() async {
    try {
      _p = await SharedPreferences.getInstance();
    } catch (_) {}
  }

  static int get stars => _p?.getInt('stars') ?? 0;
  static Future<void> addStars(int n) async {
    await _p?.setInt('stars', stars + n);
  }

  static Future<void> resetStars() async {
    await _p?.setInt('stars', 0);
  }

  static bool get hindi => _p?.getBool('hindi') ?? true;
  static set hindi(bool v) => _p?.setBool('hindi', v);

  static bool get sound => _p?.getBool('sound') ?? true;
  static set sound(bool v) => _p?.setBool('sound', v);

  static bool get voice => _p?.getBool('voice') ?? true;
  static set voice(bool v) => _p?.setBool('voice', v);
}

/// Short sound effects (pop, ding, boop, star, win).
class Sfx {
  static final List<AudioPlayer> _pool = [];
  static int _i = 0;

  static Future<void> init() async {
    for (var k = 0; k < 4; k++) {
      final p = AudioPlayer();
      try {
        await p.setPlayerMode(PlayerMode.lowLatency);
        await p.setReleaseMode(ReleaseMode.stop);
      } catch (_) {}
      _pool.add(p);
    }
  }

  static Future<void> play(String name) async {
    if (!Store.sound || _pool.isEmpty) return;
    final p = _pool[_i % _pool.length];
    _i++;
    try {
      await p.stop();
      await p.play(AssetSource('sounds/$name.wav'));
    } catch (_) {}
  }
}

/// Talking voice using the phone's own text-to-speech (works offline).
class Voice {
  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;
  static String? _lang;

  static Future<void> init() async {
    try {
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.25);
      await _tts.setVolume(1.0);
      _ready = true;
    } catch (_) {}
  }

  static Future<void> say(String text, {bool english = false}) async {
    if (!_ready || !Store.voice || text.isEmpty) return;
    final want = (english || !Store.hindi) ? 'en-IN' : 'hi-IN';
    try {
      if (_lang != want) {
        final res = await _tts.setLanguage(want);
        if (res != 1 && want == 'en-IN') {
          await _tts.setLanguage('en-US');
        }
        _lang = want;
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }
}

/// AdMob, set up for a children's app (Google Play Families policy):
/// child-directed, G-rated, non-personalised ads only.
class Ads {
  // Real IDs come from GitHub secrets at build time; Google test IDs otherwise.
  static const _bannerEnv = String.fromEnvironment('BANNER_ID');
  static const _interEnv = String.fromEnvironment('INTERSTITIAL_ID');
  static String get bannerId => _bannerEnv.isNotEmpty
      ? _bannerEnv
      : 'ca-app-pub-3940256099942544/6300978111';
  static String get interId => _interEnv.isNotEmpty
      ? _interEnv
      : 'ca-app-pub-3940256099942544/1033173712';

  static const AdRequest req = AdRequest(nonPersonalizedAds: true);
  static bool ready = false;
  static InterstitialAd? _inter;
  static int _rounds = 0;

  static Future<void> init() async {
    try {
      await MobileAds.instance.updateRequestConfiguration(RequestConfiguration(
        tagForChildDirectedTreatment: TagForChildDirectedTreatment.yes,
        tagForUnderAgeOfConsent: TagForUnderAgeOfConsent.yes,
        maxAdContentRating: MaxAdContentRating.g,
      ));
      await MobileAds.instance.initialize();
      ready = true;
      _loadInter();
    } catch (e) {
      debugPrint('Ads init failed: $e');
    }
  }

  static void _loadInter() {
    InterstitialAd.load(
      adUnitId: interId,
      request: req,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _inter = ad,
        onAdFailedToLoad: (err) => _inter = null,
      ),
    );
  }

  static void roundFinished() => _rounds++;

  /// Called when the child goes back to the home screen.
  /// Shows a full-screen ad at most once every 3 finished rounds.
  static void maybeShowInterstitial() {
    if (_rounds < 3) return;
    final ad = _inter;
    if (ad == null) return;
    _rounds = 0;
    _inter = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadInter();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        _loadInter();
      },
    );
    ad.show();
  }
}

/// Small banner ad, shown only on the home screen.
class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key});

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    if (!Ads.ready) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _ad == null) _load();
      });
      return;
    }
    _ad = BannerAd(
      adUnitId: Ads.bannerId,
      size: AdSize.banner,
      request: Ads.req,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
          _ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox(height: 50);
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
