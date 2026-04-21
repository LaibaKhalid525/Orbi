# Assets Directory

This directory contains all the assets used in the Orbi application.

## Structure

- **images/**: Store images, logos, and illustrations here
- **animations/**: Store Lottie animation files (.json) here
- **icons/**: Store custom icons here
- **fonts/**: Store custom font files here

## Adding Assets

1. Place your asset files in the appropriate directory
2. Update `pubspec.yaml` if needed
3. Run `flutter pub get` after adding new assets

## Recommended Assets for Future

### Avatar Animations (animations/)
- `avatar_idle.json` - Idle breathing animation
- `avatar_talking.json` - Talking/speaking animation
- `avatar_thinking.json` - Thinking animation

### Images (images/)
- `orbi_logo.png` - App logo
- `onboarding_*.png` - Onboarding illustrations
- `empty_state_*.png` - Empty state illustrations

### Fonts (fonts/)
- Currently using Google Fonts (Poppins)
- Add custom fonts here if needed

## Current Status

For the 30% deliverable, we're using:
- Icons from Material Design and Font Awesome
- Google Fonts for typography
- Placeholder avatar (can be replaced with Lottie animation)
