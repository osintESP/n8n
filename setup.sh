#!/bin/bash
set -e

echo "=== Setup de n8n en VPS ==="
echo ""

# Verificar que Docker esta instalado
if ! command -v docker &> /dev/null; then
    echo "Docker no esta instalado. Instalando..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker "$USER"
    echo "Docker instalado. Cierra sesion y vuelve a entrar para usar Docker sin sudo."
fi

# Verificar docker compose
if ! docker compose version &> /dev/null; then
    echo "ERROR: docker compose no esta disponible."
    exit 1
fi

# Crear .env si no existe
if [ ! -f .env ]; then
    cp .env.example .env
    # Generar encryption key automaticamente
    ENCRYPTION_KEY=$(openssl rand -hex 32)
    sed -i "s/^N8N_ENCRYPTION_KEY=$/N8N_ENCRYPTION_KEY=${ENCRYPTION_KEY}/" .env
    echo "Archivo .env creado. EDITA las passwords y el dominio antes de continuar:"
    echo "  nano .env"
    echo ""
    echo "Cuando termines, ejecuta:"
    echo "  docker compose up -d"
    exit 0
fi

echo "Iniciando n8n..."
docker compose up -d

echo ""
echo "=== n8n esta corriendo ==="
echo "Accede en: http://localhost:5678"
echo ""
echo "Comandos utiles:"
echo "  docker compose logs -f n8n    # Ver logs"
echo "  docker compose down            # Detener"
echo "  docker compose pull && docker compose up -d  # Actualizar"
