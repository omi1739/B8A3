CREATE DATABASE eventhive;




CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'attendee'
        CHECK (role IN ('attendee', 'organizer')),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);




CREATE TABLE events (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100) NOT NULL,
    event_date TIMESTAMPTZ NOT NULL,
    location VARCHAR(200) NOT NULL,

    total_seats INTEGER NOT NULL CHECK (total_seats > 0),

    available_seats INTEGER NOT NULL,

    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),

    organizer_id INTEGER NOT NULL REFERENCES users(id),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CHECK (available_seats >= 0 AND available_seats <= total_seats)
);



CREATE TABLE bookings (id SERIAL PRIMARY KEY,event_id INTEGER NOT NULL REFERENCES events(id),

    attendee_id INTEGER NOT NULL REFERENCES users(id),

    tickets_booked INTEGER NOT NULL CHECK (tickets_booked > 0),

    total_price NUMERIC(10,2) NOT NULL CHECK (total_price >= 0),

    status VARCHAR(20) NOT NULL DEFAULT 'confirmed' CHECK (status IN ('confirmed', 'cancelled')),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);




CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();


CREATE TRIGGER events_updated_at
BEFORE UPDATE ON events
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();


CREATE TRIGGER bookings_updated_at
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();




CREATE OR REPLACE FUNCTION process_booking()
RETURNS TRIGGER AS $$
DECLARE
    event_price NUMERIC(10,2);
    event_organizer INTEGER;
BEGIN


    IF NEW.status <> 'confirmed' THEN
        RAISE EXCEPTION 'A new booking must be confirmed';
    END IF;

    
    UPDATE events
    SET available_seats = available_seats - NEW.tickets_booked
    WHERE id = NEW.event_id
      AND available_seats >= NEW.tickets_booked
    RETURNING price, organizer_id
    INTO event_price, event_organizer;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Event not found or insufficient seats';
    END IF;


    IF NEW.attendee_id = event_organizer THEN
        RAISE EXCEPTION 'Organizer cannot book their own event';
    END IF;

    NEW.total_price := NEW.tickets_booked * event_price;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER before_booking_insert
BEFORE INSERT ON bookings
FOR EACH ROW
EXECUTE FUNCTION process_booking();



CREATE OR REPLACE FUNCTION protect_booking_details()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.event_id IS DISTINCT FROM OLD.event_id
       OR NEW.attendee_id IS DISTINCT FROM OLD.attendee_id
       OR NEW.tickets_booked IS DISTINCT FROM OLD.tickets_booked
       OR NEW.total_price IS DISTINCT FROM OLD.total_price THEN

        RAISE EXCEPTION
        'Booking details cannot be modified; only status can change';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER protect_booking_update
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION protect_booking_details();




CREATE OR REPLACE FUNCTION restore_cancelled_seats()
RETURNS TRIGGER AS $$
BEGIN

    IF OLD.status = 'confirmed'
       AND NEW.status = 'cancelled' THEN

        UPDATE events
        SET available_seats = available_seats + OLD.tickets_booked
        WHERE id = OLD.event_id;

    ELSIF OLD.status = 'cancelled'
       AND NEW.status = 'confirmed' THEN

        RAISE EXCEPTION
        'Cancelled bookings cannot be reactivated';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER after_booking_update
AFTER UPDATE OF status ON bookings
FOR EACH ROW
EXECUTE FUNCTION restore_cancelled_seats();
