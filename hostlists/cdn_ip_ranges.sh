#!/bin/bash

BASE_URL="https://raw.githubusercontent.com/123jjck/cdn-ip-ranges/refs/heads/main"
OUTPUT_DIR="cdn_ip_ranges"
mkdir -p "$OUTPUT_DIR"

echo "Начинаю загрузку файлов с IPv4 адресами CDN-провайдеров..."

PROVIDERS=("hetzner" "aws" "cdn77" "ovh" "cloudflare" "contabo" "constant"
           "scaleway" "akamai" "oracle" "digitalocean" "cogent" "vercel")

download_file() {
    local provider=$1
    local filename="${provider}_plain_ipv4.txt"
    local url="$BASE_URL/$provider/$filename"
    local output_path="$OUTPUT_DIR/$filename"

    echo "Загружаю: $filename"

    if curl -s -f -L "$url" -o "$output_path"; then
        if [ -s "$output_path" ]; then
            echo "  ✓ Успешно загружено ($(wc -l < "$output_path") строк)"
        else
            echo "  ⚠ Файл пуст или не содержит данных"
        fi
    else
        echo "  ✗ Ошибка загрузки для $provider"
        rm -f "$output_path"
    fi
}

for provider in "${PROVIDERS[@]}"; do
    download_file "$provider"
done

echo "Загружаю общий файл со всеми IPv4 адресами..."
ALL_URL="$BASE_URL/all/all_plain_ipv4.txt"
ALL_OUTPUT="$OUTPUT_DIR/all_plain_ipv4.txt"

if curl -s -f -L "$ALL_URL" -o "$ALL_OUTPUT"; then
    if [ -s "$ALL_OUTPUT" ]; then
        echo "  ✓ Общий файл загружен ($(wc -l < "$ALL_OUTPUT") строк)"
    else
        echo "  ⚠ Общий файл пуст"
    fi
else
    echo "  ✗ Ошибка загрузки общего файла"
    rm -f "$ALL_OUTPUT"
fi

echo "Загрузка завершена!"
echo "Файлы сохранены в директории: $OUTPUT_DIR"
echo ""
echo "Содержимое директории:"
ls -la "$OUTPUT_DIR"/*.txt 2>/dev/null | awk '{print $9, "(" $5 " bytes)"}'
