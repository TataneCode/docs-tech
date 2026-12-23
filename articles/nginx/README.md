# NGINX — guide d'installation et configuration

> Catégorie : Guide d'installation

**Date :** 2026-12-23
**Statut :** Brouillon

## Objectif

Installer NGINX sur Debian/Ubuntu et Red Hat/CentOS/Fedora, configurer un reverse proxy avec TLS, et déployer NGINX en Docker et Kubernetes.

## Prérequis

- Un serveur Linux (Debian/Ubuntu ou RHEL/CentOS/Fedora/Rocky)
- Droits `sudo` ou root
- Notions de réseau : ports, DNS, adresses IP
- Docker installé (pour la section Docker)
- kubectl et un cluster Kubernetes accessible (pour la section Kubernetes)

## 1. Installer NGINX

### Debian / Ubuntu

```bash
sudo apt update
sudo apt install nginx -y
```

Vérifier l'installation et le service :

```bash
nginx -v                          # nginx version: nginx/1.x.x
sudo systemctl status nginx       # active (running)
sudo systemctl enable nginx       # démarrage auto au boot
```

### Red Hat / CentOS / Fedora / Rocky Linux

```bash
sudo dnf install nginx -y         # Fedora, RHEL 8+, Rocky, AlmaLinux
# ou sur CentOS 7 / RHEL 7 :
# sudo yum install nginx -y
```

Vérifier l'installation et le service :

```bash
nginx -v                          # nginx version: nginx/1.x.x
sudo systemctl status nginx       # active (running)
sudo systemctl enable nginx       # démarrage auto au boot
```

> **Différence notable** : sur Red Hat, le fichier de config principal est `/etc/nginx/nginx.conf` et les configs de sites vont dans `/etc/nginx/conf.d/`. Sur Debian/Ubuntu, les sites vont dans `/etc/nginx/sites-available/` avec un lien symbolique dans `sites-enabled/`.

Ouvrir les ports pare-feu si nécessaire :

```bash
# Debian/Ubuntu (ufw)
sudo ufw allow 'Nginx Full'

# Red Hat (firewalld)
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload
```

## 2. Configuration de base

Le fichier de configuration principal est `/etc/nginx/nginx.conf`. Structure typique :

```nginx
user  nginx;
worker_processes  auto;

error_log  /var/log/nginx/error.log;
pid        /run/nginx.pid;

events {
    worker_connections  1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    log_format  main  '$remote_addr - $remote_user [$time_local] "$request" '
                      '$status $body_bytes_sent "$http_referer" '
                      '"$http_user_agent" "$http_x_forwarded_for"';

    access_log  /var/log/nginx/access.log  main;

    sendfile        on;
    tcp_nopush      on;
    keepalive_timeout  65;

    include /etc/nginx/conf.d/*.conf;
}
```

Créer un bloc `server` de base pour servir une page statique. Sur **Debian/Ubuntu**, créer `/etc/nginx/sites-available/mon-site` :

