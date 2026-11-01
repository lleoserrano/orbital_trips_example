part of 'explore_controller.dart';

sealed class ExploreState {
  const ExploreState();
}

final class ExploreInitial extends ExploreState {
  const ExploreInitial();
}

final class ExploreLoading extends ExploreState {
  const ExploreLoading();
}

final class ExploreSuccess extends ExploreState {
  const ExploreSuccess(this.data, {this.activeTags = const []});

  final Explore data;
  final List<String> activeTags;
}

final class ExploreError extends ExploreState {
  const ExploreError(this.message);

  final String message;
}
