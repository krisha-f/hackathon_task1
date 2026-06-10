---

# 🏸 QuickSlot – Sports Slot Booking App

A real‑time, concurrency‑safe booking system for badminton courts and turf grounds.  
Built with **Flutter** (frontend) and **Node.js + Express + SQLite** (backend).  
Successfully passes the **double‑booking live test** using database‑level atomic constraints.

---

## 📱 Core Features

- ✅ Browse venues (Badminton / Football)
- ✅ Select date → see hourly slots (06:00 – 22:00)
- ✅ Book a slot – instant confirmation
- ✅ **Concurrency proof** – two users tapping the same slot at the same time → only one succeeds, the other sees a clear “Slot already taken” message
- ✅ My Bookings list with cancel option
- ✅ Loading / error / empty states everywhere
- ✅ Polling auto‑refresh (bonus) – slots update on other devices without manual refresh
- ✅ Offline cache for My Bookings (bonus) – shows previously loaded bookings when offline
- ✅ Time‑of‑day filter (Morning / Afternoon / Evening) – bonus

---

## 🧱 Architecture Overview

**Frontend** – Flutter (GetX for state management)  
- `ApiClient` handles HTTP calls with automatic `X-User-Id` header injection.  
- `VenueController` manages venue list, slot grid, polling, and booking logic.  
- `BookingsController` caches user bookings locally using `shared_preferences`.  
- `VenueDetailView` uses reactive `Obx` widgets to update slot grid when data changes.  
- Polling (every 3 seconds) keeps slot status in sync across multiple devices without requiring a full page reload.

**Backend** – Node.js + Express + SQLite  
- REST API with 5 endpoints (venues, slots, book, user bookings, cancel).  
- Concurrency solved via SQLite `UNIQUE(venue_id, slot_date, slot_time)` constraint on the `bookings` table.  
- When two `INSERT` statements race, the first wins (201 Created), the second gets `409 Conflict`.  
- No external locks or queues – the database guarantees atomicity.  
- Seeded with 4 venues, each generating 17 hourly slots per day.

**Whiteboard sketch (text description)**  
```
[User Phone] <--HTTP--> [Express Server] <--SQLite--> [database.db]
|
| UNIQUE constraint on (venue, date, time)
v
First booking succeeds,
second gets HTTP 409
```
(Actual hand‑drawn photo would be inserted here in a real presentation.)

---

## 🚀 Setup & Run Instructions

### Prerequisites
- Node.js 18+ and npm
- Flutter SDK 3.16+
- Android / iOS emulator or physical device
- Git

### 1. Clone the repository
```bash
git clone https://github.com/Krisha149/quickslot.git
cd quickslot
```

### 2. Backend Setup
```bash
cd backend
npm install
npm start
```
Server runs on `http://localhost:3000` (or `PORT` env).  
First start creates `database.db` with 4 seeded venues.

### 3. Frontend Setup
Open another terminal:
```bash
cd frontend
flutter pub get
```
Update `lib/data/providers/api_client.dart`:
- For Android emulator: `baseUrl = 'http://10.0.2.2:3000'`
- For physical device: `baseUrl = 'http://<your-computer-ip>:3000'`

```bash
flutter run
```

### 4. Logging in
Use any User ID (e.g., `user_01`, `user_02`, `alice`) – no password required.  
The app sends this ID in the `X-User-Id` header for all authenticated requests.

### 5. Testing double‑booking live
1. Install the app on two physical phones (or one phone + emulator).
2. Log in with different User IDs on each.
3. Pick the same venue, same date, same time slot.
4. Tap “Book” simultaneously on both devices.
    - One phone → “Booking confirmed” (green snackbar)
    - Other phone → “Slot already taken by another user” (red dialog)
5. The slot grid on the loser’s phone automatically refreshes and shows the slot as “booked”.

---

## ✂️ What I Cut (and why)

To guarantee a **correct, well‑explained, and fully working** submission, I deliberately cut the following:

| Feature | Reason |
|---------|--------|
| User authentication (login/password) | Hardcoded `X-User-Id` header is enough to simulate multiple users. Real auth would add complexity without proving concurrency. |
| WebSockets for real‑time updates | Polling (3s interval) is simpler, works across networks, and is easier to debug. With more time I’d implement socket.io. |
| Image upload for venues | Not required for the core booking flow. UI uses icons and placeholders. |
| Advanced filtering (price, rating) | Only time‑of‑day filter was implemented as a bonus. More filters would distract from the main proof of concurrency. |
| PostgreSQL / MySQL | SQLite is file‑based, perfect for local demo and Railway deployment without managing a separate database service. |

**Result:** The app is smaller but bulletproof – every line of code is understood and defendable.

---

## ⏱️ What I Would Do With One More Day

Given 24 extra hours, I would add:

1. **WebSocket live updates** – Replace polling with `socket.io` → slot changes appear instantly on all connected devices.
2. **Unit + Widget tests** – Currently only a few booking logic tests; I’d add full coverage for controllers and UI.
3. **Push notifications** – Notify a user when a booking is cancelled (freeing a slot they wanted).
4. **Venue details page** – Add map location, photos, and user reviews.
5. **Admin dashboard** – Allow venue owners to view all bookings and manually cancel.
6. **Docker** – Already a bonus, but I’d add a `docker-compose` with both frontend (served by nginx) and backend.

---

## 🤖 AI Usage Note

**What I used AI for:**
- Generating boilerplate code for Flutter GetX controllers and views.
- Writing SQLite table schemas and the unique constraint for concurrency.
- Creating the initial version of polling logic and offline cache.
- Structuring this README and suggesting which bonuses are feasible within the time limit.

**One thing AI got wrong (and I caught & fixed):**  
The AI initially suggested using a `CHECK` constraint on the `bookings` table to prevent overlapping time slots. However, that would have been insufficient for concurrency because `CHECK` constraints don’t handle race conditions. I corrected it by implementing the **`UNIQUE` constraint** on `(venue_id, slot_date, slot_time)` and removed the `CHECK`. I also fixed an error where the AI generated `DateFormat('YYYY-MM-dd')` (uppercase YYYY), which in Dart gives the wrong year; I changed it to `DateFormat('yyyy-MM-dd')` (lowercase yyyy).

---

## 📁 Project Structure

```
quickslot/
├── backend/
│   ├── src/
│   │   ├── app.js
│   │   ├── config/database.js
│   │   ├── controllers/ (venue, booking)
│   │   └── routes/api.js
│   ├── package.json
│   └── README.md (backend details)
├── frontend/
│   ├── lib/
│   │   ├── data/providers/api_client.dart
│   │   ├── modules/venues/ (venue_controller, venue_detail_view, venue_list_view)
│   │   ├── modules/bookings/ (bookings_controller, my_bookings_view)
│   │   └── main.dart
│   ├── pubspec.yaml
│   └── ...
└── README.md (this file)
```

---

## 🔗 API Endpoints (Quick Reference)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/venues` | List all venues |
| GET | `/venues/{id}/slots?date=YYYY-MM-DD` | Slots for a date |
| POST | `/bookings` | Create booking (requires `X-User-Id` header) |
| GET | `/users/{id}/bookings` | User’s bookings |
| DELETE | `/bookings/{id}` | Cancel (requires `X-User-Id` header) |

---

## 📝 License

This project is submitted as part of a hiring challenge. All rights reserved.

---

## 👤 Author

Krisha149 – [GitHub](https://github.com/Krisha149)

---
