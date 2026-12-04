# VeloToulouse backend

REST API for the Flutter app, built with Node.js, Express and MongoDB. The server handles all data storage and every calculation (prices, pass validity, bike booking), and the app only displays the results.

## Setup

1. Create a free MongoDB Atlas cluster (M0) at https://www.mongodb.com/atlas.
   - Under **Database Access**, add a user.
   - Under **Network Access**, allow your IP, or `0.0.0.0/0` for development.
   - Copy the connection string from **Connect → Drivers**.
2. Install and configure:
   ```bash
   cd backend
   npm install
   cp .env.example .env   # then fill in MONGODB_URI and JWT_SECRET
   ```
3. Run:
   ```bash
   npm run dev      # restarts on file changes; seeds the stations on first run
   npm run seed     # put all bikes back to their starting slots
   npm run seed -- --all   # also delete all users, rides, passes, payments, notifications
   ```

The API listens on `http://localhost:3000/api`. To check that it's running, open `GET /api/health`.

## Base URL to use from Flutter

| Where the app runs | Base URL |
|---|---|
| iOS simulator, macOS, web | `http://localhost:3000/api` |
| Android emulator | `http://10.0.2.2:3000/api` |
| Real phone (same Wi-Fi) | `http://<your-computer-LAN-IP>:3000/api` |

## Authentication

`register` and `login` return `{ token, user }`. Send the token on every 🔒 request:

```
Authorization: Bearer <token>
```

The server reads the user from the token, so the app never sends a `userId`.

## Endpoints

Errors always come back as `{ "error": "message" }` with a matching status code: 400 for bad input, 401 when login is required, 404 when something isn't found, 409 for a conflict.

| Method | Path | Body | Returns |
|---|---|---|---|
| GET | `/api/health` | | `{ status }` |
| POST | `/api/auth/register` | `{ firstName, lastName, email, password }` | `{ token, user }` |
| POST | `/api/auth/login` | `{ email, password }` | `{ token, user }` |
| GET 🔒 | `/api/users/me` | | `user` |
| PATCH 🔒 | `/api/users/me` | `{ firstName?, lastName? }` | `user` |
| GET | `/api/stations` | | `station[]` |
| GET | `/api/stations/:id` | | `station` |
| GET | `/api/stations/:id/slots` | | `slot[]` |
| GET | `/api/stations/:id/bikes` | | `bike[]` |
| GET | `/api/passes/plans` | | `plan[]` |
| GET 🔒 | `/api/passes/me` | | `pass` or `null` |
| POST 🔒 | `/api/passes` | `{ type: "daily" \| "monthly" \| "annual" }` | `{ pass, payment }` |
| GET 🔒 | `/api/passes/:id` | | `pass` |
| GET 🔒 | `/api/rides` | | `ride[]` (newest first) |
| GET 🔒 | `/api/rides/active` | | `ride` or `null` |
| POST 🔒 | `/api/rides/start` | `{ bikeId, stationId }` | `{ ride, payment }` (`payment` is null with a pass) |
| POST 🔒 | `/api/rides/:id/end` | `{ stationId }` | `{ ride, payment }` (`payment` is null without overtime) |
| GET 🔒 | `/api/rides/:id` | | `ride` |
| GET 🔒 | `/api/payments` | | `payment[]` |
| GET 🔒 | `/api/payments/:id` | | `payment` |
| GET 🔒 | `/api/notifications` | | `notification[]` |
| PATCH 🔒 | `/api/notifications/:id/read` | | `notification` |
| PATCH 🔒 | `/api/notifications/read-all` | | 204 |

JSON keys match the Flutter DTOs (`rideId`, `startTime`, `passId`, …), and dates are ISO-8601 strings. A ride also includes values the server calculates: `durationMinutes`, `cost`, `isInProgress` and `hadPassAtStart`. A pass includes `isValid`.

## Business rules (all in `src/services/`)

- **Unlock fee:** €2.50, charged when the ride starts, and waived if the user has a valid pass at that moment.
- **Overtime:** the first 30 minutes are free, then €0.05 per minute. It's charged when the ride ends, with or without a pass.
- **Bike booking:** taking or returning a bike is a single atomic database update, so two users can't take the same bike or the same slot.
- **Passes:** one active pass per user. Buying a new pass deactivates the old one. Prices and validity are in `src/config/pricing.js`.
- **Payments and notifications:** created only by the server.

## Structure

```
src/
  server.js          start-up: connect DB, seed, listen
  app.js             Express app and route mounting
  config/            DB connection, prices and pass plans
  models/            Mongoose schemas (one per old Hive box)
  services/          business logic and calculations
  routes/            HTTP endpoints (thin, call services)
  middleware/        JWT auth, error handling
  seed/              default stations
```
