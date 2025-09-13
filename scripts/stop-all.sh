#!/bin/bash

# Script untuk menghentikan semua service
echo "🛑 Stopping Bookshelf Application..."

# Set current directory
cd "$(dirname "$0")"

# Stop Next.js development server (if running)
echo "🔄 Stopping Next.js development server..."
pkill -f "next dev" 2>/dev/null || echo "   Next.js server was not running"

# Stop Supabase services
echo "🔄 Stopping Supabase services..."
cd supabase-selfhost
docker compose down
cd ..

echo "✅ All services stopped successfully!"
