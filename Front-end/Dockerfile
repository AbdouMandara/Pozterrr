
# ==========================================
# STAGE 1 : BUILD REACT
# ==========================================
FROM node:24-alpine AS builder

WORKDIR /app

# Copier uniquement les fichiers de dépendances
COPY package.json package-lock.json ./

# Installer les dépendances
RUN npm ci

# Copier le code source
COPY . .

# Compiler React
RUN npm run build


# ==========================================
# STAGE 2 : PRODUCTION NGINX
# ==========================================
FROM nginx:stable-alpine AS production

# Supprimer la configuration Nginx par défaut
RUN rm /etc/nginx/conf.d/default.conf

# Ajouter notre configuration Nginx
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copier uniquement le résultat du build
COPY --from=builder /app/dist /usr/share/nginx/html

# Nginx écoute sur le port 80
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
