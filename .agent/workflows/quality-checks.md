---
description: How to run automated quality checks for this Flutter project
---

# Automated Quality Checks

This project has multiple layers of automated quality assurance:

## Quick Commands

// turbo-all
```
# Run all checks manually
flutter analyze
flutter test
dart format lib/

# Run in Chrome for visual testing
flutter run -d chrome
```

## Pre-commit Hooks (Automatic)

Git hooks are installed that automatically run before each commit:
1. `flutter analyze --fatal-infos` - Block commit if issues found
2. `dart format --set-exit-if-changed lib/` - Block if not formatted

To reinstall hooks if needed:
```powershell
.\scripts\setup-hooks.ps1
```

## GitHub Actions CI (Automatic on Push)

Located at `.github/workflows/flutter.yml`, runs on every push/PR:
1. **Analyze** - Static code analysis
2. **Test** - Run all tests
3. **Build** - Create APK and Web builds (main branch only)

## MCP Integration

Dart MCP server is configured at `.gemini/settings.json`:
- Enables AI-assisted development
- Auto-analysis and suggestions
- Works with Gemini CLI and VS Code

## Test the Setup

```powershell
# Verify hooks are working
git add . 
git commit -m "test: verify hooks"  # Will run checks automatically

# If checks fail, fix issues then:
git add .
git commit -m "fix: resolve issues"
```
