# 📋 Panduan IP Configuration untuk Next.js App

## 🌐 Informasi Network Saat Ini

### IP Address Server Anda:
- **192.168.1.3** (wlp4s0) - Network Utama WiFi/LAN
- **172.17.0.1** (docker0) - Docker Network  
- **172.18.0.1** (br-xxx) - Docker Compose Network
- **172.16.0.2** (br-xxx) - Docker Custom Network

### Gateway/Router:
- **192.168.1.1** via wlp4s0

## 🔥 Konfigurasi Firewall Saat Ini

Next.js App (port 3000) dapat diakses dari:
- ✅ **192.168.1.0/24** (Seluruh network 192.168.1.x)
- ✅ **192.168.0.0/24** (Seluruh network 192.168.0.x)
- ✅ **127.0.0.1** (localhost)

## 🚀 Cara Menambah IP Baru

### Metode 1: Menggunakan Script Otomatis
```bash
/home/rafirsqullah/Documents/bookshelf/scripts/manage-nextjs-access.sh
```

### Metode 2: Manual dengan UFW
```bash
# Untuk IP tunggal
sudo ufw allow from [IP_ADDRESS] to any port 3000 comment "Next.js App - [DESCRIPTION]"

# Contoh:
sudo ufw allow from 192.168.2.100 to any port 3000 comment "Next.js App - Laptop Kantor"

# Untuk range IP
sudo ufw allow from 192.168.2.0/24 to any port 3000 comment "Next.js App - Network Kantor"

# Untuk IP public (HATI-HATI!)
sudo ufw allow from 203.142.75.100 to any port 3000 comment "Next.js App - IP Public Tertentu"
```

## 📱 URL Akses Next.js App

Setelah IP ditambahkan, akses melalui:

### Dari Localhost:
- http://localhost:3000

### Dari Network Lokal (192.168.1.x):
- http://192.168.1.3:3000

### Dari IP yang Diizinkan:
- http://[server-ip]:3000

## 🧪 Cara Test Akses

### Test dari Server:
```bash
curl http://localhost:3000
```

### Test dari Device Lain:
```bash
curl http://192.168.1.3:3000
```

### Atau buka di browser:
```
http://192.168.1.3:3000
```

## 📋 Contoh Skenario Penambahan IP

### Skenario 1: Menambah Laptop/HP di Network yang Sama
```bash
# Cek IP device yang ingin akses
ip addr  # atau ifconfig

# Jika IP device: 192.168.1.50
sudo ufw allow from 192.168.1.50 to any port 3000 comment "Next.js App - Laptop John"
```

### Skenario 2: Menambah Seluruh Network Kantor
```bash
# Jika network kantor: 10.0.0.0/24
sudo ufw allow from 10.0.0.0/24 to any port 3000 comment "Next.js App - Network Kantor"
```

### Skenario 3: Menambah IP Public (Remote Access)
```bash
# HATI-HATI! Pastikan ini IP yang aman
sudo ufw allow from 203.142.75.100 to any port 3000 comment "Next.js App - Remote Office"
```

## 🔧 Troubleshooting

### Jika Tidak Bisa Akses:

1. **Cek Firewall:**
```bash
sudo ufw status numbered | grep 3000
```

2. **Cek Next.js Running:**
```bash
curl http://localhost:3000
```

3. **Cek Port Binding:**
```bash
ss -tlnp | grep :3000
```

4. **Test Connectivity:**
```bash
# Dari device lain
ping 192.168.1.3
telnet 192.168.1.3 3000
```

## ⚠️ Tips Keamanan

### DO's:
- ✅ Gunakan range IP lokal (192.168.x.x, 10.x.x.x)
- ✅ Tambahkan deskripsi yang jelas
- ✅ Test akses setelah menambah IP
- ✅ Hapus IP yang tidak lagi digunakan

### DON'Ts:
- ❌ Jangan buka untuk semua IP (0.0.0.0/0)
- ❌ Jangan tambah IP public tanpa VPN
- ❌ Jangan lupa hapus akses sementara
- ❌ Jangan expose tanpa authentication

## 📞 Quick Commands

```bash
# Lihat semua aturan firewall
sudo ufw status numbered

# Hapus aturan berdasarkan nomor
sudo ufw delete [nomor]

# Reload firewall
sudo ufw reload

# Cek IP sendiri
ip addr show | grep "inet " | grep -v "127.0.0.1"

# Test akses Next.js
curl -I http://localhost:3000
```
