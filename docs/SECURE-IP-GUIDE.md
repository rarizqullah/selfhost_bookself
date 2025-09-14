# 🔒 Next.js Secure IP Management - Quick Guide

## ✅ Konfigurasi Keamanan Baru (LEBIH AMAN)

Semua IP range luas telah **DIHAPUS** dan diganti dengan **IP spesifik saja**.

### 🛡️ Status Keamanan Saat Ini:
- ❌ **DIBLOKIR**: Semua IP selain yang terdaftar
- ✅ **DIIZINKAN**: Hanya `127.0.0.1` (localhost) dan `192.168.1.3` (server IP)

---

## 🚀 Cara Menambah Device Baru

### Metode 1: Menggunakan Tool Interaktif (RECOMMENDED)
```bash
/home/rafirsqullah/Documents/bookshelf/scripts/secure-ip-manager.sh
```

### Metode 2: Quick Commands 
```bash
# Load commands
source /home/rafirsqullah/Documents/bookshelf/scripts/nextjs-ip-commands.sh

# Tambah IP
addip 192.168.1.50 "HP Android"

# Lihat IP yang diizinkan
listips

# Test akses
testaccess
```

### Metode 3: Manual UFW
```bash
# Format: sudo ufw allow from [IP] to any port 3000 comment "Next.js - [DESCRIPTION]"
sudo ufw allow from 192.168.1.75 to any port 3000 comment "Next.js - Laptop Teman"
```

---

## 📱 Skenario Praktis

### 1. Menambah HP/Tablet Anda
```bash
# 1. Cek IP HP (Settings > WiFi > Advanced/Detail)
# Misal IP: 192.168.1.55

# 2. Tambah akses
addip 192.168.1.55 "HP Samsung"

# 3. Akses di browser HP: http://192.168.1.3:3000
```

### 2. Menambah Laptop Teman/Keluarga
```bash
# 1. Pastikan laptop connect WiFi yang sama
# 2. Cek IP laptop (ipconfig di Windows / ip addr di Linux)
# Misal IP: 192.168.1.88

# 3. Tambah akses
addip 192.168.1.88 "Laptop Adik"

# 4. Laptop bisa akses: http://192.168.1.3:3000
```

### 3. Menambah Device Kantor (Remote)
```bash
# HATI-HATI! Pastikan ini IP yang aman
addip 203.142.75.100 "Kantor - IP Static"
```

---

## 🔍 Network Scanner (Cari Device Otomatis)

### Menggunakan Tool:
```bash
# Jalankan secure IP manager
/home/rafirsqullah/Documents/bookshelf/scripts/secure-ip-manager.sh

# Pilih menu: 3. Scan Network untuk Device
# Akan menampilkan semua device aktif di network
```

### Manual dengan nmap:
```bash
# Install nmap jika belum ada
sudo apt install nmap

# Scan network
nmap -sn 192.168.1.0/24

# Contoh hasil:
# Nmap scan report for 192.168.1.50
# Nmap scan report for 192.168.1.75 
# dst...
```

---

## 🧪 Test Keamanan

### Test Akses Berhasil:
```bash
testaccess
# Harusnya:
# ✅ Localhost: OK 
# ✅ Server IP: OK
```

### Test dari Device Lain:
```bash
# Dari HP/laptop yang sudah ditambah IP-nya
# Buka browser: http://192.168.1.3:3000
# Harusnya bisa akses Next.js app
```

### Test Keamanan (Device Tidak Diizinkan):
```bash
# Dari device yang IP-nya belum ditambah
# Buka browser: http://192.168.1.3:3000  
# Harusnya: Connection refused / Timeout
```

---

## 📋 Commands Cheat Sheet

```bash
# Load quick commands
source /home/rafirsqullah/Documents/bookshelf/scripts/nextjs-ip-commands.sh

# Tambah IP
addip 192.168.1.50 "HP Android"

# Hapus IP  
removeip 192.168.1.50

# Lihat semua IP yang diizinkan
listips

# Info server
serverinfo

# Test akses
testaccess

# Help
nextjs-help
```

---

## ⚠️ Keamanan Tips

### ✅ AMAN - Boleh Ditambahkan:
- IP private: `192.168.x.x`, `10.x.x.x`, `172.16-31.x.x`
- Device di WiFi rumah/kantor yang sama
- IP specific untuk device yang dikenal

### ❌ BERBAHAYA - JANGAN Ditambahkan:
- Range luas: `192.168.1.0/24`, `0.0.0.0/0`
- IP public sembarangan
- Device tidak dikenal

### 💡 Best Practice:
- **Gunakan IP spesifik** untuk setiap device
- **Berikan nama yang jelas** (contoh: "HP John", "Laptop Kantor")
- **Hapus akses** device yang sudah tidak digunakan
- **Scan network** secara berkala untuk monitoring

---

## 📞 Troubleshooting

### Jika Device Tidak Bisa Akses:
```bash
# 1. Cek IP device sudah ditambah belum
listips

# 2. Cek IP device benar atau tidak
# Di device: ip addr (Linux) / ipconfig (Windows)

# 3. Test dari server dulu
testaccess

# 4. Cek firewall
sudo ufw status numbered
```

### Jika Next.js Tidak Running:
```bash
# Cek Next.js running
curl http://localhost:3000

# Jika gagal, start Next.js
cd /home/rafirsqullah/Documents/bookshelf
npm run dev
# atau
bun dev
```

---

**🔒 Status: MAXIMUM SECURITY - Hanya IP spesifik yang diizinkan!**
