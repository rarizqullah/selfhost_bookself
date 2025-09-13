#!/bin/bash

# Script untuk menghubungkan dan push ke GitHub
# Ganti URL dengan repository GitHub Anda

echo "🔗 Connecting to GitHub Repository..."

# Ganti URL ini dengan URL repository GitHub Anda
GITHUB_URL="https://github.com/YOUR_GITHUB_USERNAME/YOUR_REPO_NAME.git"

echo "⚠️  PERINGATAN: Edit script ini dan ganti GITHUB_URL dengan URL repository Anda!"
echo "📝 URL saat ini: $GITHUB_URL"
echo ""
echo "Setelah edit, jalankan command berikut:"
echo "1. Edit file ini: nano scripts/push-to-github.sh"
echo "2. Ganti YOUR_GITHUB_USERNAME dan YOUR_REPO_NAME"
echo "3. Jalankan: ./scripts/push-to-github.sh"
echo ""

# Uncomment dan edit baris di bawah setelah mengisi URL yang benar
# git remote add origin $GITHUB_URL
# git push -u origin main

echo "✅ Script siap digunakan setelah di-edit!"
