
# ==========================================
# STAGE 1 : BUILD
# ==========================================
FROM python:3.12-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# Dépendances nécessaires à la compilation
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Installation des dépendances Python
COPY requirements.txt .

RUN pip install --prefix=/install -r requirements.txt


# ==========================================
# STAGE 2 : PRODUCTION
# ==========================================
FROM python:3.12-slim AS production

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# Bibliothèques nécessaires à l'exécution PostgreSQL
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    && rm -rf /var/lib/apt/lists/*

# Récupération des dépendances installées
COPY --from=builder /install /usr/local

# Copie du code source
COPY . .

# Création d'un utilisateur non-root
RUN addgroup --system django && \
    adduser --system --ingroup django django && \
    chown -R django:django /app

# Script d'entrée : migrations + serveur
COPY --chown=django:django docker-entrypoint.sh /app/docker-entrypoint.sh
RUN chmod +x /app/docker-entrypoint.sh

USER django

EXPOSE 8000

ENTRYPOINT ["/app/docker-entrypoint.sh"]
