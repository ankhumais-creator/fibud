# PowerShell script to install Git hooks and setup development environment
# Run: .\scripts\setup-hooks.ps1

Write-Host "🚀 Setting up Flutter development environment..." -ForegroundColor Cyan

# 1. Copy pre-commit hook
Write-Host "📋 Installing pre-commit hook..." -ForegroundColor Yellow
$hookSource = Join-Path $PSScriptRoot "pre-commit"
$hookDest = Join-Path (Get-Location) ".git\hooks\pre-commit"

if (Test-Path $hookSource) {
    Copy-Item $hookSource $hookDest -Force
    Write-Host "✅ Pre-commit hook installed!" -ForegroundColor Green
} else {
    Write-Host "❌ pre-commit script not found in scripts folder" -ForegroundColor Red
}

# 2. Verify Flutter installation
Write-Host "`n📱 Checking Flutter installation..." -ForegroundColor Yellow
$flutterVersion = flutter --version 2>&1 | Select-String "Flutter"
if ($flutterVersion) {
    Write-Host "✅ $flutterVersion" -ForegroundColor Green
} else {
    Write-Host "❌ Flutter not found! Please install Flutter." -ForegroundColor Red
}

# 3. Install dependencies
Write-Host "`n📦 Installing dependencies..." -ForegroundColor Yellow
flutter pub get

# 4. Run initial analyze
Write-Host "`n🔍 Running initial code analysis..." -ForegroundColor Yellow
flutter analyze

Write-Host "`n🎉 Setup complete!" -ForegroundColor Cyan
Write-Host @"

Available commands:
  flutter analyze        - Check for code issues
  flutter test           - Run all tests  
  dart format lib/       - Format code
  flutter run -d chrome  - Run in Chrome browser
  
Git hooks installed:
  pre-commit - Runs analyze + format check before each commit
  
"@ -ForegroundColor White
