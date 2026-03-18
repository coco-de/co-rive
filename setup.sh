#!/bin/bash
set -e

echo "🚀 Setting up co-rive repository..."

# Create GitHub repo
echo "📦 Creating GitHub repository..."
gh repo create coco-de/co-rive \
  --public \
  --description "A Dart library for programmatically creating Rive (.riv) animation files" \
  --source=. \
  --remote=origin \
  --push

echo ""
echo "✅ Done! Repository created at https://github.com/coco-de/co-rive"
echo ""
echo "Next steps:"
echo "  dart pub get          # Install dependencies"
echo "  dart test             # Run tests"
echo "  dart run example/main.dart  # Generate sample .riv"
