from flask import Blueprint, request, jsonify
from models import Showtime, Movie, Hall
from db import db
from schemas import ShowtimeSchema
from datetime import datetime

showtimes_bp = Blueprint('showtimes', __name__)
showtime_schema = ShowtimeSchema()
showtimes_schema = ShowtimeSchema(many=True)

@showtimes_bp.route('/', methods=['GET'])
def list_showtimes():
    # optional filters: movie_id, hall_id, date
    movie_id = request.args.get('movie_id', type=int)
    hall_id = request.args.get('hall_id', type=int)
    q = Showtime.query
    if movie_id:
        q = q.filter_by(movie_id=movie_id)
    if hall_id:
        q = q.filter_by(hall_id=hall_id)
    shows = q.order_by(Showtime.start_at).all()
    return jsonify(showtimes_schema.dump(shows))

@showtimes_bp.route('/', methods=['POST'])
def create_showtime():
    data = request.get_json() or {}
    errors = showtime_schema.validate(data)
    if errors:
        return jsonify({"errors": errors}), 400
    # validate movie and hall exist
    movie = Movie.query.get(data['movie_id'])
    hall = Hall.query.get(data['hall_id'])
    if not movie or not hall:
        return jsonify({"msg":"Movie or Hall not found"}), 404
    # parse start_at
    try:
        start_at = datetime.fromisoformat(data['start_at'])
    except Exception:
        return jsonify({"msg":"start_at must be ISO datetime string"}), 400
    show = Showtime(movie_id=data['movie_id'], hall_id=data['hall_id'],
                    start_at=start_at, price=data.get('price',50.0))
    db.session.add(show)
    db.session.commit()
    return jsonify(showtime_schema.dump(show)), 201

@showtimes_bp.route('/<int:show_id>/seats', methods=['GET'])
def get_seats(show_id):
    show = Showtime.query.get(show_id)
    if not show:
        return jsonify({"msg":"Showtime not found"}), 404
    hall = Hall.query.get(show.hall_id)
    seats = hall.seats if hall else []
    reserved = show.reserved_seats or []
    return jsonify({"seats": seats, "reserved": reserved})
