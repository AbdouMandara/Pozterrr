<p align="right">English | <a href="./README.fr.md">Français</a></p>

# PostBridge

**Turn one idea into two ready-to-publish posts.**

PostBridge takes a raw idea or a block of text and generates two tailored versions — one for **LinkedIn**, one for **X (Twitter)**. You review them, tweak them, and copy them into your scheduler. Nothing is ever published automatically: **you stay in control.**

> Formerly known as *Pozterrr* / *PostLinkedIn*.

---

## Features

- ✍️ **Two-in-one generation** — a single input produces a LinkedIn version and an X version, each adapted to the codes of its platform (length, tone, hashtags, emoji).
- 🔐 **Google OAuth sign-in** — no password to remember, backed by JWT sessions (15 min access / 7 day refresh, rotating + blacklisted).
- 🕘 **Generation history** — browse, search and archive everything you have created.
- 📋 **Copy, don't publish** — no auto-posting. You decide where and when content goes out.
- 🩺 **Health endpoint** — `GET /health` for uptime checks.
- 🐳 **One-command stack** — PostgreSQL, Redis, Django and React behind Nginx via Docker Compose.

---

## Tech stack

| Layer | Tools |
|---|---|
| **Backend** | Django 6.1 · Django REST Framework · SimpleJWT · django-allauth · drf-spectacular |
| **AI** | NVIDIA NIM API (OpenAI-compatible chat completions) |
| **Database** | PostgreSQL 16 |
| **Cache / queue** | Redis 7 · Celery |
| **Frontend** | React 19 · TypeScript · Vite · TanStack Query · Zod · React Router |
| **Reverse proxy** | Nginx |
| **Infra** | Docker · Docker Compose |

---

## Project structure

```
front_plus_back/
├── Back-end/          # Django API
│   ├── core/          # settings, urls, celery
│   ├── users/         # auth, JWT, devices, OAuth
│   ├── posts/         # posts + generation endpoint
│   ├── ai_generation/ # NVIDIA service, history model
│   └── Dockerfile
├── Front-end/         # React + Vite app
│   ├── src/pages/     # landing, join, dashboard, create, history
│   ├── src/services/  # typed API layer
│   └── Dockerfile
├── compose.yaml       # full stack orchestration
└── .env.example       # environment template
```

---

## Quick start

### 1. Configure environment

```bash
cp .env.example .env
cp Back-end/.env.example Back-end/.env
cp Front-end/.env.example Front-end/.env
```

Fill in the values — see [Environment variables](#environment-variables).

### 2. Launch

```bash
docker compose up -d --build
```

| Service | URL |
|---|---|
| Frontend | http://localhost:8080 |
| API docs (Swagger) | http://localhost:8080/api/v1/docs/ |
| Health check | `GET /health` (internal network) |

### 3. Verify

```bash
docker compose ps                 # all services healthy
docker compose logs -f backend    # migrations then Gunicorn
```

> ⚠️ Never run `docker compose down -v`: it would delete the PostgreSQL volume and all your data.

---

## Environment variables

### Root `.env` (Docker Compose)

| Variable | Description |
|---|---|
| `POSTGRES_DB` | Database name |
| `POSTGRES_USER` | Database user |
| `POSTGRES_PASSWORD` | Database password |
| `VITE_GOOGLE_CLIENT_ID` | Google OAuth client ID (public) |

### `Back-end/.env` (Django)

| Variable | Description |
|---|---|
| `SECRET_KEY` | Django secret key |
| `DEBUG` | `False` in production |
| `ALLOWED_HOSTS` | Comma-separated hosts (include `backend` for internal calls) |
| `POSTGRES_*` / `REDIS_URL` | Must match the Compose values |
| `NVIDIA_API_KEY` | NVIDIA NIM API key |
| `NVIDIA_MODEL` | Model used for generation |
| `NVIDIA_ENABLE_THINKING` | `false` to avoid raw reasoning in output |
| `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` | Google OAuth credentials |

### `Front-end/.env`

| Variable | Description |
|---|---|
| `VITE_API_URL` | API base path (defaults to `/api/v1`) |
| `VITE_GOOGLE_CLIENT_ID` | Same public client ID as above |

---

## API overview

Base path: `/api/v1`

**Auth** — `/auth/register/`, `/auth/login/`, `/auth/logout/`, `/auth/logout-all/`, `/auth/refresh/`, `/auth/oauth/google/`

**Account** — `/profile/`, `/devices/`, `/social-accounts/`

**Content** — `/posts/posts/` (CRUD + `generate_ai` action), `/ai/ai/` (history + archive)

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

## Security notes

- Secrets live in `.env` files — **all of them are gitignored**; only `.env.example` templates are tracked.
- `compose.yaml` reads credentials from environment variables, never hardcoded.
- JWT access tokens are short-lived; refresh tokens rotate and are blacklisted on use.
- Cookies are `HttpOnly`, `SameSite=Lax`, with CSRF protection enabled.
- CORS and CSRF origins are explicit allow-lists — no wildcards.

---

## License

Not specified.
