#!/usr/bin/env bash
# Despliegue maestro reproducible - Homelab Istmo SOC (Reto 6 - Alcaldía de Valle Escondido)
# Diseñado para ejecutarse en Ubuntu Server 24.04 LTS limpio (UBU-SOC - 10.10.10.20)
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "=== [1/6] Preparando entorno base en Ubuntu 24.04 (UBU-SOC) ==="

# 0. Verificar archivo .env en la raíz del repositorio
if [[ ! -f "$BASE_DIR/.env" ]]; then
    echo "[!] No se encontró $BASE_DIR/.env."
    echo "    Ejecuta: cp .env.example .env  y define las contraseñas antes de desplegar."
    exit 1
fi

set -a
# shellcheck disable=SC1091
source "$BASE_DIR/.env"
set +a

# 1. Instalar Docker y Docker Compose si no están presentes
if ! command -v docker >/dev/null 2>&1; then
    echo "[+] Docker no detectado. Instalando Docker Engine y Compose..."
    sudo apt-get update -y
    sudo apt-get install -y ca-certificates curl gnupg
    curl -fsSL https://get.docker.com | sudo sh
    sudo usermod -aG docker "$USER" || true
fi

# 2. Configurar memoria virtual obligatoria para Wazuh Indexer
echo "=== [2/6] Ajustando vm.max_map_count=262144 ==="
sudo sysctl -w vm.max_map_count=262144
if ! grep -q "vm.max_map_count=262144" /etc/sysctl.conf; then
    echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf >/dev/null
fi

# 3. Generar certificados SSL de Wazuh si es primera instalación y existe el generador
echo "=== [3/6] Verificando certificados SSL locales de Wazuh ==="
WAZUH_DIR="$BASE_DIR/servicios/wazuh"
if [[ -d "$WAZUH_DIR" && -f "$WAZUH_DIR/generate-indexer-certs.yml" ]]; then
    if [[ ! -d "$WAZUH_DIR/config/wazuh_indexer_ssl_certs" ]]; then
        echo "[+] Generando certificados SSL locales de Wazuh..."
        (cd "$WAZUH_DIR" && sudo docker compose --env-file "$BASE_DIR/.env" -f generate-indexer-certs.yml run --rm generator)
    fi
else
    echo "[i] Nota: Si es un nodo nuevo sin certificados, genera primero config/wazuh_indexer_ssl_certs/ desde wazuh-docker v4.9.0."
fi

# 4. Asegurar carpeta de logs de Suricata antes de montar volúmenes en wazuh-agent
echo "=== [4/6] Preparando directorios de logs locales ==="
mkdir -p "$BASE_DIR/servicios/suricata/logs"

# 5. Levantar únicamente los stacks reales del Reto 6 en orden lógico
echo "=== [5/6] Levantando stacks Docker Compose del Reto 6 en orden ==="
ORDEN=(
    "wazuh"
    "suricata"
    "glpi"
    "concienciacion-gophish-mailhog"
    "wazuh-agent"
)

for stack_name in "${ORDEN[@]}"; do
    stack_dir="$BASE_DIR/servicios/$stack_name"
    if [[ -f "$stack_dir/docker-compose.yml" || -f "$stack_dir/docker-compose.yaml" ]]; then
        echo "[+] Levantando stack: servicios/$stack_name"
        (cd "$stack_dir" && sudo docker compose --env-file "$BASE_DIR/.env" up -d)
    else
        echo "[!] Advertencia: No se encontró docker-compose.yml en servicios/$stack_name"
    fi
done

# 6. Cargar reglas personalizadas de identidad (100600-100609) y local_rules.xml en Wazuh Manager
echo "=== [6/6] Cargando reglas UEBA personalizadas en Wazuh Manager ==="
WAZUH_MGR=$(sudo docker ps --format '{{.Names}}' | grep -i manager | head -n 1 || true)
if [[ -n "$WAZUH_MGR" ]]; then
    for rule_file in "$BASE_DIR"/servicios/wazuh/rules/*.xml; do
        [[ -f "$rule_file" ]] || continue
        sudo docker cp "$rule_file" "$WAZUH_MGR:/var/ossec/etc/rules/"
        echo "    -> Regla cargada: $(basename "$rule_file")"
    done
    sudo docker exec "$WAZUH_MGR" chown wazuh:wazuh /var/ossec/etc/rules/*.xml 2>/dev/null || true
    sudo docker restart "$WAZUH_MGR"
else
    echo "[!] No se detectó contenedor Wazuh Manager en ejecución para copiar reglas."
fi

echo ""
echo "=== DESPLIEGUE COMPLETADO — Estado de contenedores ==="
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
