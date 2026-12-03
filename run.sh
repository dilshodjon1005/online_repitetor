#!/usr/bin/env bash
# Onlayn Repetitor — bir buyruq bilan ishga tushirish (macOS / Linux)
set -e
cd "$(dirname "$0")"
PY=${PYTHON:-python3}
if [ ! -d .venv ]; then
  echo ">> Virtual muhit yaratilmoqda..."
  $PY -m venv .venv
fi
.venv/bin/pip install -q -r requirements.txt
.venv/bin/python manage.py migrate --noinput
if [ ! -f .seeded ]; then
  .venv/bin/python manage.py seed_demo && touch .seeded
fi
echo ""
echo ">> Sayt: http://127.0.0.1:8000   (to'xtatish: Ctrl+C)"
echo ">> Demo hisoblar (parol: demo12345): student, bux_tutor, turk_tutor, admin"
.venv/bin/python manage.py runserver 127.0.0.1:8000
