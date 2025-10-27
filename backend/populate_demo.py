from app import create_app, db
from models import Movie, Hall, Showtime
from datetime import datetime, timedelta

app = create_app()
with app.app_context():
    db.create_all()

    # create demo hall if not exists
    if Hall.query.count() == 0:
        seats = []
        # simple 6 rows A-F and 8 seats each = 48 seats
        for r in ['A','B','C','D','E','F']:
            for n in range(1,9):
                seats.append(f"{r}{n}")
        hall = Hall(name="Hall 1", seats=seats)
        db.session.add(hall)
        db.session.commit()
        print("Created Hall 1 with seats")

    # create demo movies
    if Movie.query.count() == 0:
        m1 = Movie(title="The Safari", description="An exciting adventure", duration_min=120)
        m2 = Movie(title="Space Quest", description="Sci-fi thriller", duration_min=100)
        db.session.add_all([m1,m2])
        db.session.commit()
        print("Created demo movies")

    # create showtimes for today
    if Showtime.query.count() == 0:
        hall = Hall.query.first()
        movies = Movie.query.all()
        now = datetime.now().replace(hour=10, minute=0, second=0, microsecond=0)
        gap = timedelta(minutes=15)
        t = now
        for m in movies:
            st = Showtime(movie_id=m.id, hall_id=hall.id, start_at=t, price=60.0)
            db.session.add(st)
            # advance by movie duration + gap
            t = t + timedelta(minutes=m.duration_min) + gap
        db.session.commit()
        print("Created showtimes for demo movies")
