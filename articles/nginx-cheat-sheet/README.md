# NGINX — cheat sheet

> Catégorie : Cheat sheet

**Date :** 2026-12-23
**Statut :** Brouillon

## Objectif

Retrouver en quelques secondes les directives et configurations NGINX courantes : blocs, reverse proxy, TLS, load balancing, commandes.

## Prérequis

- Aucun

## Blocs principaux

| Bloc | Rôle | Emplacement |
|------|------|-------------|
| `events` | Connexions et workers | Global (racine du fichier) |
| `http` | Configuration HTTP globale | Global |
| `server` | Virtual host (site) | Dans `http` |
| `location` | Chemin URI | Dans `server` |
| `upstream` | Groupe de backends | Dans `http` |

## Directives réseau

| Directive | Rôle | Exemple |
|-----------|------|---------|
| `listen` | Port d'écoute | `listen 80;` ou `listen 443 ssl;` |
| `server_name` | Nom de domaine | `server_name example.com www.example.com;` |
| `root` | Répertoire des fichiers | `root /var/www/html;` |
| `index` | Fichier index par défaut | `index index.html index.htm;` |
| `charset` | Encodage des réponses | `charset utf-8;` |

## Reverse proxy

| Directive | Rôle | Exemple |
|-----------|------|---------|
| `proxy_pass` | URL du backend | `proxy_pass http://localhost:3000;` |
| `proxy_set_header` | Header à forwarding | `proxy_set_header Host $host;` |
| `proxy_redirect` | Réécriture des redirections | `proxy_redirect http://backend:3000/ http://example.com/;` |
| `proxy_buffering` | Buffer des réponses | `proxy_buffering on;` |
| `proxy_connect_timeout` | Timeout connexion | `proxy_connect_timeout 60s;` |
| `proxy_read_timeout` | Timeout lecture | `proxy_read_timeout 60s;` |

Headers standards à forwarding :

```nginx
proxy_set_header Host $host;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
```

## TLS / SSL

| Directive | Rôle | Exemple |
|-----------|------|---------|
| `ssl_certificate` | Chemin du certificat | `ssl_certificate /etc/nginx/ssl/fullchain.pem;` |
| `ssl_certificate_key` | Chemin de la clé privée | `ssl_certificate_key /etc/nginx/ssl/private.key;` |
| `ssl_protocols` | Protocoles SSL/TLS | `ssl_protocols TLSv1.2 TLSv1.3;` |
| `ssl_ciphers` | Suites de chiffrement | `ssl_ciphers HIGH:!aNULL:!MD5;` |
| `ssl_prefer_server_ciphers` | Priorité au serveur | `ssl_prefer_server_ciphers on;` |
| `ssl_session_cache` | Cache des sessions | `ssl_session_cache shared:SSL:10m;` |

## Load balancing

```nginx
upstream backend {
    least_conn;                  # ou ip_hash, hash, round-robin (défaut)
    server backend1:3000;
    server backend2:3000;
    server backend3:3000 weight=2;  # poids
    server backend4:3000 backup;    # backup si les autres sont down
}

server {
    location / {
        proxy_pass http://backend;
    }
}
```

| Directive | Rôle |
|-----------|------|
| `least_conn` | Moins de connexions actives |
| `ip_hash` | Basé sur l'IP client (session persistante) |
| `hash` | Basé sur une clé arbitrary |
| `weight=N` | Poids du serveur (défaut=1) |
| `backup` | Serveur de secours |

## Réécritures et redirections

| Directive | Rôle | Exemple |
|-----------|------|---------|
| `rewrite` | Réécriture d'URI | `rewrite ^/old/(.*)$ /new/$1 permanent;` |
| `return` | Retourner un code | `return 301 https://$host$request_uri;` |
| `try_files` | Fichiers de fallback | `try_files $uri $uri/ /index.html;` |
| `error_page` | Page d'erreur custom | `error_page 404 /404.html;` |

## Commandes utiles

```bash
# Tester la configuration
sudo nginx -t

# Recharger sans interruption
sudo systemctl reload nginx

# Redémarrer
sudo systemctl restart nginx

# Statut du service
sudo systemctl status nginx

# Logs en direct
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log

# Tester une config spécifique
sudo nginx -t -c /path/to/nginx.conf
```

Gestion du service (identique Debian et Red Hat) :

```bash
sudo systemctl start nginx
sudo systemctl stop nginx
sudo systemctl enable nginx    # démarrage auto
```

## Snippets config

### Reverse proxy simple

```nginx
location / {
    proxy_pass http://localhost:3000;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

### Redirection HTTP → HTTPS

```nginx
server {
    listen 80;
    server_name example.com;
    return 301 https://$host$request_uri;
}
```

### Cache statique

```nginx
location ~* \.(jpg|jpeg|png|gif|ico|css|js)$ {
    expires 365d;
    add_header Cache-Control "public, immutable";
}
```

### Gzip compression

```nginx
gzip on;
gzip_types text/plain text/css application/json application/javascript;
gzip_min_length 1000;
```

### Rate limiting

```nginx
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;

server {
    location /api/ {
        limit_req zone=api burst=20;
        proxy_pass http://backend;
    }
}
```

## Pièges connus

- **Ordre des blocs `location`** : NGINX évalue les locations dans l'ordre : `^~` > `=` > `~` (regex) > `~*` > préfixe. Planner les locations spécifiques avant les génériques.
- **`proxy_pass` avec URI** : `proxy_pass http://backend/api/;` vs `proxy_pass http://backend;` — le slash final change le comportement de réécriture d'URI.
- **`try_files` sans fallback** : sans le dernier paramètre, NGINX retourne une 404 au lieu de fallback sur `/index.html` (SPA).
- **SSL sans SNI** : les clients vieux ne supportent pas SNI, un seul certificat par IP possible.
- **`worker_connections` trop bas** : augmenter si beaucoup de connexions simultanées (`events { worker_connections 4096; }`).

## Références

- [Documentation officielle NGINX — directives](https://nginx.org/en/docs/dirindex.html)
- [NGINX Wiki — Configuration](https://www.nginx.com/resources/wiki/start/topics/examples/)
- [NGINX Cheat Sheet (PDF)](https://www.nginx.com/resources/wiki/start/topics/examples/full/
