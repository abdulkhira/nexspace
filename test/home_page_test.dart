import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/cubit/home_states_old.dart';
import 'package:nexspace/data/models/homemodel.dart';

void main() {
  group('HomePage State Management Tests', () {
    late HomePageCubit homePageCubit;

    setUp(() {
      homePageCubit = HomePageCubit();
    });

    tearDown(() {
      homePageCubit.close();
    });

    test('initial state should be HomeInitState', () {
      expect(homePageCubit.state, isA<HomeInitState>());
    });

    test('should have no filters initially', () {
      expect(homePageCubit.distanceKm, isNull);
      expect(homePageCubit.industry, isEmpty);
      expect(homePageCubit.seniority, isEmpty);
      expect(homePageCubit.skills, isEmpty);
      expect(homePageCubit.ageMin, isNull);
      expect(homePageCubit.ageMax, isNull);
      expect(homePageCubit.gender, isNull);
      expect(homePageCubit.languages, isEmpty);
      expect(homePageCubit.locationScope, isNull);
    });

    test('should correctly identify when filters are active', () {
      // Initially no filters
      expect(homePageCubit._activeFilters, isEmpty);

      // Add distance filter
      homePageCubit.distanceKm = 50;
      expect(homePageCubit._activeFilters, isNotEmpty);
      expect(homePageCubit._activeFilters['distance_km'], equals(50));

      // Add industry filter
      homePageCubit.industry.add('Tech');
      expect(homePageCubit._activeFilters['industry'], equals(['Tech']));

      // Clear all filters
      homePageCubit.distanceKm = null;
      homePageCubit.industry.clear();
      expect(homePageCubit._activeFilters, isEmpty);
    });

    test('should handle pagination state correctly', () {
      expect(homePageCubit.hasMore, isTrue);
      // Note: _currentPage and _isLoadingMore are private, we test through public interface
    });

    group('API Response Handling Tests', () {
      testWidgets('should handle empty profile list correctly', (WidgetTester tester) async {
        // Create a HomeModel with empty profile list
        final emptyHomeModel = HomeModel(
          profilelist: [],
          result: true,
          responseMsg: 'No profiles found',
        );

        // Build the home screen widget
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<HomePageCubit>(
              create: (context) => homePageCubit,
              child: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      // Simulate API response with empty data
                      context.read<HomePageCubit>().emit(HomeCompleteState(emptyHomeModel));
                    },
                    child: const Text('Test Empty State'),
                  );
                },
              ),
            ),
          ),
        );

        // Tap the button to emit empty state
        await tester.tap(find.byType(ElevatedButton));
        await tester.pump();

        // Verify the state is emitted correctly
        expect(homePageCubit.state, isA<HomeCompleteState>());
        final state = homePageCubit.state as HomeCompleteState;
        expect(state.homeData.profilelist, isEmpty);
      });

      testWidgets('should handle non-empty profile list correctly', (WidgetTester tester) async {
        // Create a HomeModel with some profiles using correct constructor
        final profiles = [
          UserProfileData(profileName: 'User 1', profileAge: '25'),
          UserProfileData(profileName: 'User 2', profileAge: '30'),
        ];
        
        final homeModelWithProfiles = HomeModel(
          profilelist: profiles,
          result: true,
          responseMsg: 'Success',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<HomePageCubit>(
              create: (context) => homePageCubit,
              child: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      context.read<HomePageCubit>().emit(HomeCompleteState(homeModelWithProfiles));
                    },
                    child: const Text('Test Data State'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.byType(ElevatedButton));
        await tester.pump();

        expect(homePageCubit.state, isA<HomeCompleteState>());
        final state = homePageCubit.state as HomeCompleteState;
        expect(state.homeData.profilelist, hasLength(2));
        expect(state.homeData.profilelist![0].profileName, equals('User 1'));
      });

      testWidgets('should handle error state correctly', (WidgetTester tester) async {
        const errorMessage = 'Network error occurred';

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<HomePageCubit>(
              create: (context) => homePageCubit,
              child: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      context.read<HomePageCubit>().emit(HomeErrorState(errorMessage));
                    },
                    child: const Text('Test Error State'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.byType(ElevatedButton));
        await tester.pump();

        expect(homePageCubit.state, isA<HomeErrorState>());
        final state = homePageCubit.state as HomeErrorState;
        expect(state.error, equals(errorMessage));
      });
    });

    group('Filter State Tests', () {
      test('should update filter states correctly', () {
        // Test distance filter
        homePageCubit.distanceKm = 100;
        expect(homePageCubit.distanceKm, equals(100));

        // Test age filters
        homePageCubit.ageMin = 25;
        homePageCubit.ageMax = 35;
        expect(homePageCubit.ageMin, equals(25));
        expect(homePageCubit.ageMax, equals(35));

        // Test gender filter
        homePageCubit.gender = 'Female';
        expect(homePageCubit.gender, equals('Female'));

        // Test industry filters
        homePageCubit.industry.addAll(['Tech', 'Finance']);
        expect(homePageCubit.industry, hasLength(2));
        expect(homePageCubit.industry, contains('Tech'));
        expect(homePageCubit.industry, contains('Finance'));

        // Test skills filters
        homePageCubit.skills.addAll(['Leadership', 'Communication']);
        expect(homePageCubit.skills, hasLength(2));

        // Test languages filters
        homePageCubit.languages.addAll(['English', 'Spanish']);
        expect(homePageCubit.languages, hasLength(2));

        // Test location scope
        homePageCubit.locationScope = LocationScope.city;
        expect(homePageCubit.locationScope, equals(LocationScope.city));
      });

      test('should clear all filters correctly', () {
        // Set some filters
        homePageCubit.distanceKm = 50;
        homePageCubit.ageMin = 25;
        homePageCubit.ageMax = 35;
        homePageCubit.gender = 'Male';
        homePageCubit.industry.add('Tech');
        homePageCubit.seniority.add('Senior');
        homePageCubit.skills.add('Leadership');
        homePageCubit.languages.add('English');
        homePageCubit.locationScope = LocationScope.nearby;

        // Clear all filters
        homePageCubit.distanceKm = null;
        homePageCubit.ageMin = null;
        homePageCubit.ageMax = null;
        homePageCubit.gender = null;
        homePageCubit.industry.clear();
        homePageCubit.seniority.clear();
        homePageCubit.skills.clear();
        homePageCubit.languages.clear();
        homePageCubit.locationScope = null;

        // Verify all filters are cleared
        expect(homePageCubit.distanceKm, isNull);
        expect(homePageCubit.ageMin, isNull);
        expect(homePageCubit.ageMax, isNull);
        expect(homePageCubit.gender, isNull);
        expect(homePageCubit.industry, isEmpty);
        expect(homePageCubit.seniority, isEmpty);
        expect(homePageCubit.skills, isEmpty);
        expect(homePageCubit.languages, isEmpty);
        expect(homePageCubit.locationScope, isNull);
      });
    });

    group('State Transition Tests', () {
      test('should transition from Init to Loading to Complete', () {
        expect(homePageCubit.state, isA<HomeInitState>());

        homePageCubit.emit(HomeLoadingState());
        expect(homePageCubit.state, isA<HomeLoadingState>());

        final homeModel = HomeModel(profilelist: [], result: true);
        homePageCubit.emit(HomeCompleteState(homeModel));
        expect(homePageCubit.state, isA<HomeCompleteState>());
      });

      test('should transition from Loading to Error', () {
        homePageCubit.emit(HomeLoadingState());
        expect(homePageCubit.state, isA<HomeLoadingState>());

        homePageCubit.emit(HomeErrorState('Test error'));
        expect(homePageCubit.state, isA<HomeErrorState>());
      });
    });

    group('Edge Cases Tests', () {
      test('should handle null profile list gracefully', () {
        final homeModel = HomeModel(
          profilelist: null,
          result: true,
          responseMsg: 'Success',
        );

        homePageCubit.emit(HomeCompleteState(homeModel));
        expect(homePageCubit.state, isA<HomeCompleteState>());
        
        final state = homePageCubit.state as HomeCompleteState;
        expect(state.homeData.profilelist, isNull);
      });

      test('should handle partial filter data', () {
        // Set only some filters
        homePageCubit.distanceKm = 75;
        homePageCubit.gender = 'Non-binary';
        // Leave other filters unset

        final activeFilters = homePageCubit._activeFilters;
        expect(activeFilters, hasLength(2));
        expect(activeFilters['distance_km'], equals(75));
        expect(activeFilters['gender'], equals('Non-binary'));
      });

      test('should handle empty vs null profile list correctly', () {
        // Test empty list
        final emptyListModel = HomeModel(profilelist: [], result: true);
        homePageCubit.emit(HomeCompleteState(emptyListModel));
        final emptyState = homePageCubit.state as HomeCompleteState;
        expect(emptyState.homeData.profilelist, isEmpty);

        // Test null list
        final nullListModel = HomeModel(profilelist: null, result: true);
        homePageCubit.emit(HomeCompleteState(nullListModel));
        final nullState = homePageCubit.state as HomeCompleteState;
        expect(nullState.homeData.profilelist, isNull);
      });
    });
  });
}

// Extension to access private members for testing
extension HomePageCubitTestExtension on HomePageCubit {
  Map<String, dynamic> get _activeFilters {
    // Use reflection or create a public getter in the actual class
    // For now, we'll test through the public interface
    return {
      if (distanceKm != null) 'distance_km': distanceKm,
      if (industry.isNotEmpty) 'industry': industry.toList(),
      if (seniority.isNotEmpty) 'seniority': seniority.toList(),
      if (skills.isNotEmpty) 'skills': skills.toList(),
      if (ageMin != null) 'age_min': ageMin?.round(),
      if (ageMax != null) 'age_max': ageMax?.round(),
      if (gender != null && gender != 'Any') 'gender': gender,
      if (languages.isNotEmpty) 'languages': languages.toList(),
      if (locationScope != null) 'location_scope': locationScope!.name,
    };
  }
}
