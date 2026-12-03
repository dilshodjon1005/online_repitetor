# Onlayn Repetitor axborot tizimi

**Buxgalteriya hisobi va Turk tili yo‘nalishlari** bo‘yicha onlayn repetitor platformasi.
O‘quvchilar kurs tanlaydi, repetitor va dars vaqtini belgilaydi, jonli video darslarda qatnashadi,
testlar topshiradi va natijalarini kuzatadi.

Texnologiyalar: Python 3.10+, Django 5.2, SQLite (PostgreSQL ham qo‘llab-quvvatlanadi), HTML/CSS/JavaScript, Jitsi Meet (WebRTC video).
Tashqi CDN kutubxonalar ishlatilmagan, sayt internetsiz ham ochiladi (video aloqa va YouTube videolari bundan mustasno).

---

## 1. Tez ishga tushirish

**macOS / Linux:**
```bash
./run.sh
```

**Windows:** `run.bat` faylini ikki marta bosing.

Skript virtual muhit yaratadi, Django’ni o‘rnatadi, ma’lumotlar bazasini tayyorlaydi, namuna ma’lumotlarni yuklaydi
va saytni **http://127.0.0.1:8000** manzilida ochadi.

**Qo‘lda ishga tushirish:**
```bash
python3 -m venv .venv
source .venv/bin/activate            # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py seed_demo           # namuna ma'lumotlar
python manage.py runserver
```

### Demo hisoblar (parol: `demo12345`)

| Login | Rol |
|---|---|
| `student` | O‘quvchi (ikkala kursga yozilgan, natijalari bor) |
| `student2` | O‘quvchi (to‘lovi tasdiqlanishi kutilmoqda) |
| `bux_tutor`, `bux_tutor2` | Buxgalteriya repetitori |
| `turk_tutor`, `turk_tutor2` | Turk tili repetitori |
| `yangi_tutor` | Tasdiqlanmagan repetitor arizasi |
| `admin` | Administrator |

Ma’lumotlarni boshlang‘ich holatga qaytarish: `python manage.py seed_demo --reset`

---

## 2. Talablarning bajarilishi

### Tizim foydalanuvchilari
| Foydalanuvchi | Imkoniyatlari |
|---|---|
| **O‘quvchi** | Ro‘yxatdan o‘tadi, kurs va repetitor tanlaydi, to‘lov qiladi, darslarni o‘rganadi, jadvaldagi mashg‘ulotga yoziladi, video darsga kiradi, test topshiradi, natijalarini ko‘radi |
| **Buxgalteriya repetitori** | Buxgalteriya kursi darslari va materiallarini (matn, video, fayl) qo‘shadi, jadvalga mashg‘ulot qo‘shadi, video darsni olib boradi, davomatni belgilaydi, test va savollar tuzadi, o‘z o‘quvchilari natijalarini ko‘radi |
| **Turk tili repetitori** | Xuddi shu imkoniyatlar, Turk tili kursi uchun |
| **Administrator** | Statistika, foydalanuvchilarni boshqarish (bloklash, rol berish), repetitor arizalarini tasdiqlash, to‘lovlarni tasdiqlash/rad etish, kurs narxi va holati, yozilishlar, mashg‘ulotlar, barcha natijalar; to‘liq ma’lumotlar bazasi — `/django-admin/` |

### Tizimning asosiy bo‘limlari (11 ta)
| № | Bo‘lim | Manzil |
|---|---|---|
| 1 | Bosh sahifa | `/` |
| 2 | Ro‘yxatdan o‘tish va tizimga kirish | `/akkaunt/royxatdan-otish/`, `/akkaunt/kirish/` |
| 3 | Buxgalteriya kursi | `/kurslar/buxgalteriya/` |
| 4 | Turk tili kursi | `/kurslar/turk-tili/` |
| 5 | Repetitorlar | `/akkaunt/repetitorlar/` |
| 6 | Dars jadvali | `/jadval/` |
| 7 | Onlayn video dars | `/video/` |
| 8 | Testlar | `/testlar/` |
| 9 | To‘lovlar | `/tolovlar/` |
| 10 | O‘quvchilar natijalari | `/natijalar/` |
| 11 | Administrator paneli | `/panel/` |

Qo‘shimcha: `/arxitektura/` — 3 qatlamli arxitektura va UML komponentlar diagrammasi.

