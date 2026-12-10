import '../../../core/catalog/catalog.dart';

/// What a catalog page opens in the app. The web picks a renderer from the
/// page's `kind`; the app does the same, but only for the kinds it supports.
sealed class PageTarget {
  const PageTarget();
}

/// The generic record list of one entity.
class ListTarget extends PageTarget {
  const ListTarget(this.entityKey, {this.filters = const {}});

  final String entityKey;

  /// Enum-field filters (`filter[key]=index`), e.g. the ad platform.
  final Map<String, int> filters;
}

/// "Creative approvals": design + video requests waiting for a decision.
class ApprovalsTarget extends PageTarget {
  const ApprovalsTarget();
}

/// Dashboards and other renderers not built yet.
class UnavailableTarget extends PageTarget {
  const UnavailableTarget();
}

/// Page key → index of `adPlatform` (inferred from the catalog's stage order:
/// Meta, TikTok, Google, Snapchat, LinkedIn). Unresolved: confirm against the
/// web client's `ads` page before real wiring.
const Map<String, int> _adPlatformByPage = {
  'meta': 0,
  'tiktok': 1,
  'google': 2,
  'snap': 3,
  'linkedin': 4,
};

/// Entity keys the creative-approvals page combines (inferred from the
/// page's label "Creative approvals" and the entities' `approval` blocks).
const List<String> approvalEntities = ['creative', 'videos'];

PageTarget resolvePage(Catalog catalog, PageDef page) {
  final kind = page.kind;
  switch (kind) {
    case 'dash':
      return const UnavailableTarget();
    case 'creativeApprovals':
      return const ApprovalsTarget();
    case 'ads':
      final platform = _adPlatformByPage[page.key];
      return platform == null
          ? const UnavailableTarget()
          : ListTarget('campaigns', filters: {'platform': platform});
    case 'publish':
      return catalog.entity('publishing') == null
          ? const UnavailableTarget()
          : const ListTarget('publishing');
  }
  if (kind.startsWith('board:')) {
    final entity = kind.substring('board:'.length);
    return catalog.entity(entity) == null
        ? const UnavailableTarget()
        : ListTarget(entity);
  }
  return catalog.entity(kind) == null
      ? const UnavailableTarget()
      : ListTarget(kind);
}
