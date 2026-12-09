#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=============================================================="
echo "INSTALASI SERVER TOKO RESMI SITESTORE"
echo "=============================================================="

if ! command -v docker >/dev/null 2>&1; then
  echo "[Gagal] Docker belum terpasang di VPS ini. Pasang Docker terlebih dahulu."
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "[Gagal] Plugin 'docker compose' belum terpasang di VPS ini."
  exit 1
fi

if [ ! -f ".env" ]; then
  echo "[Gagal] File .env belum ditemukan."
  echo "Salin terlebih dahulu: cp .env.example .env lalu isi domain dan LICENSE_KEY Anda."
  exit 1
fi

set -a
. ./.env
set +a

if [ -z "${LICENSE_KEY:-}" ] || [[ "$LICENSE_KEY" == *"ISI_DENGAN_KUNCI_LISENSI"* ]]; then
  echo "[Gagal] Variabel LICENSE_KEY di dalam file .env belum diisi dengan kunci lisensi resmi."
  exit 1
fi

if [ -z "${STOREFRONT_PUBLIC_URL:-}" ] || [[ "$STOREFRONT_PUBLIC_URL" == *"toko-anda.com"* ]]; then
  echo "[Gagal] Variabel STOREFRONT_PUBLIC_URL di dalam file .env masih berisi domain contoh."
  exit 1
fi

if [ -f "sitestore-images.tar.gz" ]; then
  echo "[1/3] Memuat paket aplikasi SiteStore dari sitestore-images.tar.gz..."
  gzip -dc sitestore-images.tar.gz | docker load
else
  echo "[1/3] Mengunduh paket aplikasi resmi SiteStore dari container registry..."
  if [ -n "${REGISTRY_TOKEN:-}" ]; then
    echo "$REGISTRY_TOKEN" | docker login ghcr.io -u "${REGISTRY_USERNAME:-fnoormansyah}" --password-stdin
    docker compose pull api web admin
    docker logout ghcr.io >/dev/null 2>&1 || true
  else
    docker compose pull api web admin
  fi
fi

if [ "${ENABLE_BUILTIN_PROXY:-true}" = "true" ]; then
  echo "[2/3] Menyalakan seluruh layanan beserta SSL HTTPS otomatis (Caddy)..."
  docker compose --profile proxy up -d
else
  echo "[2/3] Menyalakan layanan inti SiteStore pada port lokal (mode Nginx eksternal)..."
  docker compose up -d
fi

echo "[3/3] Memeriksa kesehatan sistem dan status lisensi..."
API_PORT_CHECK="${API_LOCAL_PORT:-3003}"
READY=0
for _ in $(seq 1 30); do
  if HEALTH_JSON="$(wget -qO- "http://127.0.0.1:${API_PORT_CHECK}/api/v1/health" 2>/dev/null || curl -fsS "http://127.0.0.1:${API_PORT_CHECK}/api/v1/health" 2>/dev/null || true)"; then
    if [ -n "$HEALTH_JSON" ]; then
      READY=1
      echo "Respons kesehatan: $HEALTH_JSON"
      break
    fi
  fi
  sleep 2
done

if [ "$READY" -ne 1 ]; then
  echo "[Peringatan] Layanan masih dalam proses inisialisasi. Cek log dengan: docker compose logs -f api"
  exit 1
fi

echo "=============================================================="
echo "INSTALASI SITESTORE SELESAI"
echo "Etalase Toko : ${STOREFRONT_PUBLIC_URL}"
echo "Panel Admin  : ${ADMIN_PUBLIC_URL}"
echo "Segera masuk ke Panel Admin dan ubah kata sandi awal Anda."
echo "=============================================================="
