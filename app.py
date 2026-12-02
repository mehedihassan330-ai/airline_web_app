from functools import wraps
from flask import Flask, render_template, request, redirect, url_for, session, flash
import mysql.connector
from mysql.connector import Error
from werkzeug.security import generate_password_hash, check_password_hash

app = Flask(__name__)
app.secret_key = "cse303_airline_secret_key_2026"

# MySQL Database Configuration (Task 2 Schema অনুযায়ী)
DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "mehedi",  # <-- এখানে আপনার MySQL পাসওয়ার্ড দিন (XAMPP হলে ফাঁকা রাখুন)
    "database": "airline_reservation",
    "port": 33066
}


def get_db_connection():
    return mysql.connector.connect(**DB_CONFIG)


# Login Required Decorator (Session চেক করার জন্য)
def login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if "user_id" not in session:
            flash("Please log in first to access Flight Management.", "warning")
            return redirect(url_for("login"))
        return f(*args, **kwargs)
    return decorated_function


# 1. Home Route
@app.route("/")
def index():
    if "user_id" in session:
        return redirect(url_for("dashboard"))
    return redirect(url_for("login"))


# 2. User Registration Route
@app.route("/register", methods=["GET", "POST"])
def register():
    if request.method == "POST":
        username = request.form["username"].strip()
        email = request.form["email"].strip()
        password = request.form["password"]

        if not username or not email or not password:
            flash("All fields are required!", "danger")
            return redirect(url_for("register"))

        # Werkzeug দিয়ে Password Hash তৈরি (কখনোই Plain Text সেভ হবে না)
        hashed_password = generate_password_hash(password)

        conn = get_db_connection()
        cursor = conn.cursor()
        try:
            # Parameterized Query (%s) ব্যবহার করে SQL Injection প্রতিরোধ
            query = "INSERT INTO USERS (username, email, password_hash) VALUES (%s, %s, %s)"
            cursor.execute(query, (username, email, hashed_password))
            conn.commit()
            flash("Registration successful! Please log in.", "success")
            return redirect(url_for("login"))
        except Error as e:
            flash(f"Registration failed: {e.msg}", "danger")
        finally:
            cursor.close()
            conn.close()

    return render_template("register.html")


# 3. User Login Route
@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form["username"].strip()
        password = request.form["password"]

        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        try:
            query = "SELECT * FROM USERS WHERE username = %s"
            cursor.execute(query, (username,))
            user = cursor.fetchone()

            if user and check_password_hash(user["password_hash"], password):
                session["user_id"] = user["user_id"]
                session["username"] = user["username"]
                flash(f"Welcome back, {user['username']}!", "success")
                return redirect(url_for("dashboard"))
            else:
                flash("Invalid username or password!", "danger")
        except Error as e:
            flash(f"Database error: {e.msg}", "danger")
        finally:
            cursor.close()
            conn.close()

    return render_template("login.html")


# 4. User Logout Route
@app.route("/logout")
def logout():
    session.clear()
    flash("You have been logged out.", "info")
    return redirect(url_for("login"))


# 5. Flight Management Dashboard (READ all flights + CREATE form)
@app.route("/dashboard")
@login_required
def dashboard():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        # সব ফ্লাইটের তথ্য Airport ও Aircraft-এর নামসহ নিয়ে আসা (READ)
        flight_query = """
            SELECT 
                f.flight_id, f.flight_number,
                dep.airport_code AS dep_code, dep.city AS dep_city,
                arr.airport_code AS arr_code, arr.city AS arr_city,
                ac.model AS aircraft_model,
                f.departure_time, f.arrival_time, f.flight_status
            FROM FLIGHT f
            JOIN AIRPORT dep ON f.departure_airport_id = dep.airport_id
            JOIN AIRPORT arr ON f.arrival_airport_id = arr.airport_id
            JOIN AIRCRAFT ac ON f.aircraft_id = ac.aircraft_id
            ORDER BY f.flight_id ASC
        """
        cursor.execute(flight_query)
        flights = cursor.fetchall()

        # Dropdown-এর জন্য Airports এবং Active Aircraft লোড করা
        cursor.execute("SELECT airport_id, airport_code, airport_name FROM AIRPORT")
        airports = cursor.fetchall()

        cursor.execute("SELECT aircraft_id, model, seating_capacity FROM AIRCRAFT")
        aircrafts = cursor.fetchall()

        return render_template(
            "dashboard.html",
            flights=flights,
            airports=airports,
            aircrafts=aircrafts
        )
    finally:
        cursor.close()
        conn.close()


