import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/environment_settings.dart';

class JobLogoWidget extends StatelessWidget {
  const JobLogoWidget({
    super.key,
    required this.job,
    this.size = 40,
  });

  final JobEntity job;
  final double size;

  @override
  Widget build(BuildContext context) {
    final favicon = FaviconImage(
      url: job.url,
      size: size,
      proxyUrl: const EnvironmentSettings().faviconProxy,
    );
    final logoUrl = job.logoUrl;
    final isWebLogo = logoUrl?.startsWith('http') ?? false;

    if (logoUrl == null || isWebLogo == false) {
      return favicon;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: Image.network(
        logoUrl,
        width: size,
        height: size,
        fit: BoxFit.contain,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (context, error, stackTrace) {
          return favicon;
        },
      ),
    );
  }
}
