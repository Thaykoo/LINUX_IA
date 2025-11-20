# TP2 - Infrastructure Nextcloud avec Docker Compose

## 📋 Architecture

Cette infrastructure déploie une stack Nextcloud complète et sécurisée :

```
                    Internet
                       ↓
              ┌────────────────┐
              │  NGINX (HTTPS) │  Port 443
              │ Reverse Proxy  │
              └────────┬───────┘
                       │
        ┌──────────────┴──────────────┐
        │                             │
        ▼                             ▼
┌──────────────┐            ┌──────────────┐
│  Nextcloud   │            │  Collabora   │
│   (App)      │            │   Online     │
└──────┬───────┘            └──────────────┘
       │
   ┌───┴────┐
   │        │
   ▼        ▼
┌─────┐  ┌──────┐
│Redis│  │ PostgreSQL │
└─────┘  └────────────┘
```

## 🚀 Services Déployés

| Service | Image | Port | Rôle |
|---------|-------|------|------|
| **Nextcloud** | `nextcloud:latest` | - | Application de cloud personnel |
| **PostgreSQL** | `postgres:15-alpine` | - | Base de données |
| **Redis** | `redis:alpine` | - | Cache et sessions |
| **Collabora** | `collabora/code:latest` | - | Suite bureautique en ligne |
| **NGINX** | `nginx:alpine` | 80, 443 | Reverse proxy HTTPS |

## 📦 Prérequis

- Docker & Docker Compose installés
- `mkcert` pour générer les certificats SSL locaux
- 4 Go RAM minimum

## 🔐 Génération des Certificats SSL

```bash
# Installer mkcert (si pas déjà fait)
# Sur Ubuntu/Debian :
sudo apt install libnss3-tools
wget https://github.com/FiloSottile/mkcert/releases/download/v1.4.4/mkcert-v1.4.4-linux-amd64
chmod +x mkcert-v1.4.4-linux-amd64
sudo mv mkcert-v1.4.4-linux-amd64 /usr/local/bin/mkcert

# Initialiser mkcert
mkcert -install

# Générer les certificats pour nextcloud.local
cd tp2_nextcloud
mkcert -cert-file certs/nextcloud.local.pem -key-file certs/nextcloud.local-key.pem nextcloud.local
```

## 🌐 Configuration /etc/hosts

Ajoutez cette ligne à `/etc/hosts` :

```bash
sudo nano /etc/hosts
# Ajouter :
127.0.0.1 nextcloud.local
```

## 🎯 Démarrage de l'Infrastructure

```bash
cd tp2_nextcloud

# Démarrer tous les services
docker compose up -d

# Vérifier l'état des services
docker compose ps

# Voir les logs
docker compose logs -f
```

## 📊 Accès aux Services

| Service | URL | Identifiants |
|---------|-----|--------------|
| **Nextcloud** | https://nextcloud.local | admin / admin_secure_password |
| **Collabora** | Intégré dans Nextcloud | - |

## 🔧 Configuration Post-Installation

### 1. Accéder à Nextcloud

1. Ouvrir https://nextcloud.local dans votre navigateur
2. Se connecter avec : `admin` / `admin_secure_password`

### 2. Configurer Collabora Online dans Nextcloud

1. Aller dans **Paramètres** → **Applications**
2. Rechercher et installer **"Nextcloud Office"** (ou "Collabora Online")
3. Aller dans **Paramètres** → **Collabora Online**
4. Utiliser le serveur Collabora intégré :
   - URL : `http://collabora:9980`

### 3. Vérifier PostgreSQL

```bash
# Se connecter à PostgreSQL
docker compose exec postgres psql -U nextcloud -d nextcloud

# Lister les tables
\dt

# Quitter
\q
```

### 4. Vérifier Redis

```bash
# Tester Redis
docker compose exec redis redis-cli ping
# Devrait retourner : PONG
```

## 📁 Structure des Fichiers

```
tp2_nextcloud/
├── docker-compose.yml          # Configuration Docker Compose
├── nginx/
│   ├── nginx.conf             # Configuration principale NGINX
│   └── conf.d/
│       └── nextcloud.conf     # Configuration reverse proxy Nextcloud
├── certs/
│   ├── nextcloud.local.pem    # Certificat SSL (généré)
│   └── nextcloud.local-key.pem # Clé privée SSL (générée)
└── README.md                   # Ce fichier
```

## 🗄️ Volumes Persistants

Les données sont stockées dans des volumes Docker :

- `postgres_data` : Base de données PostgreSQL
- `nextcloud_data` : Fichiers Nextcloud (données utilisateurs, config)

## 🛠️ Commandes Utiles

```bash
# Arrêter les services
docker compose down

# Arrêter et supprimer les volumes (⚠️ PERTE DE DONNÉES)
docker compose down -v

# Redémarrer un service spécifique
docker compose restart nextcloud

# Voir les logs d'un service
docker compose logs -f nextcloud

# Mettre à jour les images
docker compose pull
docker compose up -d
```

## 🔒 Sécurité

### Implémentée :
- ✅ HTTPS avec certificats SSL (mkcert)
- ✅ Headers de sécurité (HSTS, XSS Protection, etc.)
- ✅ PostgreSQL avec mot de passe
- ✅ Isolation réseau Docker
- ✅ Reverse proxy NGINX

### Recommandations pour la production :
- [ ] Changer tous les mots de passe par défaut
- [ ] Utiliser des certificats SSL Let's Encrypt
- [ ] Activer l'authentification 2FA
- [ ] Configurer des sauvegardes automatiques
- [ ] Limiter les tentatives de connexion
- [ ] Activer le pare-feu

## 🐛 Résolution de Problèmes

### Nextcloud n'est pas accessible

```bash
# Vérifier que tous les services sont démarrés
docker compose ps

# Vérifier les logs
docker compose logs nextcloud nginx
```

### Erreur de certificat SSL

```bash
# Vérifier que les certificats existent
ls -la certs/

# Regénérer si nécessaire
mkcert -cert-file certs/nextcloud.local.pem -key-file certs/nextcloud.local-key.pem nextcloud.local
```

### Collabora ne fonctionne pas

```bash
# Vérifier les logs Collabora
docker compose logs collabora

# Redémarrer le service
docker compose restart collabora
```

## 📚 Ressources

- [Documentation Nextcloud](https://docs.nextcloud.com/)
- [Documentation Collabora Online](https://www.collaboraoffice.com/code/)
- [Documentation NGINX](https://nginx.org/en/docs/)
- [Documentation mkcert](https://github.com/FiloSottile/mkcert)

## 📝 Auteur

**TP2 - Infrastructure Nextcloud**  
Date : Novembre 2025
