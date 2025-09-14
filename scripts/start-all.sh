#!/bin/bash

# Script untuk memulai semua service
echo "🚀 Starting Bookshelf Application..."

# Set current directory to project root
cd "$(dirname "$0")/.."

# Get current IP address
CURRENT_IP=$(ip route get 1 | awk '{print $7}' | head -1)
echo "📍 Current server IP: $CURRENT_IP"

# Update .env with current IP
if [ -f ".env" ]; then
    echo "🔧 Updating .env with current IP..."
    sed -i "s|NEXT_PUBLIC_SUPABASE_URL=http://[0-9]\+\.[0-9]\+\.[0-9]\+\.[0-9]\+:54321|NEXT_PUBLIC_SUPABASE_URL=http://$CURRENT_IP:54321|g" .env
    echo "✅ Updated NEXT_PUBLIC_SUPABASE_URL to http://$CURRENT_IP:54321"
fi

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    echo "❌ Error: package.json not found. Please run this script from the project root directory."
    exit 1
fi

# Start Supabase self-hosted services
echo "🔄 Starting Supabase services..."
cd supabase-selfhost

# Check if Docker is running
if ! docker ps > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Start Supabase containers
docker compose up -d

# Return to project root
cd ..

echo "⏳ Waiting for Supabase services to be ready..."
sleep 15

# Start Next.js development server
echo "🔄 Starting Next.js development server..."
echo "📱 Application will be available at:"
echo "   - Local: http://localhost:3000"
echo "   - Network: http://$CURRENT_IP:3000"
echo "   - Supabase Dashboard: http://$CURRENT_IP:3001"
echo ""
echo "🌐 Other devices on the same network can access the app using:"
echo "   http://$CURRENT_IP:3000"
echo ""
echo "Press Ctrl+C to stop the development server"

# Start the development server
bun run dev
