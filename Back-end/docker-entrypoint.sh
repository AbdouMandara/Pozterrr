#!/bin/sh
set -e

echo "Attente de PostgreSQL..."
while ! python -c "import psycopg; psycopg.connect(dbname='$POSTGRES_DB', user='$POSTGRES_USER', password='$POSTGRES_PASSWORD', host='$POSTGRES_HOST', port='${POSTGRES_PORT:-5432}').close()" 2>/dev/null; do
  sleep 2
done
echo "PostgreSQL est prêt."

echo "Application des migrations..."
python manage.py migrate --noinput

echo "Collecte des fichiers statiques..."
python manage.py collectstatic --noinput 2>/dev/null || true

echo "Démarrage de Gunicorn..."
exec gunicorn core.wsgi:application --bind 0.0.0.0:8000 --workers 2 --timeout 120
