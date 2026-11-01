/// The Explore tab's active tag filters.
///
/// Bound in the explore module scope, not the page scope, so they live as
/// long as the module's persistent scope (R33): leaving Explore entirely and
/// coming back keeps the travelers' filters.
class ExploreFilters {
  List<String> tags = const [];
}
