# RentCar — Backend (Node.js + Express + SQL Server)

A REST API that powers the static HTML frontend in the project root
(`homepagrerentcar.html`, `carpage.html`, `booking.html`, `register.html`).

## Architecture

```
database/
├── package.json              <-- run npm install / npm start from here
├── .env                      <-- you create this from .env.example
├── schema.sql                <-- run once in SQL Server
├── seed.sql                  <-- run after schema.sql for sample data
├── RentCar.postman_collection.json
├── homepagrerentcar.html     <-- frontend (do not edit)
├── carpage.html
├── booking.html
├── register.html
└── config/
    ├── server.js             <-- Express entry point (npm start runs this)
    ├── db.js                 <-- mssql connection pool
    ├── middleware/
    │   └── auth.js           <-- JWT bearer token guard
    └── routes/
        ├── auth.js           <-- /api/auth/*
        ├── cars.js           <-- /api/cars/*
        ├── dealerships.js    <-- /api/dealerships/*
        └── bookings.js       <-- /api/bookings/*
```

It **is** a standard Node.js architecture:


| Layer         | Tech                               |
| ------------- | ---------------------------------- |
| Runtime       | Node.js 18+                        |
| Web framework | Express 4                          |
| Database      | Microsoft SQL Server (via `mssql`) |
| Auth          | JWT (`jsonwebtoken`) + `bcryptjs`  |
| Frontend      | Static HTML/CSS/JS (no build step) |


The Express server also serves the HTML files as static assets, so once the
server is running you can open
`http://localhost:5000/homepagrerentcar.html` and the whole flow works
end-to-end without a separate web server.

---

## 1. Prerequisites

1. **Node.js** ≥ 18 — [https://nodejs.org/](https://nodejs.org/)
2. **SQL Server** (any of these works):
  - SQL Server 2019/2022 Developer or Express
  - Or run it in Docker (one-liner below)
3. **SQL Server Management Studio (SSMS)** or **Azure Data Studio** to run the
  SQL scripts.
4. **Postman** — [https://www.postman.com/downloads/](https://www.postman.com/downloads/)

### Docker option for SQL Server (Windows / Mac / Linux)

```bash
docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=YourStrong!Pass1" `
  -p 1433:1433 --name rentcar-mssql -d mcr.microsoft.com/mssql/server:2022-latest
```

Then connect with: server `localhost,1433`, user `sa`, password `YourStrong!Pass1`.

---

## 2. Database setup

1. Open SSMS / Azure Data Studio and connect to your SQL Server.
2. Open and run `**schema.sql**` (creates `RentCarDB` and all tables).
3. Open and run `**seed.sql**` (inserts 10 dealerships and ~30 cars).

Verify with:

```sql
USE RentCarDB;
SELECT COUNT(*) FROM Dealership;   -- 10
SELECT COUNT(*) FROM Car;          -- ~30
```

---

## 3. Backend setup

From the project root (`c:\Users\mod20\Downloads\database`):

```powershell
# 1. Install dependencies
npm install

# 2. Copy the env template and fill in real values
copy .env.example .env
notepad .env
```

Fill `.env` with your real SQL Server credentials, e.g.:

```env
PORT=5000
JWT_SECRET=replace_this_with_a_long_random_string
DB_HOST=localhost
DB_PORT=1433
DB_USER=sa
DB_PASSWORD=YourStrong!Pass1
DB_NAME=RentCarDB
```

Then start the server:

```powershell
npm start
```

You should see:

```
RentCar API running on http://localhost:5000
Frontend served at http://localhost:5000/homepagrerentcar.html
```

For development with auto-reload on file changes:

```powershell
npm run dev
```

Quick sanity check:

```powershell
curl http://localhost:5000/api/health
# → {"status":"OK","timestamp":"..."}
```

---

## 4. Using the frontend

Two ways:

1. **Recommended** — Open `http://localhost:5000/homepagrerentcar.html`
  (the Express server serves the HTML so the API calls hit the same origin).
2. **Direct file** — Double-click any `.html` file. CORS is wide-open in
  `server.js`, so this also works.

Flow:

1. `register.html` → register or sign in (saves JWT in `localStorage`).
2. `carpage.html` → browse dealerships and their cars (live from API).
3. `booking.html` → confirm a booking (sends JWT in the `Authorization` header).

---

## 5. Postman setup

1. Open Postman → **Import** → drop in
  `RentCar.postman_collection.json` from the project root.
2. The collection has these variables (already populated):
  - `baseUrl` = `http://localhost:5000`
  - `token`   = (auto-filled by **Auth - Register** / **Auth - Login** test scripts)
  - `dealershipId` = `1000`
  - `carId` = `2000`
  - `bookingRef`, `rentalId` = (auto-filled by **Bookings - Create**)
3. Run requests in this order the first time:
  1. **Health check**
  2. **Auth - Register** (or **Auth - Login** if the user already exists)
  3. **Dealerships - List all**
  4. **Cars - List (with filters)**
  5. **Bookings - Create**
  6. **Bookings - My bookings**

The login/register requests have a test script that automatically copies
`token` into the collection variable, so the protected routes (`Auth - Me`,
`Bookings - Create`, etc.) just work.

---

## 6. API endpoints

Only the endpoints actually called by the HTML frontend exist. Nothing else.


| Method | Path                                                     | Auth | Used by        |
| ------ | -------------------------------------------------------- | ---- | -------------- |
| GET    | `/api/health`                                            | —    | (sanity check) |
| POST   | `/api/auth/register`                                     | —    | register.html  |
| POST   | `/api/auth/login`                                        | —    | register.html  |
| GET    | `/api/dealerships`                                       | —    | carpage.html   |
| GET    | `/api/cars?dealership_id=&status=&min_price=&max_price=` | —    | carpage.html   |
| GET    | `/api/cars/:id`                                          | —    | booking.html   |
| POST   | `/api/bookings`                                          | JWT  | booking.html   |


Auth header format for protected routes:

```
Authorization: Bearer <token>
```

---

## 7. Troubleshooting


| Symptom                                                | Fix                                                                                 |
| ------------------------------------------------------ | ----------------------------------------------------------------------------------- |
| `Cannot find module './routes/payments'`               | You're running an old `config/server.js`. Pull the latest — those imports are gone. |
| `Login failed for user 'sa'`                           | Check `DB_USER` / `DB_PASSWORD` in `.env`. Enable SQL auth on the server.           |
| `ConnectionError: Failed to connect to localhost:1433` | SQL Server isn't running, or TCP/IP isn't enabled in SQL Server Configuration Mgr.  |
| `EADDRINUSE :5000`                                     | Another process is using port 5000. Change `PORT=` in `.env`.                       |
| Frontend "Please login to continue"                    | You opened booking.html without logging in. Hit `register.html` first.              |
| 401 on protected routes from Postman                   | Run **Auth - Login** first; it auto-sets the `token` collection variable.           |


