import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/reviews_repository.dart';
import '../models/review_models.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepository(ref.watch(apiClientProvider));
});

class ReviewsState {
  const ReviewsState({
    this.query = const ReviewsQuery(),
    this.page,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final ReviewsQuery query;
  final PagedReviews? page;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  ReviewsState copyWith({
    ReviewsQuery? query,
    PagedReviews? page,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ReviewsState(
      query: query ?? this.query,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class ReviewsNotifier extends StateNotifier<ReviewsState> {
  ReviewsNotifier(this._repository) : super(const ReviewsState());

  final ReviewsRepository _repository;

  Future<void> load({bool resetPage = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    state = state.copyWith(query: query, isLoading: true, clearError: true, clearSuccess: true);

    try {
      final page = await _repository.getReviews(query);
      state = state.copyWith(page: page, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> applyFilters(ReviewsQuery query) async {
    state = state.copyWith(query: query.copyWith(page: 1));
    await load();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await load();
  }

  Future<void> approve(String id) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.approveReview(id);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Review approved.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> reject(String id, {String? reason}) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.rejectReview(id, reason: reason);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Review rejected.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final reviewsProvider = StateNotifierProvider<ReviewsNotifier, ReviewsState>((ref) {
  return ReviewsNotifier(ref.watch(reviewsRepositoryProvider));
});
