from marshmallow import Schema, fields, validate

class UserSchema(Schema):
    id = fields.Int(dump_only=True)
    name = fields.Str(required=True)
    email = fields.Email(required=True)
    role = fields.Str()

class MovieSchema(Schema):
    id = fields.Int(dump_only=True)
    title = fields.Str(required=True)
    description = fields.Str()
    duration_min = fields.Int(required=True)
    genre = fields.Str()
    poster_url = fields.Str()
    release_date = fields.Date()

class HallSchema(Schema):
    id = fields.Int(dump_only=True)
    name = fields.Str(required=True)
    seats = fields.List(fields.Str())

class ShowtimeSchema(Schema):
    id = fields.Int(dump_only=True)
    movie_id = fields.Int(required=True)
    hall_id = fields.Int(required=True)
    start_at = fields.DateTime(required=True)
    price = fields.Float()
    reserved_seats = fields.List(fields.Str())

class BookingSchema(Schema):
    id = fields.Int(dump_only=True)
    user_id = fields.Int(required=True)
    showtime_id = fields.Int(required=True)
    seats = fields.List(fields.Int(), required=True, validate=validate.Length(min=1))
    total_price = fields.Float()
    payment_status = fields.Str()
