#!/bin/bash

echo "=============================================="
echo "    Next.js IP Configuration Manager"
echo "=============================================="
echo

# Function to show current network info
show_network_info() {
    echo "🌐 Informasi Network Saat Ini:"
    echo "----------------------------------------------"
    echo "📍 IP Address Server Ini:"
    ip addr show | grep -E "inet [0-9]" | grep -v "127.0.0.1" | while read line; do
        ip=$(echo "$line" | awk '{print $2}' | cut -d'/' -f1)
        interface=$(echo "$line" | awk '{print $NF}')
        echo "   • $ip ($interface)"
    done
    
    echo
    echo "📍 Gateway/Router:"
    ip route | grep default | awk '{print "   • " $3 " via " $5}'
    
    echo
    echo "📍 Network Range Utama:"
    ip route | grep -E "192\.168\.|10\.|172\." | grep -v default | head -3 | while read line; do
        network=$(echo "$line" | awk '{print $1}')
        echo "   • $network"
    done
}

# Function to show current firewall rules
show_current_rules() {
    echo
    echo "🔥 Aturan Firewall Saat Ini untuk Next.js (Port 3000):"
    echo "----------------------------------------------"
    sudo ufw status numbered | grep "3000" | while read line; do
        echo "   $line"
    done
}

# Function to add new IP/range
add_ip_access() {
    echo
    echo "➕ Menambah Akses IP Baru:"
    echo "----------------------------------------------"
    
    echo "Pilih jenis IP yang ingin ditambahkan:"
    echo "1. IP Tunggal (contoh: 192.168.1.100)"
    echo "2. Range IP (contoh: 192.168.2.0/24)"
    echo "3. IP Spesifik dari Daftar"
    echo "4. Kembali ke Menu Utama"
    
    read -p "Pilihan (1-4): " choice
    
    case $choice in
        1)
            read -p "Masukkan IP Address (contoh: 192.168.1.100): " ip_address
            if [[ $ip_address =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
                echo "Menambahkan akses untuk IP: $ip_address"
                sudo ufw allow from $ip_address to any port 3000 comment "Next.js App - $ip_address"
                echo "✅ IP $ip_address berhasil ditambahkan!"
            else
                echo "❌ Format IP tidak valid!"
            fi
            ;;
        2)
            read -p "Masukkan Range IP (contoh: 192.168.2.0/24): " ip_range
            if [[ $ip_range =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}/[0-9]{1,2}$ ]]; then
                echo "Menambahkan akses untuk range: $ip_range"
                sudo ufw allow from $ip_range to any port 3000 comment "Next.js App - $ip_range"
                echo "✅ Range $ip_range berhasil ditambahkan!"
            else
                echo "❌ Format range tidak valid!"
            fi
            ;;
        3)
            echo "IP yang tersedia di sistem ini:"
            ip addr show | grep -E "inet [0-9]" | grep -v "127.0.0.1" | nl | while read num line; do
                ip=$(echo "$line" | awk '{print $3}' | cut -d'/' -f1)
                interface=$(echo "$line" | awk '{print $NF}')
                echo "   $num. $ip ($interface)"
            done
            read -p "Pilih nomor IP: " ip_num
            selected_ip=$(ip addr show | grep -E "inet [0-9]" | grep -v "127.0.0.1" | sed -n "${ip_num}p" | awk '{print $2}' | cut -d'/' -f1)
            if [ ! -z "$selected_ip" ]; then
                echo "Menambahkan akses untuk IP: $selected_ip"
                sudo ufw allow from $selected_ip to any port 3000 comment "Next.js App - $selected_ip"
                echo "✅ IP $selected_ip berhasil ditambahkan!"
            else
                echo "❌ Pilihan tidak valid!"
            fi
            ;;
        4)
            return
            ;;
        *)
            echo "❌ Pilihan tidak valid!"
            ;;
    esac
}

# Function to remove IP access
remove_ip_access() {
    echo
    echo "➖ Menghapus Akses IP:"
    echo "----------------------------------------------"
    
    echo "Aturan firewall untuk port 3000:"
    sudo ufw status numbered | grep "3000" | nl
    
    read -p "Masukkan nomor aturan yang ingin dihapus: " rule_num
    
    # Get the actual rule number from UFW
    actual_rule=$(sudo ufw status numbered | grep "3000" | sed -n "${rule_num}p" | grep -oP '^\[\s*\K\d+')
    
    if [ ! -z "$actual_rule" ]; then
        echo "Menghapus aturan nomor $actual_rule..."
        sudo ufw delete $actual_rule
        echo "✅ Aturan berhasil dihapus!"
    else
        echo "❌ Nomor aturan tidak valid!"
    fi
}

# Function to test access
test_access() {
    echo
    echo "🧪 Test Akses Next.js App:"
    echo "----------------------------------------------"
    
    echo "📍 Test dari localhost:"
    localhost_test=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 --connect-timeout 5)
    if [ "$localhost_test" = "200" ]; then
        echo "✅ BERHASIL - Next.js dapat diakses dari localhost"
    else
        echo "❌ GAGAL - Next.js tidak dapat diakses dari localhost (HTTP $localhost_test)"
    fi
    
    echo
    echo "📍 URL Akses Next.js App:"
    ip addr show | grep -E "inet [0-9]" | grep -v "127.0.0.1" | while read line; do
        ip=$(echo "$line" | awk '{print $2}' | cut -d'/' -f1)
        interface=$(echo "$line" | awk '{print $NF}')
        echo "   • http://$ip:3000 ($interface)"
    done
    echo "   • http://localhost:3000 (localhost)"
}

# Main menu
while true; do
    clear
    echo "=============================================="
    echo "    Next.js IP Configuration Manager"
    echo "=============================================="
    
    show_network_info
    show_current_rules
    
    echo
    echo "📋 Menu Pilihan:"
    echo "----------------------------------------------"
    echo "1. 🌐 Tampilkan Info Network"
    echo "2. ➕ Tambah IP/Range Akses Baru"
    echo "3. ➖ Hapus Akses IP"
    echo "4. 🧪 Test Akses Next.js"
    echo "5. 🔄 Refresh Tampilan"
    echo "6. 🚪 Keluar"
    echo
    
    read -p "Pilih menu (1-6): " main_choice
    
    case $main_choice in
        1)
            clear
            show_network_info
            read -p "Tekan Enter untuk kembali..."
            ;;
        2)
            add_ip_access
            read -p "Tekan Enter untuk kembali..."
            ;;
        3)
            remove_ip_access
            read -p "Tekan Enter untuk kembali..."
            ;;
        4)
            test_access
            read -p "Tekan Enter untuk kembali..."
            ;;
        5)
            continue
            ;;
        6)
            echo "Terima kasih!"
            exit 0
            ;;
        *)
            echo "❌ Pilihan tidak valid!"
            sleep 2
            ;;
    esac
done
