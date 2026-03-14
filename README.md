# n8n - Automatizacion en VPS

Despliegue de [n8n](https://n8n.io) con Docker Compose, PostgreSQL como base de datos.

## Requisitos

- VPS con Ubuntu 22.04+ (minimo 1GB RAM, 1 vCPU)
- Dominio apuntando a la IP del VPS (opcional pero recomendado)

## Inicio rapido

```bash
# 1. Clonar el repositorio
git clone <url-del-repo> && cd n8n

# 2. Ejecutar el setup
./setup.sh

# 3. Editar la configuracion
nano .env

# 4. Iniciar n8n
docker compose up -d
```

## Estructura

```
.
├── docker-compose.yml   # Servicios: n8n + PostgreSQL
├── .env.example         # Variables de configuracion (plantilla)
├── setup.sh             # Script de setup automatico
└── README.md
```

## Comandos utiles

```bash
# Ver logs en tiempo real
docker compose logs -f n8n

# Detener todos los servicios
docker compose down

# Actualizar n8n a la ultima version
docker compose pull && docker compose up -d

# Backup de la base de datos
docker exec n8n-postgres pg_dump -U n8n n8n > backup_$(date +%Y%m%d).sql

# Restaurar backup
cat backup.sql | docker exec -i n8n-postgres psql -U n8n n8n
```

## Configuracion con dominio y HTTPS

Si tienes un dominio, puedes usar Nginx + Certbot como reverse proxy:

```bash
# Instalar Nginx y Certbot
sudo apt install nginx certbot python3-certbot-nginx -y

# Crear config de Nginx
sudo tee /etc/nginx/sites-available/n8n << 'EOF'
server {
    server_name tu-dominio.com;
    location / {
        proxy_pass http://localhost:5678;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        chunked_transfer_encoding off;
        proxy_buffering off;
        proxy_cache off;
    }
}
EOF

sudo ln -s /etc/nginx/sites-available/n8n /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx

# Obtener certificado SSL
sudo certbot --nginx -d tu-dominio.com
```
