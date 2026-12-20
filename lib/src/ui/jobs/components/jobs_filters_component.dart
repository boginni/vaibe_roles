import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/environment_settings.dart';
import '../controllers/jobs_filters_params.dart';

class JobsFiltersComponent extends StatelessWidget {
  const JobsFiltersComponent({
    super.key,
    required this.filters,
    required this.jobCountBySource,
    required this.searchController,
    required this.onChanged,
    required this.onClearSearch,
  });

  final JobsFiltersParams filters;
  final Map<JobSourceEnum, int> jobCountBySource;
  final TextEditingController searchController;
  final ValueChanged<JobsFiltersParams> onChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final sourcesWithJobs = jobCountBySource.entries
        .where((entry) => entry.value > 0)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: context.l10n.search_jobs,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filters.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: onClearSearch,
                    ),
            ),
            onChanged: (value) => onChanged(filters.copyWith(text: value)),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 8,
            children: [
              FilterChip(
                label: Text(context.l10n.keyword_in_title_only),
                selected: filters.keywordInTitleOnly,
                onSelected: (isSelected) => onChanged(
                  filters.copyWith(keywordInTitleOnly: isSelected),
                ),
              ),
              FilterChip(
                label: Text(context.l10n.remote_only),
                selected: filters.remoteOnly,
                onSelected: (isSelected) => onChanged(
                  filters.copyWith(remoteOnly: isSelected),
                ),
              ),
              FilterChip(
                label: Text(context.l10n.hide_seen),
                selected: filters.hideSeen,
                onSelected: (isSelected) => onChanged(
                  filters.copyWith(hideSeen: isSelected),
                ),
              ),
              FilterChip(
                label: Text(context.l10n.show_hidden),
                selected: filters.showDismissed,
                onSelected: (isSelected) => onChanged(
                  filters.copyWith(showDismissed: isSelected),
                ),
              ),

              for (final sourceJobCount in sourcesWithJobs)
                FilterChip(
                  avatar: FaviconImage(
                    url: sourceJobCount.key.homeUrl,
                    size: 18,
                    proxyUrl: const EnvironmentSettings().faviconProxy,
                  ),
                  label: Text(
                    '${sourceJobCount.key.displayName} (${sourceJobCount.value})',
                  ),
                  selected: filters.sources.contains(sourceJobCount.key),
                  onSelected: (isSelected) => onChanged(
                    filters.copyWith(
                      sources: isSelected
                          ? {...filters.sources, sourceJobCount.key}
                          : ({...filters.sources}..remove(sourceJobCount.key)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
