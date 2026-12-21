# EventHive – Database Design & SQL Queries


## Overview

EventHive is an event management database system designed to manage users, events, and ticket bookings.

The database allows users to organize events, book tickets for events, and manage their bookings. It also maintains ticket availability, booking history, and event revenue.

This project focuses on relational database design, entity relationships, constraints, and SQL queries using PostgreSQL.

## Database Tables

The database contains three main tables:

### 1. Users

Stores information about all registered users.

- `id` – Primary key.
- `name` – User's full name.
- `email` – Unique email address.
- `password` – Hashed password.
- `role` – User role (`attendee` or `organizer`).
- `created_at` – Account creation timestamp.
- `updated_at` – Last update timestamp.

### 2. Events

Stores information about events organized by users.

- `id` – Primary key.
- `title` – Event title.
- `description` – Event description.
- `category` – Event category.
- `event_date` – Event date and time.
- `location` – Event location.
- `total_seats` – Total event capacity.
- `available_seats` – Currently available seats.
- `price` – Price per ticket.
- `organizer_id` – Foreign key referencing `users(id)`.
- `created_at` – Event creation timestamp.
- `updated_at` – Last update timestamp.

### 3. Bookings

Stores ticket booking information.

- `id` – Primary key.
- `event_id` – Foreign key referencing `events(id)`.
- `attendee_id` – Foreign key referencing `users(id)`.
- `tickets_booked` – Number of tickets booked.
- `total_price` – Total booking amount.
- `status` – Booking status (`confirmed` or `cancelled`).
- `created_at` – Booking creation timestamp.
- `updated_at` – Last update timestamp.

## Table Relationships

The database has three main relationships:

1. **Users and Events (1:N):** One user can organize multiple events, but each event belongs to one organizer. The `organizer_id` column in the Events table references the Users table.

2. **Users and Bookings (1:N):** One user can make multiple bookings, but each booking belongs to one user. The `attendee_id` column in the Bookings table references the Users table.

3. **Events and Bookings (1:N):** One event can have multiple bookings, but each booking belongs to one event. The `event_id` column in the Bookings table references the Events table.

The Users and Events tables also have an indirect Many-to-Many (M:N) relationship through the Bookings table. A user can book multiple events, and an event can have multiple attendees.

## Business Rules

- Every table has an automatically generated primary key named `id`.
- User email addresses must be unique.
- User roles are restricted to `attendee` and `organizer`.
- Event capacity must be positive.
- Available seats must remain between zero and total capacity.
- Ticket prices cannot be negative.
- Every new booking starts with a confirmed status.
- A booking must contain at least one ticket.
- Organizers cannot book their own events.
- A confirmed booking reduces available seats automatically.
- Cancelling a booking restores the reserved seats.
- Cancelled bookings remain in the database as booking history.
- Booking totals are calculated using the ticket price at the time of booking.
- Cancelled bookings are excluded from ticket sales and revenue reports.
- The `updated_at` timestamp is refreshed whenever a record changes.

## SQL Queries

The `queries.sql` file contains four SQL queries:

| Query | Description | SQL Concepts |
|---|---|---|
| Query 1 | Booking History | INNER JOIN |
| Query 2 | Events with No Booking History | NOT EXISTS |
| Query 3 | Available Tech Events | WHERE, AND, ORDER BY |
| Query 4 | Ticket Sales and Revenue | WHERE, GROUP BY, HAVING, COUNT, SUM |

Each query follows the required column aliases and sorting rules specified in the assignment.

## Technologies Used

- PostgreSQL
- SQL
- ERD (Entity Relationship Diagram)
- diagrams.net (draw.io)

## Project Files

```text
B8A3_EventHive/
│
├── README.md
├── schema.sql
├── queries.sql
└── ERD.png
```

## Conclusion

This project demonstrates relational database design and SQL query writing using PostgreSQL. It implements relationships between users, events, and bookings while maintaining data integrity through primary keys, foreign keys, constraints, and database triggers.

It also demonstrates how SQL joins, filtering, grouping, and aggregate functions can be used to generate meaningful reports from a relational database.