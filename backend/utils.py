import json
from flask import current_app
from models import Showtime
from db import db
from sqlalchemy.exc import SQLAlchemyError

def seats_overlap(requested, existing):
    return any(s in existing for s in requested)

def try_reserve_seats_atomic(showtime_id, requested_seats):
    """
    Safely check and reserve seats for a showtime.
    Returns (success: bool, message or reserved_list)
    """
    try:
        # begin a transaction
        with db.session.begin_nested():
            show = db.session.get(Showtime, showtime_id)
            if not show:
                return False, "Showtime not found"
            reserved = show.reserved_seats or []
            if seats_overlap(requested_seats, reserved):
                return False, "One or more seats already reserved"
            # append seats
            show.reserved_seats = reserved + requested_seats
            db.session.add(show)
        # commit outer transaction
        db.session.commit()
        return True, show.reserved_seats
    except SQLAlchemyError as e:
        db.session.rollback()
        return False, str(e)
