-- ═══════════════════════════════════════════════════════════════
--  Voyager Travel Booking — MySQL Schema (v5)
--  APIs: ScrapeBadger Google Flights | ScrapeBadger Google Hotels
--  Bus:  Hardcoded routes in bus_routes table
-- ═══════════════════════════════════════════════════════════════

CREATE DATABASE IF NOT EXISTS travel_booking
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE travel_booking;

-- ── Users ─────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    username   VARCHAR(50)  PRIMARY KEY,
    password   VARCHAR(255) NOT NULL,
    email      VARCHAR(100) NOT NULL,
    full_name  VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Trip Bookings ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS trip_bookings (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    username     VARCHAR(50),
    provider     VARCHAR(20),     -- 'Agoda' | 'MMT' | 'redBus'
    category     VARCHAR(20),     -- 'Flight' | 'Bus' | 'Hotel'
    item_name    VARCHAR(255),
    booking_date DATE,
    price        DECIMAL(10,2),
    status       VARCHAR(20) DEFAULT 'SAVED',
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE
);

-- ── Provider Bookings (raw JSON) ───────────────────────────────
CREATE TABLE IF NOT EXISTS bookings (
    booking_id    INT PRIMARY KEY AUTO_INCREMENT,
    username      VARCHAR(50),
    provider_name ENUM('Agoda','MMT','redBus'),
    booking_type  ENUM('Hotel','Flight','Bus'),
    details       TEXT,
    amount        DECIMAL(10,2),
    booking_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE
);

-- ── Saved Trips ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS saved_trips (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50),
    category      ENUM('Flight','Bus','Hotel'),
    title         VARCHAR(255),
    provider_info VARCHAR(100),
    price_display VARCHAR(50),
    travel_date   DATE,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE
);

-- ── Bus Routes (hardcoded data — auto-populated by servlet) ────
CREATE TABLE IF NOT EXISTS bus_routes (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    source_city     VARCHAR(50) NOT NULL,
    dest_city       VARCHAR(50) NOT NULL,
    operator_name   VARCHAR(100),
    bus_type        VARCHAR(60),
    departure_time  VARCHAR(10),
    arrival_time    VARCHAR(10),
    duration        VARCHAR(20),
    fare            INT,
    available_seats INT DEFAULT 30,
    rating          VARCHAR(5),
    amenities       VARCHAR(200)
);

-- ── Indexes ────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_tb_user   ON trip_bookings (username);
CREATE INDEX IF NOT EXISTS idx_bk_user   ON bookings (username);
CREATE INDEX IF NOT EXISTS idx_st_user   ON saved_trips (username);
CREATE INDEX IF NOT EXISTS idx_bus_route ON bus_routes (source_city, dest_city);

-- ── Default admin user ─────────────────────────────────────────
INSERT IGNORE INTO users (username, password, email, full_name)
VALUES ('admin', 'admin123', 'admin@voyager.com', 'Admin User');
