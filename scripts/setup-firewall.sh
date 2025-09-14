#!/bin/bash

# Script untuk konfigurasi firewall pengamanan Bookshelf
echo "🔒 Konfigurasi Firewall Pengamanan Bookshelf..."

# Definisi IP yang diizinkan untuk Next.js App
ALLOWED_IPS=(
    "192.168.1.0/24"    # Jaringan lokal
    "192.168.0.0/24"    # Jaringan alternatif
    "127.0.0.1"         # Localhost
)

echo "📋 Konfigurasi Pengamanan:"
echo "- PostgreSQL: Hanya server (127.0.0.1)"
echo "- Supabase API: Hanya server (127.0.0.1)"  
echo "- Studio Dashboard: Hanya server (127.0.0.1)"
echo "- Next.js App: IP yang diizinkan saja"

# Reset firewall rules untuk ports kita
echo "🧹 Membersihkan rules yang ada..."
sudo ufw --force delete allow 3000 2>/dev/null || true
sudo ufw --force delete allow 54321 2>/dev/null || true
sudo ufw --force delete allow 54322 2>/dev/null || true
sudo ufw --force delete allow 54323 2>/dev/null || true
sudo ufw --force delete allow 54325 2>/dev/null || true
sudo ufw --force delete allow 4000 2>/dev/null || true
sudo ufw --force delete allow 6543 2>/dev/null || true

# PostgreSQL - TIDAK ADA RULE (hanya localhost melalui docker binding)
echo "🗄️  PostgreSQL: Akses hanya melalui localhost (docker binding)"

# Supabase API - TIDAK ADA RULE (hanya localhost melalui docker binding)
echo "🔌 Supabase API: Akses hanya melalui localhost (docker binding)"

# Studio Dashboard - TIDAK ADA RULE (hanya localhost melalui docker binding)
echo "📊 Studio Dashboard: Akses hanya melalui localhost (docker binding)"

# Next.js App - Izinkan IP tertentu saja
echo "🌐 Next.js App: Mengizinkan IP tertentu..."
for ip in "${ALLOWED_IPS[@]}"; do
    sudo ufw allow from $ip to any port 3000 comment "Next.js App - $ip"
    echo "   ✅ Izinkan $ip ke port 3000"
done

# Tampilkan status firewall
echo ""
echo "🔍 Status Firewall:"
sudo ufw status numbered

echo ""
echo "✅ Konfigurasi selesai!"
echo ""
echo "📝 Ringkasan Akses:"
echo "🗄️  PostgreSQL (5432): BLOCK - Hanya localhost"
echo "🔌 Supabase API (54321): BLOCK - Hanya localhost"  
echo "📊 Studio Dashboard (54323): BLOCK - Hanya localhost"
echo "🌐 Next.js App (3000): ALLOW - IP yang diizinkan saja"
echo ""
echo "💡 Untuk mengakses Studio/API dari device lain, gunakan SSH tunnel:"
echo "   ssh -L 54321:localhost:54321 -L 54323:localhost:54323 user@server_ip"
