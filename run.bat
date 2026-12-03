@echo off
REM Onlayn Repetitor — bir buyruq bilan ishga tushirish (Windows)
cd /d "%~dp0"
if not exist .venv (
  echo Virtual muhit yaratilmoqda...
  py -3 -m venv .venv || python -m venv .venv
)
.venv\Scripts\python -m pip install -q -r requirements.txt
.venv\Scripts\python manage.py migrate --noinput
if not exist .seeded (
  .venv\Scripts\python manage.py seed_demo && type nul > .seeded
)
echo.
echo Sayt: http://127.0.0.1:8000   (to'xtatish: Ctrl+C)
echo Demo hisoblar (parol: demo12345): student, bux_tutor, turk_tutor, admin
.venv\Scripts\python manage.py runserver 127.0.0.1:8000
pause
