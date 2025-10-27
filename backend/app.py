from flask import Flask, jsonify
from flask_cors import CORS
from db import db
import os

from flask_migrate import Migrate
from flask_jwt_extended import JWTManager
 

def create_app():
    app = Flask(__name__, instance_relative_config=True)

    # Basic configuration (temporary)
    app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///cinema.db'
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
    app.config['SECRET_KEY'] = 'your_secret_key'

    # Ensure instance folder exists
    try:
        os.makedirs(app.instance_path, exist_ok=True)
    except Exception:
        pass

    # Initialize extensions
    CORS(app)
    db.init_app(app)
    migrate = Migrate(app, db)
    jwt = JWTManager(app)

    # Register blueprints
    from routes.auth import auth_bp
    from routes.movies import movies_bp
    from routes.bookings import bookings_bp
    from routes.showtimes import showtimes_bp
    
    app.register_blueprint(auth_bp, url_prefix='/auth')
    app.register_blueprint(movies_bp, url_prefix='/movies')
    app.register_blueprint(bookings_bp, url_prefix='/bookings')
    app.register_blueprint(showtimes_bp, url_prefix='/showtimes')

    # Simple route for test
    @app.route('/')
    def home():
        return jsonify({'message': 'Cinema Backend Running Successfully'})

    return app

app = create_app()

if __name__ == '__main__':
    app.run(debug=True)
