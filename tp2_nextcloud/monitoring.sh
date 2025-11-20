#!/bin/bash

# Script de monitoring basique pour l'infrastructure Nextcloud
# Ce script collecte les statistiques de performance et les logs

echo "=== MONITORING INFRASTRUCTURE NEXTCLOUD ==="
echo "Date: $(date)"
echo ""

# 1. État des conteneurs
echo "📊 ÉTAT DES CONTENEURS:"
docker compose ps --format "table {{.Service}}\t{{.Status}}\t{{.Health}}"
echo ""

# 2. Utilisation des ressources
echo "🔧 UTILISATION DES RESSOURCES:"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}\t{{.BlockIO}}"
echo ""

# 3. Espace disque des volumes
echo "💾 ESPACE DISQUE DES VOLUMES:"
docker system df -v | grep -E "(nextcloud|postgres)"
echo ""

# 4. Logs d'erreurs récents (dernières 10 lignes)
echo "📋 LOGS D'ERREURS RÉCENTS:"
echo "--- PostgreSQL ---"
docker compose logs postgres --tail=5 | grep -i error || echo "Aucune erreur PostgreSQL"
echo ""
echo "--- Nextcloud ---"
docker compose logs nextcloud --tail=5 | grep -i -E "error|warning|fatal" || echo "Aucune erreur Nextcloud"
echo ""
echo "--- NGINX ---"
docker compose logs nginx --tail=5 | grep -i error || echo "Aucune erreur NGINX"
echo ""

# 5. Vérification connectivité
echo "🌐 TESTS DE CONNECTIVITÉ:"
echo "HTTP → HTTPS: $(curl -s -I http://nextcloud.local | head -1)"
echo "HTTPS: $(curl -s -I -k https://nextcloud.local | head -1)"
echo "Collabora Discovery: $(curl -s -I -k https://nextcloud.local/hosting/discovery | head -1)"
echo ""

# 6. Performance base de données
echo "🗄️  PERFORMANCE BASE DE DONNÉES:"
docker compose exec postgres psql -U nextcloud -d nextcloud -c "
SELECT 
    schemaname,
    tablename,
    attname,
    n_distinct,
    correlation
FROM pg_stats 
WHERE schemaname = 'public' 
ORDER BY tablename LIMIT 5;" 2>/dev/null || echo "Impossible d'accéder aux statistiques DB"

echo ""
echo "=== FIN DU MONITORING ==="