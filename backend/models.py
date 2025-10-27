from datetime import datetime
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy.orm import relationship
from sqlalchemy import event
import json

from db import db

# small utility to store list of strings as JSON in Text column
from sqlalchemy.types import TypeDecorator, TEXT

class JSONEncodedList(TypeDecorator):
    impl = TEXT
    def process_bind_param(self, value, dialect):
        if value is None:
            value = []
        return json.dumps(value)
    def process_result_value(self, value, dialect):
        if not value:
            return []
        try:
            return json.loads(value)
        except Exception:
            return []

# User model
class User(db.Model):
    __tablename__ = 'users'
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password_hash = db.Column(db.String(256), nullable=False)
    role = db.Column(db.String(20), default='user')  # user or admin
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

# Movie model
class Movie(db.Model):
    __tablename__ = 'movies'
    id = db.Column(db.Integer, primary_key=True)
    title = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text)
    duration_min = db.Column(db.Integer, nullable=False, default=90)
    genre = db.Column(db.String(120))
    poster_url = db.Column(db.String(300))
    release_date = db.Column(db.Date)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

# Hall model
class Hall(db.Model):
    __tablename__ = 'halls'
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), nullable=False)
    # seats stored as list of seat ids like ["A1","A2"...]
    seats = db.Column(JSONEncodedList, nullable=False, default=[])
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

# Showtime model
class Showtime(db.Model):
    __tablename__ = 'showtimes'
    id = db.Column(db.Integer, primary_key=True)
    movie_id = db.Column(db.Integer, db.ForeignKey('movies.id'), nullable=False)
    hall_id = db.Column(db.Integer, db.ForeignKey('halls.id'), nullable=False)
    start_at = db.Column(db.DateTime, nullable=False)
    price = db.Column(db.Float, default=50.0)
    reserved_seats = db.Column(JSONEncodedList, nullable=False, default=[])
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    movie = relationship("Movie", backref="showtimes")
    hall = relationship("Hall", backref="showtimes")

# Booking model
class Booking(db.Model):
    __tablename__ = 'bookings'
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    showtime_id = db.Column(db.Integer, db.ForeignKey('showtimes.id'), nullable=False)
    seats = db.Column(JSONEncodedList, nullable=False, default=[])
    total_price = db.Column(db.Float, nullable=False)
    payment_status = db.Column(db.String(20), default='pending')  # pending, paid, failed
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    user = relationship("User", backref="bookings")
    showtime = relationship("Showtime", backref="bookings")
