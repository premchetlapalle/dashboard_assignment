import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/crypto_model.dart';
import '../models/news_model.dart';
import '../models/weather_model.dart';
import '../repository/repository.dart';
import '../services/cache_service.dart';
import '../services/connectivity_service.dart';
import 'crypto_screen.dart';
import 'news_screen.dart';
import 'weather_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _pageController = PageController();
  final DashboardRepository repository = DashboardRepository();

  Timer? rotationTimer;
  Timer? retryTimer;
  StreamSubscription<List<ConnectivityResult>>? internetSubscription;

  int currentIndex = 0;

  bool isPlaying = true;
  bool isFullscreen = false;
  bool isOffline = false;
  bool _firstConnectivityEvent = true;

  bool cryptoLoading = true;
  bool weatherLoading = true;
  bool newsLoading = true;

  bool cryptoAvailable = true;
  bool weatherAvailable = true;
  bool newsAvailable = true;

  String? cryptoError;
  String? weatherError;
  String? newsError;

  List<CryptoModel> cryptoList = [];
  WeatherModel? weather;
  List<NewsModel> newsList = [];

  @override
  void initState() {
    super.initState();
    initDashboard();
    startRotation();
    startRetry();
    listenInternet();
  }

  Future<void> initDashboard() async {
    await loadCache();
    await fetchAllData();
  }

  Future<void> loadCache() async {
    final cryptoCache = await CacheService.getData('crypto_cache');
    final weatherCache = await CacheService.getData('weather_cache');
    final newsCache = await CacheService.getData('news_cache');

    if (cryptoCache != null) {
      cryptoList =
          (cryptoCache as List).map((e) => CryptoModel.fromJson(e)).toList();
      cryptoLoading = false;
    }

    if (weatherCache != null) {
      weather = WeatherModel.fromJson({
        'current_weather': weatherCache,
      });
      weatherLoading = false;
    }

    if (newsCache != null) {
      newsList =
          (newsCache as List).map((e) => NewsModel.fromJson(e)).toList();
      newsLoading = false;
    }

    if (!mounted) return;
    setState(() {});
  }

  Future<void> saveCryptoCache() async {
    await CacheService.saveData(
      key: 'crypto_cache',
      data: cryptoList.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> saveWeatherCache() async {
    if (weather == null) return;

    await CacheService.saveData(
      key: 'weather_cache',
      data: weather!.toJson(),
    );
  }

  Future<void> saveNewsCache() async {
    await CacheService.saveData(
      key: 'news_cache',
      data: newsList.map((e) => e.toJson()).toList(),
    );
  }

  void listenInternet() {
    internetSubscription =
        ConnectivityService.connectivityStream.listen((result) {
          final offline = result.contains(ConnectivityResult.none);

          if (!mounted) return;

          if (_firstConnectivityEvent) {
            _firstConnectivityEvent = false;

            setState(() {
              isOffline = offline;
            });

            return;
          }

          if (offline && !isOffline) {
            showOfflinePopup();
          }

          setState(() {
            isOffline = offline;
          });

          if (!offline) {
            fetchAllData();
          }
        });
  }

  void showOfflinePopup() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Internet is off. Showing last available data.'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Future<void> fetchAllData() async {
    await Future.wait([
      fetchCrypto(),
      fetchWeather(),
      fetchNews(),
    ]);
  }

  Future<void> fetchCrypto() async {
    try {
      if (mounted) {
        setState(() {
          cryptoLoading = cryptoList.isEmpty;
          cryptoError = null;
        });
      }

      final data = await repository.getCryptos();

      if (!mounted) return;

      setState(() {
        cryptoList = data.take(10).toList();
        cryptoAvailable = true;
        cryptoLoading = false;
        cryptoError = null;
      });

      await saveCryptoCache();
    } catch (e) {
      final online = await ConnectivityService.hasInternet();

      if (!mounted) return;

      setState(() {
        cryptoLoading = false;
        cryptoError = 'Failed to load crypto data';
        cryptoAvailable = online ? false : cryptoList.isNotEmpty;
      });

      if (online) {
        skipFailedScreen(0);
      }
    }
  }

  Future<void> fetchWeather() async {
    try {
      if (mounted) {
        setState(() {
          weatherLoading = weather == null;
          weatherError = null;
        });
      }

      final data = await repository.getWeather();

      if (!mounted) return;

      setState(() {
        weather = data;
        weatherAvailable = true;
        weatherLoading = false;
        weatherError = null;
      });

      await saveWeatherCache();
    } catch (e) {
      final online = await ConnectivityService.hasInternet();

      if (!mounted) return;

      setState(() {
        weatherLoading = false;
        weatherError = 'Failed to load weather data';
        weatherAvailable = online ? false : weather != null;
      });

      if (online) {
        skipFailedScreen(1);
      }
    }
  }

  Future<void> fetchNews() async {
    try {
      if (mounted) {
        setState(() {
          newsLoading = newsList.isEmpty;
          newsError = null;
        });
      }

      final data = await repository.getNews();

      if (!mounted) return;

      setState(() {
        newsList = data.take(10).toList();
        newsAvailable = true;
        newsLoading = false;
        newsError = null;
      });

      await saveNewsCache();
    } catch (e) {
      final online = await ConnectivityService.hasInternet();

      if (!mounted) return;

      setState(() {
        newsLoading = false;
        newsError = 'Failed to load news data';
        newsAvailable = online ? false : newsList.isNotEmpty;
      });

      if (online) {
        skipFailedScreen(2);
      }
    }
  }

  List<int> get activeScreens {
    final list = <int>[];

    if (cryptoAvailable || cryptoList.isNotEmpty) list.add(0);
    if (weatherAvailable || weather != null) list.add(1);
    if (newsAvailable || newsList.isNotEmpty) list.add(2);

    return list;
  }

  void skipFailedScreen(int failedIndex) {
    if (currentIndex == failedIndex && !isOffline) {
      nextScreen();
    }
  }

  void startRotation() {
    rotationTimer?.cancel();

    rotationTimer = Timer.periodic(
      const Duration(seconds: 15),
          (_) {
        if (isPlaying) {
          nextScreen();
        }
      },
    );
  }

  void startRetry() {
    retryTimer?.cancel();

    retryTimer = Timer.periodic(
      const Duration(seconds: 30),
          (_) {
        if (!cryptoAvailable) fetchCrypto();
        if (!weatherAvailable) fetchWeather();
        if (!newsAvailable) fetchNews();
      },
    );
  }

  void nextScreen() {
    final screens = activeScreens;
    if (screens.isEmpty) return;

    final currentPosition = screens.indexOf(currentIndex);

    final nextPosition =
    currentPosition == -1 ? 0 : (currentPosition + 1) % screens.length;

    moveToScreen(screens[nextPosition]);
  }

  void previousScreen() {
    final screens = activeScreens;
    if (screens.isEmpty) return;

    final currentPosition = screens.indexOf(currentIndex);

    final previousPosition = currentPosition == -1
        ? 0
        : (currentPosition - 1 + screens.length) % screens.length;

    moveToScreen(screens[previousPosition]);
  }

  void moveToScreen(int index) {
    if (!mounted) return;

    setState(() {
      currentIndex = index;
    });

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  void playPause() {
    setState(() {
      isPlaying = !isPlaying;
    });
  }

  void toggleFullscreen() {
    setState(() {
      isFullscreen = !isFullscreen;
    });

    SystemChrome.setEnabledSystemUIMode(
      isFullscreen ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  @override
  void dispose() {
    rotationTimer?.cancel();
    retryTimer?.cancel();
    internetSubscription?.cancel();
    _pageController.dispose();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff101828),
      body: SafeArea(
        child: Column(
          children: [
            _header(),

            if (isOffline)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 7),
                color: Colors.redAccent,
                child: const Text(
                  'Offline - Showing last available data',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  CryptoScreen(
                    isLoading: cryptoLoading,
                    errorMessage: cryptoError,
                    cryptoList: cryptoList,
                    onRetry: fetchCrypto,
                  ),
                  WeatherScreen(
                    isLoading: weatherLoading,
                    errorMessage: weatherError,
                    weather: weather,
                    onRetry: fetchWeather,
                  ),
                  NewsScreen(
                    isLoading: newsLoading,
                    errorMessage: newsError,
                    newsList: newsList,
                    onRetry: fetchNews,
                  ),
                ],
              ),
            ),

            if (!isFullscreen) _bottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          const Spacer(),
          const Text(
            'Live Dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: toggleFullscreen,
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xff1D2939),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: Icon(
                isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomControls() {
    return Container(
      margin: const EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: 10,
        top: 6,
      ),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xff111827),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _controlButton(
            icon: Icons.arrow_back_ios_new,
            text: 'Prev',
            onTap: previousScreen,
          ),
          const SizedBox(width: 8),
          _controlButton(
            icon: isPlaying ? Icons.pause : Icons.play_arrow,
            text: isPlaying ? 'Pause' : 'Play',
            onTap: playPause,
          ),
          const SizedBox(width: 8),
          _controlButton(
            icon: Icons.arrow_forward_ios,
            text: 'Next',
            onTap: nextScreen,
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: const Color(0xff1D2939),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 15,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}