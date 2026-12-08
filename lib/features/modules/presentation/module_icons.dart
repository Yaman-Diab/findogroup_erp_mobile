import 'package:flutter/material.dart';

/// Icons are an app-side presentation choice — the catalog carries none.
abstract final class ModuleIcons {
  static IconData forModule(String key) => switch (key) {
        'engineering' => Icons.terminal_rounded,
        'support' => Icons.support_agent_rounded,
        'am' => Icons.business_center_rounded,
        'marketing' => Icons.campaign_rounded,
        _ => Icons.apps_rounded,
      };

  /// By page `kind` (an entity key or a renderer name).
  static IconData forPage(String kind) => switch (kind) {
        'dash' => Icons.space_dashboard_outlined,
        'repos' => Icons.folder_copy_outlined,
        'board:tasks' => Icons.view_kanban_outlined,
        'qa' => Icons.bug_report_outlined,
        'builds' => Icons.build_circle_outlined,
        'releases' => Icons.rocket_launch_outlined,
        'environments' => Icons.dns_outlined,
        'incidents' => Icons.warning_amber_rounded,
        'docs' => Icons.description_outlined,
        'tickets' => Icons.confirmation_number_outlined,
        'sla' => Icons.timer_outlined,
        'escalations' => Icons.trending_up_rounded,
        'maintenance' => Icons.handyman_outlined,
        'articles' => Icons.menu_book_outlined,
        'feedback' => Icons.rate_review_outlined,
        'calendar' => Icons.event_outlined,
        'clients' => Icons.groups_outlined,
        'creative' => Icons.brush_outlined,
        'videos' => Icons.movie_creation_outlined,
        'creativeApprovals' => Icons.fact_check_outlined,
        'publish' => Icons.send_outlined,
        'socialPosts' => Icons.insights_outlined,
        'ads' => Icons.ads_click_rounded,
        'budgetChanges' => Icons.account_balance_wallet_outlined,
        _ => Icons.article_outlined,
      };
}
