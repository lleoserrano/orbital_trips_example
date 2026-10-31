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
  const ExploreSuccess(this.data);

  final Explore data;
}

final class ExploreError extends ExploreState {
  const ExploreError(this.message);

  final String message;
}
