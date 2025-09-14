#!/bin/bash

# Script untuk push perubahan ke GitHub
# Repository: https://github.com/rarizqullah/Self-Hosting_book.git

echo "🚀 Pushing changes to GitHub..."

# Cek status git
echo "📋 Git Status:"
git status --short

echo ""
echo "📤 Pushing to GitHub repository..."

# Push ke GitHub
git push origin main

echo "✅ Push completed successfully!"
echo "🌐 Repository: https://github.com/rarizqullah/Self-Hosting_book"