# 6. Create New Flight (CREATE)
@app.route("/flights/create", methods=["POST"])
@login_required
def create_flight():
    flight_id = request.form["flight_id"]
    flight_number = request.form["flight_number"].strip().upper()
    dep_id = request.form["departure_airport_id"]
    arr_id = request.form["arrival_airport_id"]
    aircraft_id = request.form["aircraft_id"]
    dep_time = request.form["departure_time"].replace("T", " ")
    arr_time = request.form["arrival_time"].replace("T", " ")
    status = request.form["flight_status"]

    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        query = """
            INSERT INTO FLIGHT (
                flight_id, flight_number, departure_airport_id, arrival_airport_id,
                aircraft_id, departure_time, arrival_time, flight_status
            ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """
        cursor.execute(query, (flight_id, flight_number, dep_id, arr_id, aircraft_id, dep_time, arr_time, status))
        conn.commit()
        flash(f"Flight {flight_number} added successfully!", "success")
    except Error as e:
        # MySQL CHECK constraints (যেমন: একই এয়ারপোর্ট বা ভুল সময়) এরর দেখাবে
        flash(f"Error adding flight: {e.msg}", "danger")
    finally:
        cursor.close()
        conn.close()

    return redirect(url_for("dashboard"))


# 7. Edit / Update Flight (UPDATE)
@app.route("/flights/edit/<int:flight_id>", methods=["GET", "POST"])
@login_required
def edit_flight(flight_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    if request.method == "POST":
        flight_number = request.form["flight_number"].strip().upper()
        dep_id = request.form["departure_airport_id"]
        arr_id = request.form["arrival_airport_id"]
        aircraft_id = request.form["aircraft_id"]
        dep_time = request.form["departure_time"].replace("T", " ")
        arr_time = request.form["arrival_time"].replace("T", " ")
        status = request.form["flight_status"]

        try:
            update_query = """
                UPDATE FLIGHT
                SET flight_number = %s,
                    departure_airport_id = %s,
                    arrival_airport_id = %s,
                    aircraft_id = %s,
                    departure_time = %s,
                    arrival_time = %s,
                    flight_status = %s
                WHERE flight_id = %s
            """
            cursor.execute(update_query, (flight_number, dep_id, arr_id, aircraft_id, dep_time, arr_time, status, flight_id))
            conn.commit()
            flash(f"Flight {flight_number} updated successfully!", "success")
            return redirect(url_for("dashboard"))
        except Error as e:
            flash(f"Update failed: {e.msg}", "danger")
        finally:
            cursor.close()
            conn.close()

    # GET Request: এডিট ফর্মে বর্তমান তথ্য দেখানো
    try:
        cursor.execute("SELECT * FROM FLIGHT WHERE flight_id = %s", (flight_id,))
        flight = cursor.fetchone()
        if not flight:
            flash("Flight not found!", "danger")
            return redirect(url_for("dashboard"))

        cursor.execute("SELECT airport_id, airport_code, airport_name FROM AIRPORT")
        airports = cursor.fetchall()

        cursor.execute("SELECT aircraft_id, model, seating_capacity FROM AIRCRAFT")
        aircrafts = cursor.fetchall()

        return render_template("edit_flight.html", flight=flight, airports=airports, aircrafts=aircrafts)
    finally:
        cursor.close()
        conn.close()


# 8. Delete Flight (DELETE)
@app.route("/flights/delete/<int:flight_id>", methods=["POST"])
@login_required
def delete_flight(flight_id):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("DELETE FROM FLIGHT WHERE flight_id = %s", (flight_id,))
        conn.commit()
        flash(f"Flight ID {flight_id} deleted successfully!", "success")
    except Error as e:
        flash(f"Cannot delete flight (it may have active bookings): {e.msg}", "danger")
    finally:
        cursor.close()
        conn.close()

    return redirect(url_for("dashboard"))


if __name__ == "__main__":
    app.run(debug=True)