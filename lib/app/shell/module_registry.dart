import 'package:findo_erp/core/data/counts_source.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/features/records/presentation/pages/record_list_page.dart';
import 'package:flutter/widgets.dart';

final class ModuleDef {
  const ModuleDef({
    required this.key,
    required this.icon,
    required this.labelKey,
    required this.items,
  });

  final String key;
  final IconData icon;
  final String labelKey;
  final List<ModuleItemDef> items;
}

final class ModuleItemDef {
  const ModuleItemDef({
    required this.key,
    required this.path,
    required this.labelKey,
    this.icon,
    this.screenBuilder,
    this.badgeKey,
  });

  final String key;
  final String path;
  final String labelKey;
  final IconData? icon;
  final WidgetBuilder? screenBuilder;
  final String? badgeKey;
}

const moduleRegistry = [
  ModuleDef(
    key: 'workspace',
    icon: AppIcons.workspace,
    labelKey: 'nav.workspace',
    items: [
      ModuleItemDef(
        key: 'my_dashboard',
        path: '/workspace/my-dashboard',
        labelKey: 'nav.workspace.my_dashboard',
      ),
      ModuleItemDef(
        key: 'my_tasks',
        path: '/workspace/my-tasks',
        labelKey: 'nav.workspace.my_tasks',
      ),
      ModuleItemDef(
        key: 'my_calendar',
        path: '/workspace/my-calendar',
        labelKey: 'nav.workspace.my_calendar',
      ),
      ModuleItemDef(
        key: 'my_approvals',
        path: '/workspace/my-approvals',
        labelKey: 'nav.workspace.my_approvals',
        badgeKey: NavCounts.approvalsKey,
      ),
      ModuleItemDef(
        key: 'notifications',
        path: '/workspace/notifications',
        labelKey: 'nav.workspace.notifications',
        badgeKey: NavCounts.notificationsKey,
      ),
      ModuleItemDef(
        key: 'my_files',
        path: '/workspace/my-files',
        labelKey: 'nav.workspace.my_files',
      ),
    ],
  ),
  ModuleDef(
    key: 'sales',
    icon: AppIcons.sales,
    labelKey: 'nav.sales',
    items: [
      ModuleItemDef(
        key: 'sales_dashboard',
        path: '/sales/sales-dashboard',
        labelKey: 'nav.sales.sales_dashboard',
      ),
      ModuleItemDef(
        key: 'leads',
        path: '/sales/leads',
        labelKey: 'nav.sales.leads',
        screenBuilder: _leadsScreen,
      ),
      ModuleItemDef(
        key: 'contacts_companies',
        path: '/sales/contacts-companies',
        labelKey: 'nav.sales.contacts_companies',
      ),
      ModuleItemDef(
        key: 'opportunities',
        path: '/sales/opportunities',
        labelKey: 'nav.sales.opportunities',
      ),
      ModuleItemDef(
        key: 'sales_pipeline',
        path: '/sales/sales-pipeline',
        labelKey: 'nav.sales.sales_pipeline',
      ),
      ModuleItemDef(
        key: 'quotations_proposals',
        path: '/sales/quotations-proposals',
        labelKey: 'nav.sales.quotations_proposals',
      ),
      ModuleItemDef(
        key: 'services_prices',
        path: '/sales/services-prices',
        labelKey: 'nav.sales.services_prices',
      ),
      ModuleItemDef(
        key: 'sales_activities',
        path: '/sales/sales-activities',
        labelKey: 'nav.sales.sales_activities',
      ),
      ModuleItemDef(
        key: 'sales_analytics',
        path: '/sales/sales-analytics',
        labelKey: 'nav.sales.sales_analytics',
      ),
    ],
  ),
  ModuleDef(
    key: 'clients',
    icon: AppIcons.clients,
    labelKey: 'nav.clients',
    items: [
      ModuleItemDef(
        key: 'client_accounts',
        path: '/clients/client-accounts',
        labelKey: 'nav.clients.client_accounts',
      ),
      ModuleItemDef(
        key: 'contracts',
        path: '/clients/contracts',
        labelKey: 'nav.clients.contracts',
      ),
      ModuleItemDef(
        key: 'scope_of_work',
        path: '/clients/scope-of-work',
        labelKey: 'nav.clients.scope_of_work',
      ),
      ModuleItemDef(
        key: 'client_onboarding',
        path: '/clients/client-onboarding',
        labelKey: 'nav.clients.client_onboarding',
      ),
      ModuleItemDef(
        key: 'customer_success',
        path: '/clients/customer-success',
        labelKey: 'nav.clients.customer_success',
      ),
      ModuleItemDef(
        key: 'renewals_upselling',
        path: '/clients/renewals-upselling',
        labelKey: 'nav.clients.renewals_upselling',
      ),
      ModuleItemDef(
        key: 'change_requests',
        path: '/clients/change-requests',
        labelKey: 'nav.clients.change_requests',
      ),
      ModuleItemDef(
        key: 'client_portal',
        path: '/clients/client-portal',
        labelKey: 'nav.clients.client_portal',
      ),
    ],
  ),
  ModuleDef(
    key: 'projects',
    icon: AppIcons.projects,
    labelKey: 'nav.projects',
    items: [
      ModuleItemDef(
        key: 'project_portfolio',
        path: '/projects/project-portfolio',
        labelKey: 'nav.projects.project_portfolio',
        screenBuilder: _projectsScreen,
      ),
      ModuleItemDef(
        key: 'project_details',
        path: '/projects/project-details',
        labelKey: 'nav.projects.project_details',
      ),
      ModuleItemDef(
        key: 'requirements_scope',
        path: '/projects/requirements-scope',
        labelKey: 'nav.projects.requirements_scope',
      ),
      ModuleItemDef(
        key: 'tasks_sprints',
        path: '/projects/tasks-sprints',
        labelKey: 'nav.projects.tasks_sprints',
      ),
      ModuleItemDef(
        key: 'milestones_deliverables',
        path: '/projects/milestones-deliverables',
        labelKey: 'nav.projects.milestones_deliverables',
      ),
      ModuleItemDef(
        key: 'resource_planning',
        path: '/projects/resource-planning',
        labelKey: 'nav.projects.resource_planning',
      ),
      ModuleItemDef(
        key: 'timesheets',
        path: '/projects/timesheets',
        labelKey: 'nav.projects.timesheets',
      ),
      ModuleItemDef(
        key: 'risks_issues',
        path: '/projects/risks-issues',
        labelKey: 'nav.projects.risks_issues',
      ),
      ModuleItemDef(
        key: 'client_acceptance',
        path: '/projects/client-acceptance',
        labelKey: 'nav.projects.client_acceptance',
      ),
      ModuleItemDef(
        key: 'project_profitability',
        path: '/projects/project-profitability',
        labelKey: 'nav.projects.project_profitability',
      ),
    ],
  ),
];

final moduleItemsByPath =
    Map<String, ({ModuleDef module, ModuleItemDef item})>.unmodifiable({
      for (final module in moduleRegistry)
        for (final item in module.items)
          item.path: (module: module, item: item),
    });

String get firstModulePath => moduleRegistry.first.items.first.path;

({ModuleDef module, ModuleItemDef item})? currentModuleAndItem(
  String location,
) {
  return moduleItemsByPath[Uri.tryParse(location)?.path];
}

Widget _leadsScreen(BuildContext context) =>
    const RecordListPage(entityKey: 'leads');

Widget _projectsScreen(BuildContext context) =>
    const RecordListPage(entityKey: 'projects');
