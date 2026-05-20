# ✈ Voyager — Travel Booking System (v5)
### JSP · JDBC · MySQL · ScrapeBadger APIs

---

## API Stack

| Service  | Provider                          | Endpoint                                        |
|----------|-----------------------------------|-------------------------------------------------|
| ✈ Flights | **ScrapeBadger Google Flights**   | `GET /v1/google/flights/search`                 |
| 🏨 Hotels | **ScrapeBadger Google Hotels**    | `GET /v1/google/hotels/search`                  |
| 🚌 Bus    | **Hardcoded MySQL** (bus_routes)  | Pre-loaded popular Indian inter-city routes     |

---

## Quick Setup

### 1 — Run schema
```sql
mysql -u root -p < schema.sql
```

### 2 — Set DB password
`src/main/java/com/travel/util/DBConnection.java` → update `PASSWORD`

### 3 — Set ScrapeBadger API key
`src/main/java/com/travel/util/APIConfig.java`:
```java
public static final String API_KEY = "YOUR_SCRAPEBADGER_API_KEY";
```
Get your key at: https://scrapebadger.com/dashboard

### 4 — Build & Deploy
```bash
mvn clean package
# Copy TravelBooking.war to Tomcat webapps/
```

### 5 — Access
`http://localhost:8080/TravelBooking`
Login: `admin / admin123`

---

## ScrapeBadger API Reference

### Flights — `GET /v1/google/flights/search`
| Parameter      | Required | Description                          |
|----------------|----------|--------------------------------------|
| `departure_id` | ✅       | Origin IATA code (e.g. BOM)          |
| `arrival_id`   | ✅       | Destination IATA code (e.g. DEL)     |
| `outbound_date`| ✅       | YYYY-MM-DD                           |
| `return_date`  | —        | YYYY-MM-DD (round trip only)         |
| `trip_type`    | —        | `one_way` or `round_trip`            |
| `adults`       | —        | Integer (default: 1)                 |
| `travel_class` | —        | economy / business / first           |
| `currency`     | —        | INR, USD, etc.                       |
| `stops`        | —        | any / nonstop / one_stop             |

### Hotels — `GET /v1/google/hotels/search`
| Parameter    | Required | Description                            |
|--------------|----------|----------------------------------------|
| `q`          | ✅       | "Hotels in Dubai" / city name          |
| `check_in`   | ✅       | YYYY-MM-DD                             |
| `check_out`  | ✅       | YYYY-MM-DD                             |
| `adults`     | —        | Integer (default: 2)                   |
| `currency`   | —        | USD, INR, EUR, GBP                     |
| `gl`         | —        | Country code (us, in, gb, ae)          |
| `sort_by`    | —        | relevance / lowest_price               |
| `hotel_class`| —        | Star classes e.g. "4,5"                |

### Auth Header (both endpoints)
```
x-api-key: YOUR_SCRAPEBADGER_API_KEY
```

---

## Bus Routes (Hardcoded)
Bus data is loaded from the `bus_routes` MySQL table.
The `BusSearchServlet.init()` method auto-creates and populates the table on first deploy.

Available routes (bidirectional):
- Hyderabad ↔ Bangalore
- Mumbai ↔ Pune
- Delhi ↔ Jaipur
- Chennai ↔ Bengaluru
- Mumbai ↔ Goa
- Kolkata ↔ Bhubaneswar
- Ahmedabad ↔ Mumbai

---

## Project Structure
```
src/main/java/com/travel/
├── util/
│   ├── APIConfig.java      ← ScrapeBadger base URL + API key
│   ├── DBConnection.java   ← MySQL JDBC
│   ├── HttpUtil.java       ← GET with x-api-key header
│   └── JsonParser.java     ← Regex-based JSON parser (no Jackson)
├── model/
│   ├── User.java
│   ├── Booking.java
│   ├── SavedTrip.java
│   └── TripBooking.java
├── dao/
│   ├── UserDAO.java
│   └── BookingDAO.java
└── servlet/
    ├── LoginServlet.java
    ├── RegisterServlet.java
    ├── LogoutServlet.java
    ├── FlightSearchServlet.java   ← ScrapeBadger flights
    ├── HotelSearchServlet.java    ← ScrapeBadger hotels
    ├── BusSearchServlet.java      ← Reads bus_routes from MySQL
    ├── BookNowServlet.java        ← Saves to all 3 DB tables
    └── MyBookingsServlet.java
```

---

## Important Notes
- No real payment or booking is processed — clicking "Book Now" saves to MySQL only
- The debug panel (gold border) on results pages shows the raw API response for troubleshooting
- Bus table is auto-seeded on first Tomcat startup — no manual SQL needed
- JsonParser uses only standard JDK regex — no Jackson/Gson dependency needed
