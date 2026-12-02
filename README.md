# ✈️ Airline Reservation & Flight Management System

A full-stack database-driven web application developed for **CSE 303: Database Management** at **Independent University, Bangladesh (IUB)**. The system manages airline operations including airports, aircraft, flight scheduling, passenger bookings, payments, audit logging, and role-based user authentication.

---

## 🚀 Key Features

* **User Authentication & Security:**
  * User registration and login with cryptographic password hashing (`Werkzeug`).
  * Session-based route protection (`@login_required`) preventing unauthorized access to management routes.
  * Parameterized SQL queries (`%s`) across all endpoints to prevent SQL Injection.
* **Flight Management (Full CRUD):**
  * **Create:** Schedule new flights with departure/arrival airports, assigned aircraft, timestamps, and flight status.
  * **Read:** View all scheduled flights joined with airport codes, cities, and aircraft models.
  * **Update:** Modify flight schedules, routes, assigned aircraft, or flight status (`Scheduled`, `Delayed`, `Cancelled`, `Completed`).
  * **Delete:** Safely remove flights while respecting relational foreign key constraints.
* **Relational Database Architecture (MySQL 8.x):**
  * Normalized 3NF schema across 10 tables (`AIRPORT`, `AIRCRAFT`, `FLIGHT`, `PASSENGER`, `BOOKING`, `CREW_MEMBER`, `FLIGHT_CREW`, `PAYMENT`, `BOOKING_LOG`, `USERS`).
  * Automated database triggers (`BEFORE INSERT` duplicate seat prevention, `BEFORE UPDATE` automatic payment calculation, and `AFTER DELETE` booking audit logging).
  * Role-based access control (`GRANT` / `REVOKE`) for admin, staff, and read-only auditors.

---

## 🛠️ Tech Stack

* **Backend:** Python 3, Flask
* **Database:** MySQL 8.x (`mysql-connector-python`)
* **Frontend:** HTML5, Jinja2, Bootstrap 5
* **Security:** Werkzeug Security (`generate_password_hash`, `check_password_hash`)

---

## 📂 Project Structure

```text
airline_web_app/
├── app.py                  # Main Flask application & MySQL CRUD routes
├── database.sql            # DDL, DML, Queries, Triggers, and DCL scripts
├── requirements.txt        # Python dependencies
├── README.md               # Project documentation
└── templates/
    ├── base.html           # Shared Bootstrap layout & flash alerts
    ├── register.html       # User registration form
    ├── login.html          # Staff/Admin login form
    ├── dashboard.html      # Flight management dashboard (Create & Read)
    └── edit_flight.html    # Flight update form (Update)
