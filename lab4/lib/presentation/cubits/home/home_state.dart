import 'package:equatable/equatable.dart';

import '../../../domain/entities/home_feed.dart';

/// Starile paginii principale: Loading, Success (Loaded), Empty, Error.
sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded(this.data);

  final HomeFeed data;

  @override
  List<Object?> get props => [data];
}

final class HomeEmpty extends HomeState {
  const HomeEmpty();
}

final class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
