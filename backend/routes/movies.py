from flask import Blueprint, request, jsonify
from models import Movie, Hall
from db import db
from schemas import MovieSchema, HallSchema

movies_bp = Blueprint('movies', __name__)
movie_schema = MovieSchema()
movies_schema = MovieSchema(many=True)
hall_schema = HallSchema()
halls_schema = HallSchema(many=True)

@movies_bp.route('/', methods=['GET'])
def list_movies():
    movies = Movie.query.order_by(Movie.release_date.desc().nullslast()).all()
    return jsonify(movies_schema.dump(movies))

@movies_bp.route('/', methods=['POST'])
def create_movie():
    data = request.get_json() or {}
    errors = movie_schema.validate(data)
    if errors:
        return jsonify({"errors": errors}), 400
    movie = Movie(
        title=data['title'],
        description=data.get('description'),
        duration_min=data.get('duration_min', 90),
        genre=data.get('genre'),
        poster_url=data.get('poster_url'),
        release_date=data.get('release_date')
    )
    db.session.add(movie)
    db.session.commit()
    return jsonify(movie_schema.dump(movie)), 201

# Halls management (simple)
@movies_bp.route('/halls', methods=['GET'])
def list_halls():
    halls = Hall.query.all()
    return jsonify(halls_schema.dump(halls))

@movies_bp.route('/halls', methods=['POST'])
def create_hall():
    data = request.get_json() or {}
    errors = hall_schema.validate(data)
    if errors:
        return jsonify({"errors": errors}), 400
    hall = Hall(name=data['name'], seats=data.get('seats', []))
    db.session.add(hall)
    db.session.commit()
    return jsonify(hall_schema.dump(hall)), 201
