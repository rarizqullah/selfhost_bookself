#!/bin/bash

echo "=============================================="
echo "   Next.js Secure IP Management Tool"
echo "=============================================="
echo

# Colors for better display
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to show current server info
show_server_info() {
    echo -e "${BLUE}🖥️  Informasi Server:${NC}"
    echo "----------------------------------------------"
    
    # Server IP
    server_ip=$(ip addr show | grep "inet " | grep -v "127.0.0.1" | head -1 | awk '{print $2}' | cut -d'/' -f1)
    echo -e "📍 IP Server: ${GREEN}$server_ip${NC}"
    
    # Gateway
    gateway=$(ip route | grep default | awk '{print $3}')
    echo -e "🌐 Gateway: ${GREEN}$gateway${NC}"
    
    # Network interface
    interface=$(ip route | grep default | awk '{print $5}')
    echo -e "🔌 Interface: ${GREEN}$interface${NC}"
    
    echo
}

# Function to show current allowed IPs
show_allowed_ips() {
    echo -e "${BLUE}🔒 IP yang Diizinkan Akses Next.js (Port 3000):${NC}"
    echo "----------------------------------------------"
    
    allowed_rules=$(sudo ufw status numbered | grep "3000" | grep "ALLOW IN")
    
    if [ -z "$allowed_rules" ]; then
        echo -e "${RED}❌ Tidak ada IP yang diizinkan selain localhost${NC}"
    else
        echo "$allowed_rules" | while read line; do
            rule_num=$(echo "$line" | grep -oP '^\[\s*\K\d+')
            ip_address=$(echo "$line" | grep -oP 'from \K[^\s]+')
            comment=$(echo "$line" | grep -oP 'comment.*$' | sed 's/comment //')
            echo -e "   ${GREEN}[$rule_num]${NC} $ip_address ${YELLOW}($comment)${NC}"
        done
    fi
    echo
}