### Fanlar mazmuni
**Buxgalteriya hisobi** (6 mavzu, 12 dars, 7 test):
provodkalar (14 operatsiyali trenajyor), debet va kredit (T-schyot mashqi), ish haqi hisoblash (kalkulyator + provodkalar),
soliqlarni hisoblash (QQS, foyda, aylanma, JShDS kalkulyatori), moliyaviy hisobotlar (balans tuzish mashqi),
Excel’da hisob-kitoblar (formulalar bilan ishlaydigan mini Excel + yuklab olinadigan qaydnoma fayli).

**Turk tili** (6 mavzu, 10 dars, 6 test):
turk alifbosi (29 harf, ovozli), grammatika (unli uyg‘unligi mashqi, olmoshlar, hozirgi zamon, kelishiklar),
yangi so‘zlar (60 so‘zli kartochkalar), gapirish va tinglab tushunish (tinglab yozish + mikrofon orqali talaffuz tekshiruvi),
matn tarjimasi (14 gapli mashq), test va imtihonlar.

### Tizimning ishlash tartibi
1. O‘quvchi platformaga kiradi yoki ro‘yxatdan o‘tadi.
2. Buxgalteriya yoki Turk tili kursini tanlaydi.
3. Mos repetitor va dars vaqtini tanlaydi (kursga yozilish + to‘lov).
4. Dars jadvaliga yoziladi (o‘rinlar soni va vaqt to‘qnashuvi tekshiriladi).
5. Onlayn mashg‘ulotda qatnashadi (video xona, davomat avtomatik belgilanadi).
6. Testlarni bajarib, natijalarini ko‘radi (serverda baholanadi, javoblar tahlili, umumiy reyting).

---

## 3. Arxitektura (3-Tier)

```
┌───────────────────────────────────────────────────────────────┐
│ Presentation Layer   templates/, static/                     │
│   sayt interfeysi, o‘quvchi/repetitor kabinetlari, admin panel│
├───────────────────────────────────────────────────────────────┤
│ Business Logic Layer apps/*/services.py, core/permissions.py │
│   kurslar, darslar, jadval, testlar, to‘lovlar qoidalari      │
├───────────────────────────────────────────────────────────────┤
│ Data Layer           apps/*/models.py + SQLite/PostgreSQL     │
│   o‘quvchilar, repetitorlar, kurslar, darslar, natijalar      │
└───────────────────────────────────────────────────────────────┘
```

### UML komponentlari → kod
| Komponent | Django ilovasi / fayl |
|---|---|
| Auth moduli | `apps/accounts` (User, ro‘yxatdan o‘tish, kirish), `apps/core/permissions.py` |
| Buxgalteriya kursi moduli | `apps/courses` (Course, Topic, Lesson, Account, EntryExercise), `courses/services.py` (ish haqi, soliq, provodka hisob-kitoblari) |
| Turk tili kursi moduli | `apps/courses` (Lesson, VocabItem), `static/js/turkish.js` |
| Repetitor moduli | `apps/accounts` (TutorProfile) |
| Dars jadvali moduli | `apps/schedule` (Session, Booking, Enrollment), `schedule/services.py` |
| Video dars moduli | `apps/schedule` (`room` view, Jitsi Meet), darsdagi video fayl/YouTube |
| Test moduli | `apps/quizzes` (Test, Question, Choice, Attempt, Answer), `quizzes/services.py` |
| To‘lov moduli | `apps/payments` (Payment), `payments/services.py` |
| Ma’lumotlar bazasi | `db.sqlite3` (yoki PostgreSQL), migratsiyalar `apps/*/migrations` |

Batafsil: [docs/arxitektura.md](docs/arxitektura.md).

### JSON API (biznes-mantiq qatlami)
- `GET /api/hisob/ish-haqi/?salary=6000000&worked=20&total=22&bonus=0`
- `GET /api/hisob/soliq/?kind=qqs&amount=11200000&with_vat=1` (`kind`: qqs, foyda, aylanma, jshds)
- `GET /api/hisob/provodka/?id=1&debit=5010&credit=5110`

---

## 4. Testlar

```bash
python manage.py test tests
```
30 ta avtomatik test: ro‘yxatdan o‘tish, rollar va ruxsatlar, karta va o‘tkazma orqali to‘lov, administrator tasdig‘i,
jadvalga yozilish (o‘rin, vaqt to‘qnashuvi), video xonaga kirish va davomat, testni serverda baholash, vaqt va urinish chegarasi,
repetitorning dars/test yaratishi, XSS himoyasi, ish haqi va soliq hisob-kitoblari.

