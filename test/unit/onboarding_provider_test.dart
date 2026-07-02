import 'package:flutter_test/flutter_test.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('OnBordingProvider Tests', () {
    late OnBordingProvider provider;

    setUp(() {
      provider = OnBordingProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('should initialize with correct default values', () {
      expect(provider.onboradingCurrent, 0);
      expect(provider.onBordingData.length, 4);
      expect(provider.onbordingScroll, isNotNull);
    });

    test('should have correct onboarding data structure', () {
      final data = provider.onBordingData;
      
      expect(data.length, 4);
      
      // Test first screen
      expect(data[0]['title'], 'Find Your Professional Match');
      expect(data[0]['subtitle'], 'Connect with professionals who align with your career goals and aspirations.');
      expect(data[0]['image'], 'assets/Image/onboarding1.png');
      
      // Test second screen
      expect(data[1]['title'], 'Build Meaningful Connections');
      expect(data[1]['subtitle'], 'Network with like-minded individuals and grow your professional circle.');
      expect(data[1]['image'], 'assets/Image/onboarding2.png');
      
      // Test third screen
      expect(data[2]['title'], 'Discover Opportunities');
      expect(data[2]['subtitle'], 'Unlock career opportunities and collaborations through your network.');
      expect(data[2]['image'], 'assets/Image/onboarding3.png');
      
      // Test fourth screen
      expect(data[3]['title'], 'Grow Your Career');
      expect(data[3]['subtitle'], 'Take the next step in your professional journey with Leshlet');
      expect(data[3]['image'], 'assets/Image/onboarding4.png');
    });

    test('should update current page correctly', () {
      // Initial state
      expect(provider.onboradingCurrent, 0);
      
      // Update to page 1
      provider.updateOnboradingCurrent(1);
      expect(provider.onboradingCurrent, 1);
      
      // Update to page 3
      provider.updateOnboradingCurrent(3);
      expect(provider.onboradingCurrent, 3);
      
      // Update back to page 0
      provider.updateOnboradingCurrent(0);
      expect(provider.onboradingCurrent, 0);
    });

    test('should notify listeners when current page changes', () {
      var notified = false;
      provider.addListener(() {
        notified = true;
      });
      
      provider.updateOnboradingCurrent(2);
      expect(notified, true);
    });

    test('should handle steps count updates', () {
      expect(provider.stepsCount, 0);
      
      provider.updatestepsCount(1);
      expect(provider.stepsCount, 1);
      
      provider.updatestepsCount(5);
      expect(provider.stepsCount, 5);
    });

    test('should toggle isLast flag correctly', () {
      expect(provider.isLast, false);
      
      provider.updateIsLast();
      expect(provider.isLast, true);
      
      provider.updateIsLast();
      expect(provider.isLast, false);
    });

    test('should clear form data on dispose', () {
      // Set some data
      provider.name.text = 'Test Name';
      provider.mobileNumber.text = '1234567890';
      provider.password.text = 'password123';
      provider.referelCode.text = 'REF123';
      provider.bio.text = 'Test bio';
      provider.languageContoller.text = 'English';
      provider.hobieSearchContoller.text = 'Reading';
      provider.religionSearchContoller.text = 'Christianity';
      provider.otherIndustryController.text = 'Tech';
      provider.companyNameController.text = 'Test Corp';
      
      // Dispose
      provider.desposee();
      
      // Verify data is cleared (only the fields that desposee() actually clears)
      expect(provider.name.text, '');
      expect(provider.password.text, '');
      expect(provider.referelCode.text, '');
      expect(provider.bio.text, '');
      expect(provider.mobileNumber.text, '');
      expect(provider.languageContoller.text, '');
      expect(provider.hobieSearchContoller.text, '');
      expect(provider.religionSearchContoller.text, '');
      expect(provider.otherIndustryController.text, '');
      expect(provider.companyNameController.text, '');
    });

    test('should handle incomplete onboarding check', () async {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      final hasIncomplete = await provider.hasIncompleteOnboarding();
      expect(hasIncomplete, isA<bool>());
    });

    test('should maintain correct country code default', () {
      expect(provider.ccode, '91');
    });

    test('should have proper gender and search preference lists', () {
      expect(provider.manWoman, ['Man', 'Woman', 'Other']);
      expect(provider.searchPref, ['Man', 'Woman', 'Both']);
    });
  });
}
