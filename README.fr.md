<p align="right"><a href="./README.md">English</a> | Français</p>

# PostBridge

**Transformez une idée en deux prêtes à publier.**

PostBridge prend une idée brute ou un bloc de texte et génère **deux versions adaptées** : une pour **LinkedIn**, une pour **X (Twitter)**. Vous relisez, ajustez, puis copiez-collez où vous voulez. Rien n'est jamais publié automatiquement : **vous gardez la main.**

> Anciennement *Pozterrr* / *PostLinkedIn*.

---

## Fonctionnalités

- ✍️ **Génération en deux** — une seule entrée produit une version LinkedIn et une version X, chacune adaptée aux codes de sa plateforme (longueur, ton, hashtags, émojis).
- 🔐 **Connexion Google OAuth** — plus de mot de passe à retenir, avec des sessions JWT (accès 15 min / refresh 7 jours, rotation + liste noire).
- 🕘 **Historique des générations** — parcourez, recherchez et archivez tout ce que vous avez créé.
- 📋 **Copier, ne pas publier** — aucune publication automatique. Vous décidez du où et du quand.
- 🩺 **Endpoint de santé** — `GET /health` pour le monitoring.
- 🐳 **Un seul geste** — PostgreSQL, Redis, Django et React derrière Nginx via Docker Compose.

---

## Stack technique

| Couche | Outils |
|---|---|
| **Backend** | Django 6.1 · Django REST Framework · SimpleJWT · django-allauth · drf-spectacular |
| **IA** | API NVIDIA NIM (chat completions compatible OpenAI) |
| **Base de données** | PostgreSQL 16 |
| **Cache / file d'attente** | Redis 7 · Celery |
| **Frontend** | React 19 · TypeScript · Vite · TanStack Query · Zod · React Router |
| **Reverse proxy** | Nginx |
| **Infra** | Docker · Docker Compose |

---

## Structure du projet

```
front_plus_back/
├── Back-end/          # API Django
│   ├── core/          # settings, urls, celery
│   ├── users/         # auth, JWT, appareils, OAuth
│   ├── posts/         # posts + endpoint de génération
│   ├── ai_generation/ # service NVIDIA, modèle d'historique
│   └── Dockerfile
├── Front-end/         # App React + Vite
│   ├── src/pages/     # landing, join, dashboard, create, history
│   ├── src/services/  # couche API typée
│   └── Dockerfile
├── compose.yaml       # orchestration de la stack complète
└── .env.example       # modèle d'environnement
```

---

## Démarrage rapide

### 1. Configurer l'environnement

```bash
cp .env.example .env
cp Back-end/.env.example Back-end/.env
cp Front-end/.env.example Front-end/.env
```

Renseignez les valeurs — voir [Variables d'environnement](#variables-denvironnement).

### 2. Lancer

```bash
docker compose up -d --build
```

| Service | URL |
|---|---|
| Frontend | http://localhost:8080 |
| Docs API (Swagger) | http://localhost:8080/api/v1/docs/ |
| Health check | `GET /health` (réseau interne) |

### 3. Vérifier

```bash
docker compose ps                 # tous les services healthy
docker compose logs -f backend    # migrations puis Gunicorn
```

> ⚠️ Ne lancez jamais `docker compose down -v` : cela supprimerait le volume PostgreSQL et toutes vos données.

---

## Variables d'environnement

### `.env` racine (Docker Compose)

| Variable | Description |
|---|---|
| `POSTGRES_DB` | Nom de la base |
| `POSTGRES_USER` | Utilisateur de la base |
| `POSTGRES_PASSWORD` | Mot de passe de la base |
| `VITE_GOOGLE_CLIENT_ID` | Client ID Google OAuth (public) |

### `Back-end/.env` (Django)

| Variable | Description |
|---|---|
| `SECRET_KEY` | Clé secrète Django |
| `DEBUG` | `False` en production |
| `ALLOWED_HOSTS` | Hôtes autorisés (inclure `backend` pour les appels internes) |
| `POSTGRES_*` / `REDIS_URL` | Doivent correspondre aux valeurs Compose |
| `NVIDIA_API_KEY` | Clé API NVIDIA NIM |
| `NVIDIA_MODEL` | Modèle utilisé pour la génération |
| `NVIDIA_ENABLE_THINKING` | `false` pour éviter le raisonnement brut dans la sortie |
| `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` | Identifiants Google OAuth |

### `Front-end/.env`

| Variable | Description |
|---|---|
| `VITE_API_URL` | Chemin de base de l'API (défaut `/api/v1`) |
| `VITE_GOOGLE_CLIENT_ID` | Même client ID public que ci-dessus |

---

## Aperçu de l'API

Chemin de base : `/api/v1`

**Auth** — `/auth/register/`, `/auth/login/`, `/auth/logout/`, `/auth/logout-all/`, `/auth/refresh/`, `/auth/oauth/google/`

**Compte** — `/profile/`, `/devices/`, `/social-accounts/`

**Contenu** — `/posts/posts/` (CRUD + action `generate_ai`), `/ai/ai/` (historique + archive)

**Docs** — `/api/v1/schema/`, `/api/v1/docs/`, `/api/v1/redoc/`

---

## Tests

```bash
# Backend
cd Back-end && python manage.py test

# Frontend
cd Front-end && npm run test
```

---

## Notes de sécurité

- Les secrets vivent dans des fichiers `.env` — **tous sont gitignorés** ; seuls les modèles `.env.example` sont versionnés.
- `compose.yaml` lit les identifiants via des variables d'environnement, jamais en dur.
- Les tokens d'accès JWT sont courts ; les tokens de refresh tournent et sont listés noirs après usage.
- Cookies `HttpOnly`, `SameSite=Lax`, protection CSRF activée.
- CORS et CSRF utilisent des listes blanches explicites — aucun wildcard.

---

## Licence

Non spécifiée.
