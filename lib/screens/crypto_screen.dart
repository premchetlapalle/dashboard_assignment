import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/crypto_model.dart';

class CryptoScreen extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final List<CryptoModel> cryptoList;
  final VoidCallback onRetry;

  const CryptoScreen({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.cryptoList,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const _LoadingView(title: 'Loading Crypto Market...');
    }

    if (errorMessage != null && cryptoList.isEmpty) {
      return _ErrorView(
        message: errorMessage!,
        onRetry: onRetry,
      );
    }

    if (cryptoList.isEmpty) {
      return const _EmptyView(message: 'No crypto data available');
    }

    final totalMarketCap = cryptoList.fold<double>(
      0,
          (sum, item) => sum + item.marketCap,
    );

    final totalVolume = cryptoList.fold<double>(
      0,
          (sum, item) => sum + item.totalVolume,
    );

    final btc = cryptoList.firstWhere(
          (e) => e.symbol.toLowerCase() == 'btc',
      orElse: () => cryptoList.first,
    );

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TotalMarketCard(
            totalMarketCap: totalMarketCap,
            btcChange: btc.priceChangePercentage24h,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  title: 'Market Cap',
                  value: '\$${_formatCompact(totalMarketCap)}',
                  icon: Icons.show_chart,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatCard(
                  title: '24h Volume',
                  value: '\$${_formatCompact(totalVolume)}',
                  icon: Icons.bar_chart,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  title: 'BTC Change',
                  value: '${btc.priceChangePercentage24h.toStringAsFixed(2)}%',
                  icon: Icons.pie_chart,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatCard(
                  title: 'Active Coins',
                  value: cryptoList.length.toString(),
                  icon: Icons.monetization_on_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Top Coins',
                  style: TextStyle(
                    color: Color(0xffF8FAFC),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'See All',
                style: TextStyle(
                  color: Color(0xffA855F7),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    '#',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Coin',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Price',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '24h',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: cryptoList.length,
              itemBuilder: (context, index) {
                return _CoinRow(
                  crypto: cryptoList[index],
                  index: index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static String _formatCompact(double value) {
    if (value >= 1000000000000) {
      return '${(value / 1000000000000).toStringAsFixed(2)}T';
    } else if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(2)}B';
    } else if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(2)}K';
    }

    return value.toStringAsFixed(2);
  }
}

class _TotalMarketCard extends StatelessWidget {
  final double totalMarketCap;
  final double btcChange;

  const _TotalMarketCard({
    required this.totalMarketCap,
    required this.btcChange,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = btcChange >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff312E81),
            Color(0xff4C1D95),
            Color(0xff1E1B4B),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -14,
            child: Icon(
              Icons.currency_bitcoin,
              color: Colors.white.withOpacity(0.06),
              size: 95,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Market Cap',
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${CryptoScreen._formatCompact(totalMarketCap)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${isPositive ? '▲' : '▼'} ${btcChange.abs().toStringAsFixed(2)}% (24h)',
                style: TextStyle(
                  color: isPositive
                      ? const Color(0xff22C55E)
                      : const Color(0xffEF4444),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MiniStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff101B33),
            Color(0xff0F172A),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            child: Icon(
              icon,
              color: const Color(0xffA855F7),
              size: 28,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xffF8FAFC),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoinRow extends StatelessWidget {
  final CryptoModel crypto;
  final int index;

  const _CoinRow({
    required this.crypto,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = crypto.priceChangePercentage24h >= 0;
    final isTop3 = index < 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isTop3
              ? const [
            Color(0xff263548),
            Color(0xff1E293B),
          ]
              : const [
            Color(0xff182234),
            Color(0xff1E293B),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '${index + 1}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: CachedNetworkImage(
              imageUrl: crypto.image,
              width: 36,
              height: 36,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (_, __, ___) {
                return CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: Text(
                    crypto.symbol.isNotEmpty
                        ? crypto.symbol[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  crypto.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xffF8FAFC),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  crypto.symbol.toUpperCase(),
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '\$${crypto.currentPrice.toStringAsFixed(2)}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xffF8FAFC),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${isPositive ? '▲' : '▼'} ${crypto.priceChangePercentage24h.abs().toStringAsFixed(2)}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: isPositive
                    ? const Color(0xff22C55E)
                    : const Color(0xffEF4444),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _boxDecoration() {
  return BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xff020617),
        Color(0xff071028),
        Color(0xff020617),
      ],
    ),
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: Colors.white12),
  );
}

class _LoadingView extends StatelessWidget {
  final String title;

  const _LoadingView({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 20),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: onRetry,
        child: Text(message),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String message;

  const _EmptyView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 20),
      ),
    );
  }
}