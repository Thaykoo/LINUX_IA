#!/bin/bash

# Script de sauvegarde automatique pour Nextcloud
# Ce script sauvegarde la base de données et les fichiers utilisateurs

BACKUP_DIR="/home/matheo/Bureau/LINUX_IA/tp2_nextcloud/backups"
DATE=$(date +%Y%m%d_%H%M%S)

echo "=== SAUVEGARDE NEXTCLOUD - $DATE ==="

# Créer le répertoire de sauvegarde s'il n'existe pas
mkdir -p "$BACKUP_DIR"

# 1. Sauvegarde de la base de données PostgreSQL
echo "📦 Sauvegarde de la base de données..."
docker compose exec postgres pg_dump -U nextcloud nextcloud > "$BACKUP_DIR/nextcloud_db_$DATE.sql"

# 2. Sauvegarde des données Nextcloud (volumes)
echo "📁 Sauvegarde des données utilisateurs..."
docker run --rm -v tp2_nextcloud_nextcloud_data:/data -v "$BACKUP_DIR":/backup alpine tar czf /backup/nextcloud_data_$DATE.tar.gz -C /data .

# 3. Sauvegarde de la configuration
echo "⚙️  Sauvegarde de la configuration..."
tar czf "$BACKUP_DIR/nextcloud_config_$DATE.tar.gz" docker-compose.yml nginx/ postgres/

# 4. Nettoyage des anciennes sauvegardes (garde les 7 dernières)
echo "🧹 Nettoyage des anciennes sauvegardes..."
find "$BACKUP_DIR" -name "nextcloud_*" -type f -mtime +7 -delete

# 5. Affichage du résumé
echo ""
echo "✅ Sauvegarde terminée !"
echo "📍 Emplacement: $BACKUP_DIR"
echo "📊 Taille des sauvegardes:"
ls -lh "$BACKUP_DIR/"*$DATE*

echo ""
echo "=== FIN DE LA SAUVEGARDE ==="