# Function to validate IP address
validate_ip() {
    local ip=$1
    if [[ $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        IFS='.' read -ra ADDR <<< "$ip"
        for i in "${ADDR[@]}"; do
            if [[ $i -gt 255 ]]; then
                return 1
            fi
        done
        return 0
    else
        return 1
    fi
}

# Function to check if IP is safe (private network)
is_safe_ip() {
    local ip=$1
    
    # Private IP ranges
    if [[ $ip =~ ^10\. ]] || \
       [[ $ip =~ ^192\.168\. ]] || \
       [[ $ip =~ ^172\.(1[6-9]|2[0-9]|3[0-1])\. ]] || \
       [[ $ip =~ ^127\. ]]; then
        return 0
    else
        return 1
    fi
}

# Function to add specific IP
add_specific_ip() {
    echo -e "${YELLOW}➕ Menambah IP Spesifik:${NC}"
    echo "----------------------------------------------"
    
    read -p "Masukkan IP Address yang ingin diizinkan: " ip_address
    
    # Validate IP format
    if ! validate_ip "$ip_address"; then
        echo -e "${RED}❌ Format IP tidak valid!${NC}"
        return 1
    fi
    
    # Check if IP is safe
    if ! is_safe_ip "$ip_address"; then
        echo -e "${RED}⚠️  WARNING: IP ini terlihat seperti IP Public!${NC}"
        read -p "Apakah Anda yakin ingin menambahkan IP public? (yes/no): " confirm
        if [[ $confirm != "yes" ]]; then
            echo "Dibatalkan."
            return 1
        fi
    fi
    
    # Check if IP already exists
    existing=$(sudo ufw status | grep "from $ip_address")
    if [ ! -z "$existing" ]; then
        echo -e "${RED}❌ IP $ip_address sudah ada dalam aturan firewall!${NC}"
        return 1
    fi
    
    read -p "Masukkan deskripsi untuk IP ini (contoh: HP Android, Laptop Kantor): " description
    
    if [ -z "$description" ]; then
        description="Device"
    fi
    
    # Add the rule
    echo "Menambahkan akses untuk IP: $ip_address..."
    sudo ufw allow from $ip_address to any port 3000 comment "Next.js - $description"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ IP $ip_address berhasil ditambahkan!${NC}"
        echo -e "${BLUE}🔗 URL Akses: http://$ip_address:3000${NC}"
    else
        echo -e "${RED}❌ Gagal menambahkan IP!${NC}"
    fi
}

# Function to remove specific IP
remove_specific_ip() {
    echo -e "${YELLOW}➖ Menghapus IP Spesifik:${NC}"
    echo "----------------------------------------------"
    
    # Show current rules with numbers
    rules=$(sudo ufw status numbered | grep "3000" | grep "ALLOW IN")
    
    if [ -z "$rules" ]; then
        echo -e "${RED}❌ Tidak ada aturan IP untuk dihapus${NC}"
        return 1
    fi
    
    echo "Aturan yang tersedia:"
    echo "$rules" | nl -w2 -s'. '
    echo
    
    read -p "Pilih nomor aturan yang ingin dihapus (1-$(echo "$rules" | wc -l)): " choice
    
    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt $(echo "$rules" | wc -l) ]; then
        echo -e "${RED}❌ Pilihan tidak valid!${NC}"
        return 1
    fi
    
    # Get the actual UFW rule number
    selected_rule=$(echo "$rules" | sed -n "${choice}p")
    ufw_rule_num=$(echo "$selected_rule" | grep -oP '^\[\s*\K\d+')
    ip_to_remove=$(echo "$selected_rule" | grep -oP 'from \K[^\s]+')
    
    echo -e "Akan menghapus akses untuk IP: ${RED}$ip_to_remove${NC}"
    read -p "Apakah Anda yakin? (y/n): " confirm
    
    if [[ $confirm == "y" || $confirm == "Y" ]]; then
        sudo ufw delete $ufw_rule_num
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ IP $ip_to_remove berhasil dihapus!${NC}"
        else
            echo -e "${RED}❌ Gagal menghapus IP!${NC}"
        fi
    else
        echo "Dibatalkan."
    fi
}

# Function to scan network for devices
scan_network() {
    echo -e "${YELLOW}🔍 Memindai Network untuk Device Aktif:${NC}"
    echo "----------------------------------------------"
    
    # Get current network
    network=$(ip route | grep "192.168" | grep "/" | head -1 | awk '{print $1}')
    
    if [ -z "$network" ]; then
        echo -e "${RED}❌ Tidak dapat mendeteksi network lokal${NC}"
        return 1
    fi
    
    echo -e "Memindai network: ${GREEN}$network${NC}"
    echo "Tunggu sebentar..."
    echo
    
    # Use nmap if available, otherwise use ping
    if command -v nmap &> /dev/null; then
        nmap -sn $network 2>/dev/null | grep -E "Nmap scan report|MAC Address" | paste - - | while read line; do
            ip=$(echo "$line" | grep -oP 'for \K[^\s]+')
            mac=$(echo "$line" | grep -oP 'MAC Address: \K[^\s]+' || echo "N/A")
            vendor=$(echo "$line" | grep -oP 'MAC Address: [^\s]+ \(\K[^)]+' || echo "Unknown")
            if [ "$ip" != "" ]; then
                echo -e "📱 ${GREEN}$ip${NC} - MAC: $mac ($vendor)"
            fi
        done
    else
        echo "Tool nmap tidak tersedia, menggunakan ping scan..."
        base_ip=$(echo $network | cut -d'.' -f1-3)
        for i in {1..254}; do
            ip="$base_ip.$i"
            if ping -c 1 -W 1 $ip &>/dev/null; then
                echo -e "📱 ${GREEN}$ip${NC} - Device Aktif"
            fi
        done
    fi
    echo
}

# Function to add device from scan
add_from_scan() {
    echo -e "${YELLOW}📱 Tambah Device dari Hasil Scan:${NC}"
    echo "----------------------------------------------"
    
    read -p "Masukkan IP device dari hasil scan di atas: " scanned_ip
    
    if validate_ip "$scanned_ip"; then
        read -p "Masukkan nama/deskripsi device (contoh: HP Iphone, Laptop Dell): " device_name
        
        if [ -z "$device_name" ]; then
            device_name="Scanned Device"
        fi
        
        echo "Menambahkan akses untuk device: $device_name ($scanned_ip)"
        sudo ufw allow from $scanned_ip to any port 3000 comment "Next.js - $device_name"
        
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ Device $device_name berhasil ditambahkan!${NC}"
        else
            echo -e "${RED}❌ Gagal menambahkan device!${NC}"
        fi
    else
        echo -e "${RED}❌ IP tidak valid!${NC}"
    fi
}

# Function to test access
test_access() {
    echo -e "${YELLOW}🧪 Test Akses Next.js:${NC}"
    echo "----------------------------------------------"
    
    server_ip=$(ip addr show | grep "inet " | grep -v "127.0.0.1" | head -1 | awk '{print $2}' | cut -d'/' -f1)
    
    echo "📍 Test akses dari localhost:"
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 --connect-timeout 5 | grep -q "200"; then
        echo -e "${GREEN}✅ BERHASIL - http://localhost:3000${NC}"
    else
        echo -e "${RED}❌ GAGAL - http://localhost:3000${NC}"
    fi
    
    echo
    echo "📍 Test akses dari IP server:"
    if curl -s -o /dev/null -w "%{http_code}" http://$server_ip:3000 --connect-timeout 5 | grep -q "200"; then
        echo -e "${GREEN}✅ BERHASIL - http://$server_ip:3000${NC}"
    else
        echo -e "${RED}❌ GAGAL - http://$server_ip:3000${NC}"
    fi
    
    echo
    echo -e "${BLUE}🔗 URL yang bisa digunakan:${NC}"
    echo "   • http://localhost:3000 (dari server)"
    echo "   • http://$server_ip:3000 (dari device yang diizinkan)"
}

# Function to show security tips
show_security_tips() {
    echo -e "${BLUE}🛡️  Tips Keamanan:${NC}"
    echo "----------------------------------------------"
    echo -e "${GREEN}✅ AMAN:${NC}"
    echo "   • IP private (192.168.x.x, 10.x.x.x, 172.16-31.x.x)"
    echo "   • Device di network lokal yang Anda kenal"
    echo "   • IP spesifik, bukan range besar"
    echo
    echo -e "${RED}❌ BERBAHAYA:${NC}"
    echo "   • IP public sembarangan"
    echo "   • Range 0.0.0.0/0 (semua IP)"
    echo "   • Device yang tidak dikenal"
    echo
    echo -e "${YELLOW}💡 REKOMENDASI:${NC}"
    echo "   • Gunakan IP spesifik untuk setiap device"
    echo "   • Berikan nama yang jelas untuk setiap device"
    echo "   • Hapus akses device yang sudah tidak digunakan"
    echo "   • Scan network secara berkala"
    echo
}

# Main menu
while true; do
    clear
    echo -e "${BLUE}=============================================="
    echo "   Next.js Secure IP Management Tool"
    echo -e "===============================================${NC}"
    echo
    
    show_server_info
    show_allowed_ips
    
    echo -e "${BLUE}📋 Menu Pilihan:${NC}"
    echo "----------------------------------------------"
    echo "1. ➕ Tambah IP Spesifik"
    echo "2. ➖ Hapus IP Spesifik"
    echo "3. 🔍 Scan Network untuk Device"
    echo "4. 📱 Tambah Device dari Scan"
    echo "5. 🧪 Test Akses Next.js"
    echo "6. 🛡️  Tips Keamanan"
    echo "7. 🔄 Refresh Tampilan"
    echo "8. 🚪 Keluar"
    echo
    
    read -p "Pilih menu (1-8): " choice
    
    case $choice in
        1)
            add_specific_ip
            read -p "Tekan Enter untuk kembali..."
            ;;
        2)
            remove_specific_ip
            read -p "Tekan Enter untuk kembali..."
            ;;
        3)
            scan_network
            read -p "Tekan Enter untuk kembali..."
            ;;
        4)
            add_from_scan
            read -p "Tekan Enter untuk kembali..."
            ;;
        5)
            test_access
            read -p "Tekan Enter untuk kembali..."
            ;;
        6)
            show_security_tips
            read -p "Tekan Enter untuk kembali..."
            ;;
        7)
            continue
            ;;
        8)
            echo -e "${GREEN}Terima kasih! Keamanan Next.js App Anda sudah lebih baik! 🔒${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}❌ Pilihan tidak valid!${NC}"
            sleep 2
            ;;
    esac
done
