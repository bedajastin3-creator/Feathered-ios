import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../services/ads_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state.dart';

class AdsManagerScreen extends StatelessWidget {
  final AppController controller;

  const AdsManagerScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final campaigns = controller.adCampaigns;

    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Ad Manager', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshAds,
        child: controller.isAdsLoading && campaigns.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : campaigns.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.campaign_outlined,
                    title: 'No campaigns yet',
                    subtitle: 'Promote posts or listings to reach more people across Feathered.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: campaigns.length,
                    itemBuilder: (_, i) {
                      final ad = campaigns[i];
                      final isPaused = ad.status.toLowerCase() == 'paused';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(ad.title, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.textPrimary)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isPaused ? c.bgChip : c.successText.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    ad.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: isPaused ? c.textSecondary : c.successText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _Metric('Impressions', '${ad.impressions}'),
                                _Metric('Clicks', '${ad.clicks}'),
                                _Metric('CTR', '${ad.ctr.toStringAsFixed(1)}%'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () async {
                                    await AdsApiService.instance.pauseAd(ad.id, pause: !isPaused);
                                    controller.refreshAds();
                                  },
                                  child: Text(isPaused ? 'Resume' : 'Pause'),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    await AdsApiService.instance.deleteAd(ad.id);
                                    controller.refreshAds();
                                  },
                                  child: Text('Delete', style: TextStyle(color: c.likeRed)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: c.textMuted)),
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary)),
      ],
    );
  }
}