```nginx
server {
    listen 80;
    server_name mon-site.example.com;

    root /var/www/mon-site;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Activer le site :

```bash
sudo ln -s /etc/nginx/sites-available/mon-site /etc/nginx/sites-enabled/
sudo nginx -t          # tester la syntaxe
sudo systemctl reload nginx
```

Sur **Red Hat**, créer directement `/etc/nginx/conf.d/mon-site.conf` avec le même contenu, puis :

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## 3. Reverse proxy

Configurer NGINX pour rediriger le trafic vers une application backend (ex. Node.js sur `localhost:3000`) :

```nginx
server {
    listen 80;
    server_name api.example.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Tester et recharger :

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## 4. TLS / SSL

### Certificat auto-signé (test)

```bash
sudo mkdir -p /etc/nginx/ssl
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/nginx.key \
    -out /etc/nginx/ssl/nginx.crt
```

Configuration HTTPS :

```nginx
server {
    listen 443 ssl;
    server_name api.example.com;

    ssl_certificate     /etc/nginx/ssl/nginx.crt;
    ssl_certificate_key /etc/nginx/ssl/nginx.key;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;

    location / {
        proxy_pass http://localhost:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### Let's Encrypt (production, gratuit)

```bash
# Debian/Ubuntu
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d api.example.com

# Red Hat/CentOS/Fedora
sudo dnf install certbot python3-certbot-nginx -y
sudo certbot --nginx -d api.example.com
```

Certbot configure automatiquement le SSL et le renewagement.

## 5. Load balancing

Répartir le trafic entre plusieurs serveurs backend :

```nginx
upstream backend {
    least_conn;
    server backend1.example.com:3000;
    server backend2.example.com:3000;
    server backend3.example.com:3000;
}

server {
    listen 80;
    server_name api.example.com;

    location / {
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

Algorithmes de répartition disponibles :
- `least_conn` (défaut) : moins de connexions actives
- `ip_hash` : basé sur l'IP du client (session persistante)
- `hash` : basé sur une clé arbitrary
- Round-robin : méthode par défaut si aucun algorithme spécifié

## 6. Docker

Lancer NGINX en container avec une configuration personnalisée :

```bash
# Créer un dossier de config
mkdir -p ~/nginx-config
```

Créer `~/nginx-config/nginx.conf` :

```nginx
server {
    listen 80;
    server_name localhost;

    location / {
        proxy_pass http://host.docker.internal:3000;
        proxy_set_header Host $host;
    }
}
```

Lancer le container :

```bash
docker run -d \
    --name nginx-proxy \
    -p 80:80 \
    -v ~/nginx-config/nginx.conf:/etc/nginx/conf.d/default.conf:ro \
    nginx:latest
```

Vérifier :

```bash
docker ps
docker logs nginx-proxy
curl http://localhost
```

## 7. Kubernetes

Déployer NGINX via ConfigMap + Deployment + Service.

### ConfigMap

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
data:
  default.conf: |
    server {
        listen 80;
        server_name localhost;

        location / {
            proxy_pass http://my-app:8080;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
    }
```

### Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
        volumeMounts:
        - name: config
          mountPath: /etc/nginx/conf.d
      volumes:
      - name: config
        configMap:
          name: nginx-config
```

### Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: nginx
spec:
  selector:
    app: nginx
  ports:
  - port: 80
    targetPort: 80
  type: LoadBalancer
```

Appliquer :

```bash
kubectl apply -f nginx-configmap.yaml
kubectl apply -f nginx-deployment.yaml
kubectl apply -f nginx-service.yaml
```

Vérifier :

```bash
kubectl get pods -l app=nginx
kubectl get svc nginx
```

### Ingress (alternative)

Pour un clustering Kubernetes avec ingress controller (NGINX Ingress Controller) :

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: nginx-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  rules:
  - host: api.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: my-app
            port:
              number: 8080
```

## Pièges connus

- **Port 80 déjà utilisé** : vérifier avec `sudo ss -tlnp | grep :80` et arrêter le service en conflit (ex. Apache)
- **Erreur de syntaxe`** : toujours lancer `sudo nginx -t` avant `reload`
- **Permissions des logs** : sur Red Hat, `/var/log/nginx/` doit être accessible en écriture par `nginx`
- **Différence Debian vs Red Hat** : les sites sur Debian vont dans `sites-available/` + lien `sites-enabled/`, sur Red Hat directement dans `conf.d/`
- **TLS sans SNI** : les vieux clients peuvent ne pas supporter SNI, prévoir un certificat par IP si nécessaire
- **Docker `host.docker.internal`** : ne fonctionne que sur Docker Desktop ; sur Linux, utiliser l'IP du host ou `--add-host`
- **Kubernetes ConfigMap** : les modifications nécessitent de recréer les pods pour être prises en compte

## Références

- [Documentation officielle NGINX](https://nginx.org/en/docs/) — documentation de référence
- [NGINX Admin Guide](https://docs.nginx.com/nginx/admin-guide/) — guide administrateur
- [NGINX sur Docker Hub](https://hub.docker.com/_/nginx) — image officielle Docker
- [NGINX Ingress Controller](https://kubernetes.github.io/ingress-nginx/) — ingress controller pour Kubernetes
- [Certbot — Let's Encrypt](https://certbot.eff.org/) — certificats SSL gratuits
- [NGINX Amoeba](https://www.nginx.com/resources/wiki/start/topics/tutorials/config_pitfalls/) — pièges de configuration fréquents
