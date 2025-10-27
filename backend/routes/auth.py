from flask import Blueprint, request, jsonify
from werkzeug.security import generate_password_hash, check_password_hash
from models import User
from db import db
from flask_jwt_extended import create_access_token
from datetime import timedelta

auth_bp = Blueprint('auth', __name__)

@auth_bp.route('/register', methods=['POST'])
def register():
    data = request.get_json() or {}
    if not all(k in data for k in ('name','email','password')):
        return jsonify({"msg":"name, email, password required"}), 400

    if User.query.filter_by(email=data['email']).first():
        return jsonify({"msg":"Email already exists"}), 400

    pw_hash = generate_password_hash(data['password'])
    user = User(name=data['name'], email=data['email'], password_hash=pw_hash)
    db.session.add(user)
    db.session.commit()

    token = create_access_token(identity=user.id, expires_delta=timedelta(days=7))
    return jsonify({"token": token, "user": {"id": user.id, "name": user.name, "email": user.email}}), 201

@auth_bp.route('/login', methods=['POST'])
def login():
    data = request.get_json() or {}
    if not all(k in data for k in ('email','password')):
        return jsonify({"msg":"email and password required"}), 400
    user = User.query.filter_by(email=data['email']).first()
    if not user or not check_password_hash(user.password_hash, data['password']):
        return jsonify({"msg":"Invalid credentials"}), 401
    token = create_access_token(identity=user.id)
    return jsonify({"token": token, "user": {"id": user.id, "name": user.name, "email": user.email}})
