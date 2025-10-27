from flask import Blueprint, request, jsonify
from models import Booking, Showtime, User
from db import db
from schemas import BookingSchema
from utils import try_reserve_seats_atomic

bookings_bp = Blueprint('bookings', __name__)
booking_schema = BookingSchema()
bookings_schema = BookingSchema(many=True)

@bookings_bp.route('/my/<int:user_id>', methods=['GET'])
def my_bookings(user_id):
    bs = Booking.query.filter_by(user_id=user_id).order_by(Booking.created_at.desc()).all()
    return jsonify(bookings_schema.dump(bs))

@bookings_bp.route('/book', methods=['POST'])
def book_seats():
    data = request.get_json() or {}
    errors = booking_schema.validate(data)
    if errors:
        return jsonify({"errors": errors}), 400

    user = User.query.get(data.get('user_id'))
    if not user:
        return jsonify({"msg":"User not found"}), 404

    # Accept either showtime_id or (movie_id + show_time string)
    show = None
    if data.get('showtime_id'):
        show = Showtime.query.get(data['showtime_id'])
    else:
        # try to resolve by movie_id and show_time string
        movie_id = data.get('movie_id')
        show_time = data.get('show_time')
        if movie_id and show_time:
            # naive match: find a showtime for movie with start_at containing the show_time string
            show = Showtime.query.filter_by(movie_id=movie_id).filter(Showtime.start_at.contains(show_time)).first()

    if not show:
        return jsonify({"msg":"Showtime not found"}), 404

    requested = data['seats']
    # verify seats exist in hall (using numeric seats 1-30)
    if not all(isinstance(s, int) and 1 <= s <= 30 for s in requested):
        return jsonify({"msg": "Invalid seat numbers. Seats must be between 1 and 30"}), 400
        
    # Check if seats are already reserved
    if any(s in show.reserved_seats for s in requested):
        return jsonify({"msg": "One or more selected seats are already reserved"}), 400

    # atomic reservation attempt
    ok, result = try_reserve_seats_atomic(show.id, requested)
    if not ok:
        return jsonify({"msg": result}), 400

    # calculate total price
    total = len(requested) * show.price

    booking = Booking(user_id=user.id, showtime_id=show.id, seats=requested, total_price=total, payment_status='paid')
    db.session.add(booking)
    db.session.commit()

    return jsonify({"msg":"Booking successful", "booking": booking_schema.dump(booking)}), 201
