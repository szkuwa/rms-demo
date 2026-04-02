# RMS Demo

Uproszczony System Rezerwacji Zasobów (Booking Engine)


## Struktura projektu
- `backend/` - API w Laravel 13
- `frontend/` - SPA w Nuxt 4
- `README.md` - ten plik


## Setup

1. `git clone` to repo

### Backend

2. `cd backend`
3. `cp .env.example .env`
4. `composer install`
5. `./vendor/bin/sail up -d`
6. `./vendor/bin/sail artisan key:generate`
7. `./vendor/bin/sail artisan migrate:fresh --seed`

API będzie dostępne pod adresem `http://localhost/`

Przykładowe endpointy:
- `GET /api/resources`
- `POST /api/bookings`

### Frontend

2. `cd frontend`
3. `yarn install`
4. `yarn dev`

Frontend będzie dostępny pod adresem `http://localhost:3000/`



## Testy

- `cd backend`
- standardowe testy odpalamy `sail artisan test` (tylko `Feature`)
- testy integracyjne odpalamy `bin/test-suite.sh` - jest to oddzielny skrypt który postawi nowe czyste kontenery dockera
  - skrypt postawi konenery
  - zrobi migracje
  - seedy
  - uruchamia suite `Feature`
  - uruchamia suite `Integration` (tutaj testy concurrency)
  - zamyka i sprząta po sobie
  - logi zapisuje do `storage/logs/test-suite-*.log`



## Zatrzymanie

### Backend
- `./vendor/bin/sail down` lub
- `./vendor/bin/sail down -v` jeśli chcemy też usunąć volumeny dockera

### Frontend
- `Ctrl+C` w konsoli w której jest uruchomiony `yarn dev`