---

## 5. Muhim eslatmalar

- **To‘lov o‘quv (demo) rejimida.** Bank kartasi Luhn algoritmi va muddati bilan tekshiriladi, faqat oxirgi 4 raqam saqlanadi,
  haqiqiy pul yechilmaydi. Sinov kartalari: `8600 0000 0000 0007`, `4242 4242 4242 4242`. Haqiqiy to‘lov tizimini (Click, Payme, Uzum)
  ulash uchun `apps/payments/services.py` dagi `charge_card()` funksiyasini provayder API’si bilan almashtirish kifoya.
  «Naqd / bank o‘tkazmasi» usulida to‘lovni administrator tasdiqlaydi.
- **Video dars** Jitsi Meet (`meet.jit.si`) orqali ishlaydi va internet talab qiladi. Bepul `meet.jit.si` serverida xona ochuvchidan
  kirish (Google/GitHub) so‘ralishi mumkin. Saytga joylashtirilgan oynada qo‘ng‘iroq bir necha daqiqadan keyin uzilishi ham mumkin,
  shu sababli xonada **«Yangi oynada ochish»** tugmasi bor. Repetitor mashg‘ulotga Zoom/Google Meet havolasini ham biriktira oladi.
  O‘z Jitsi serveringiz bo‘lsa: `JITSI_DOMAIN=meet.sizning-domen.uz`.
- **Ovozli mashqlar** brauzerning nutq sintezi (Chrome, Edge, Safari) va nutqni tanib olish (Chrome, Edge) imkoniyatlaridan foydalanadi.
- **Soliq stavkalari** (2026: JShDS 12%, INPS 0,1%, ijtimoiy soliq 12%, QQS 12%, foyda solig‘i 15%, aylanma 4%)
  `apps/courses/services.py` dagi `TAX_RATES` lug‘atida saqlanadi.

### Ishlab chiqarish (production) sozlamalari
| O‘zgaruvchi | Vazifasi |
|---|---|
| `DJANGO_SECRET_KEY` | Maxfiy kalit (majburiy) |
| `DJANGO_DEBUG=0` | Debug rejimini o‘chirish |
| `DJANGO_ALLOWED_HOSTS` | Domenlar, vergul bilan |
| `DJANGO_CSRF_TRUSTED_ORIGINS` | Masalan `https://repetitor.uz` |
| `DB_ENGINE=postgres`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` | PostgreSQL (`pip install psycopg[binary]`) |

`DEBUG=0` bo‘lganda `python manage.py collectstatic` bajaring va `staticfiles/` hamda `media/` papkalarini veb-server
(nginx) orqali tarqating. Ilova `gunicorn config.wsgi` bilan ishga tushiriladi.

---

## 6. Loyiha tuzilishi
```
onlayn-repetitor/
├── config/            # sozlamalar, URL’lar
├── apps/
│   ├── accounts/      # Auth + Repetitor moduli
│   ├── courses/       # Buxgalteriya va Turk tili kurslari, darslar, kalkulyatorlar
│   ├── schedule/      # Dars jadvali + Video dars
│   ├── quizzes/       # Test moduli
│   ├── payments/      # To‘lov moduli
│   └── core/          # Bosh sahifa, kabinetlar, natijalar, admin panel, seed ma’lumotlar
├── templates/         # Presentation Layer (HTML)
├── static/            # CSS va JavaScript (mini Excel, ovozli yordamchi)
├── media/             # yuklangan video va materiallar
├── docs/              # arxitektura hujjati
├── tests/             # avtomatik testlar
├── run.sh / run.bat   # bir buyruq bilan ishga tushirish
└── requirements.txt
```


## Render (vaqtinchalik demo joylashtirish)

Loyihada Render uchun `render.yaml`, `build.sh` va `start.sh` tayyorlangan. ZIP arxivni GitHub repository sifatida yuklang, so‘ng Render’da **New + → Blueprint** orqali repositoryni ulang. Render bepul web service yaratadi va `https://...onrender.com` havolasini beradi.

Bu demo sozlamasi SQLite’dan foydalanadi: bepul xizmat qayta deploy/restart bo‘lganda ma’lumotlar bazasi va foydalanuvchi yuklagan fayllar yo‘qolishi mumkin. Shu sababli faqat namoyish uchun foydalaning, haqiqiy o‘quvchi ma’lumotlarini kiritmang. Demo hisoblar paroli: `demo12345`.
