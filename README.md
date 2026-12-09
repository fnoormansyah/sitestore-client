# Panduan Pemasangan Paket Toko Resmi SiteStore (Server VPS Pembeli)

Folder ini berisi seluruh file yang dibutuhkan untuk menjalankan toko online **SiteStore** pada server VPS milik Anda sendiri.

---

## Daftar File di Dalam Paket Ini
- `docker-compose.yml` : Pengatur layanan utama toko, Panel Admin, database, dan SSL otomatis.
- `.env.example` : Contoh lembar pengaturan alamat domain, kata sandi awal, dan kunci lisensi.
- `install.sh` : Skrip pemasangan otomatis satu langkah untuk VPS Linux.
- `Caddyfile` : Pengaturan pengaman HTTPS otomatis untuk domain toko dan domain Panel Admin.
- `nginx.conf.example` : Contoh pengaturan tambahan bila VPS Anda sudah memakai Nginx atau panel hosting sendiri.
- `COMMERCIAL_LICENSE_TERMS.md` & `LICENSE.txt` : Dokumen resmi ketentuan lisensi satu domain.

---

## 1. Syarat Server & Pengaturan Domain
1. Gunakan **VPS Linux** (disarankan Ubuntu 22.04 atau 24.04, minimal RAM 2 GB) yang sudah terpasang **Docker** dan **Docker Compose**.
2. Buka pengaturan DNS pada penyedia domain Anda (misal Cloudflare, Niagahoster, atau Rumahweb), lalu arahkan **A Record** kedua alamat berikut ke alamat IP VPS Anda:
   - Domain toko utama, contoh: `toko-anda.com` (serta `www.toko-anda.com`)
   - Subdomain Panel Admin, contoh: `admin.toko-anda.com`

---

## 2. Unduh Paket & Isi Kunci Lisensi
1. Masuk ke VPS Anda lalu unduh repositori installer ini ke folder `/opt/sitestore`:
   ```bash
   git clone https://github.com/fnoormansyah/sitestore-client.git /opt/sitestore
   cd /opt/sitestore
   ```
2. Salin file contoh konfigurasi menjadi `.env`:
   ```bash
   cp .env.example .env
   ```
3. Buka file `.env` (contoh: `nano .env`) dan sesuaikan bagian berikut:
   - `STOREFRONT_DOMAIN` dan `STOREFRONT_PUBLIC_URL` : Isi dengan alamat domain toko Anda.
   - `ADMIN_DOMAIN` dan `ADMIN_PUBLIC_URL` : Isi dengan alamat subdomain Panel Admin Anda.
   - `LICENSE_KEY` : Tempelkan kode lisensi resmi (`SS1....`) yang diberikan oleh tim SiteStore sesuai domain Anda.
   - `DEFAULT_ADMIN_EMAIL` dan `DEFAULT_ADMIN_PASSWORD` : Isi email dan kata sandi awal untuk akun pemilik toko.
   - `POSTGRES_PASSWORD` dan `REDIS_PASSWORD` : Ganti dengan kata sandi acak yang kuat.
   - *(Catatan: Jika VPS Anda sudah memakai Nginx / aaPanel pada port 80 dan 443, ubah `ENABLE_BUILTIN_PROXY=false` lalu gunakan panduan pada `nginx.conf.example`).*

---

## 3. Menjalankan Toko Online
Jalankan perintah instalasi otomatis berikut:
```bash
chmod +x install.sh
./install.sh
```
Skrip tersebut akan memuat paket aplikasi, menyalakan database dan seluruh layanan toko, mengaktifkan sertifikat HTTPS otomatis, serta memastikan status lisensi domain Anda aktif.

---

## 4. Langkah Awal di Panel Admin Setelah Toko Aktif
1. Buka alamat `ADMIN_PUBLIC_URL` Anda di browser, lalu masuk memakai email dan kata sandi awal yang Anda isi di `.env`.
2. Buka menu **Pengaturan > Sistem & Data > Informasi Sistem** dan pastikan lencana tertulis **Lisensi Resmi Aktif**.
3. Jika terdapat data contoh bawaan dan Anda siap mengisi produk asli, gunakan menu **Pengaturan > Sistem & Data > Reset Data Demo**.
4. Lengkapi identitas toko, logo, warna tema, alamat gudang, nomor WhatsApp resmi, serta halaman kebijakan toko pada menu **Pengaturan > Profil Toko** dan **Kontak & Alamat**.
5. Hubungkan akun kurir pengiriman **Biteship**, pembayaran otomatis **Duitku**, serta notifikasi WhatsApp (**Fonnte** atau **BalesOtomatis.id**) langsung dari menu **Pengaturan**.
6. Jika Anda menggunakan Cloudflare dengan tanda awan oranye (*Proxied*), tambahkan aturan pengecualian keamanan (*WAF Skip*) untuk dua jalur berikut agar laporan otomatis dari kurir dan pembayaran tidak terhambat:
   - `/api/v1/webhooks/biteship`
   - `/api/v1/webhooks/duitku`
