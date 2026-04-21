
class AppConstants {
  
  static const String appName = 'Orbi';
  static const String appTagline = 'Orbiting Your Life';

  
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyUserEmail = 'userEmail';
  static const String keyUserName = 'userName';
  static const String keyUserPassword = 'userPassword';
  static const String keyRememberMe = 'rememberMe';
  static const String keyOnboardingComplete = 'onboardingComplete';
  static const String keyThemeMode = 'themeMode';
  static const String keyAccessToken = 'accessToken';
  static const String keyRefreshToken = 'refreshToken';

  
  static const Duration shortDuration = Duration(milliseconds: 300);
  static const Duration mediumDuration = Duration(milliseconds: 500);
  static const Duration longDuration = Duration(milliseconds: 800);

  
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingExtraLarge = 32.0;

  
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusExtraLarge = 24.0;

  
  static const double avatarSize = 200.0;
  static const double avatarGlowRadius = 20.0;


  static const List<String> taskCategories = [
    'Personal',
    'Work',
    'Health',
    'Learning',
    'Other'
  ];

  
  static const List<String> personalityTones = [
    'Friendly',
    'Professional',
    'Casual',
    'Enthusiastic'
  ];
}
