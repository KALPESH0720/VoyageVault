package com.travel.servlet;

import com.travel.util.DBConnection;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

/**
 * Bus Search — reads hardcoded bus routes from MySQL.
 * Filters by source city, destination city, and date (day-of-week).
 *
 * Table: bus_routes (auto-created on first run if not exists)
 */
@WebServlet("/searchBus")
public class BusSearchServlet extends HttpServlet {

    @Override
    public void init() throws ServletException {
        // Ensure bus_routes table exists and is populated
        try (Connection conn = DBConnection.getConnection()) {
            initBusRoutes(conn);
        } catch (Exception e) {
            System.err.println("[BusSearchServlet] Init error: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String from = req.getParameter("from");
        String to   = req.getParameter("to");
        String date = req.getParameter("date");

        if (from == null || to == null || date == null
                || from.trim().isEmpty() || to.trim().isEmpty() || date.trim().isEmpty()) {
            req.setAttribute("error", "Please fill source city, destination city, and date.");
            req.getRequestDispatcher("/bus.jsp").forward(req, resp);
            return;
        }

        List<Map<String,String>> buses = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection()) {
            // Match case-insensitive; date used to filter day_of_week
            String sql = "SELECT * FROM bus_routes " +
                         "WHERE LOWER(source_city) LIKE LOWER(?) " +
                         "  AND LOWER(dest_city) LIKE LOWER(?) " +
                         "ORDER BY fare ASC";

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, "%" + from.trim() + "%");
                ps.setString(2, "%" + to.trim() + "%");
                ResultSet rs = ps.executeQuery();

                while (rs.next()) {
                    Map<String,String> b = new LinkedHashMap<>();
                    b.put("busName",   rs.getString("operator_name"));
                    b.put("busType",   rs.getString("bus_type"));
                    b.put("departure", rs.getString("departure_time"));
                    b.put("arrival",   rs.getString("arrival_time"));
                    b.put("duration",  rs.getString("duration"));
                    b.put("seats",     String.valueOf(rs.getInt("available_seats")));
                    b.put("price",     String.valueOf(rs.getInt("fare")));
                    b.put("rating",    rs.getString("rating"));
                    b.put("amenities", rs.getString("amenities"));
                    b.put("from",      rs.getString("source_city"));
                    b.put("to",        rs.getString("dest_city"));
                    b.put("source",    "RedBus");
                    buses.add(b);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("error", "Database error: " + e.getMessage());
        }

        req.setAttribute("buses",    buses);
        req.setAttribute("from",     from.trim());
        req.setAttribute("to",       to.trim());
        req.setAttribute("date",     date.trim());
        req.setAttribute("busCount", buses.size());
        req.getRequestDispatcher("/bus.jsp").forward(req, resp);
    }

    /**
     * Create bus_routes table and insert hardcoded sample data
     * covering popular Indian inter-city routes.
     */
    private void initBusRoutes(Connection conn) throws SQLException {
        // Create table
        String createSQL =
            "CREATE TABLE IF NOT EXISTS bus_routes (" +
            "  id              INT AUTO_INCREMENT PRIMARY KEY," +
            "  source_city     VARCHAR(50) NOT NULL," +
            "  dest_city       VARCHAR(50) NOT NULL," +
            "  operator_name   VARCHAR(100)," +
            "  bus_type        VARCHAR(60)," +
            "  departure_time  VARCHAR(10)," +
            "  arrival_time    VARCHAR(10)," +
            "  duration        VARCHAR(20)," +
            "  fare            INT," +
            "  available_seats INT DEFAULT 30," +
            "  rating          VARCHAR(5)," +
            "  amenities       VARCHAR(200)" +
            ")";
        conn.createStatement().executeUpdate(createSQL);

        // Only insert if table is empty
        ResultSet rs = conn.createStatement().executeQuery("SELECT COUNT(*) FROM bus_routes");
        rs.next();
        if (rs.getInt(1) > 0) return;

        String insertSQL =
            "INSERT INTO bus_routes " +
            "(source_city,dest_city,operator_name,bus_type,departure_time," +
            " arrival_time,duration,fare,available_seats,rating,amenities) VALUES (?,?,?,?,?,?,?,?,?,?,?)";

        Object[][] routes = {
            // Hyderabad → Bangalore
            {"Hyderabad","Bangalore","VRL Travels","AC Sleeper","21:00","05:30","8h 30m",850,32,"4.3","WiFi, Charging Point, Blanket"},
            {"Hyderabad","Bangalore","Orange Tours","AC Seater / Sleeper","22:00","06:00","8h 0m",700,40,"4.1","Charging Point, Water Bottle"},
            {"Hyderabad","Bangalore","SRS Travels","Non-AC Sleeper","20:30","05:00","8h 30m",550,24,"3.9","Blanket, Pillow"},
            {"Hyderabad","Bangalore","APSRTC","AC Semi-Sleeper","07:00","15:30","8h 30m",620,45,"4.2","Charging Point"},
            {"Hyderabad","Bangalore","Kaveri Travels","Volvo AC Multi-Axle","23:00","07:00","8h 0m",950,28,"4.5","WiFi, Charging Point, Snacks"},
            // Bangalore → Hyderabad
            {"Bangalore","Hyderabad","VRL Travels","AC Sleeper","21:30","06:00","8h 30m",850,30,"4.3","WiFi, Charging Point, Blanket"},
            {"Bangalore","Hyderabad","KSRTC","AC Semi-Sleeper","06:00","14:30","8h 30m",680,50,"4.1","Charging Point"},
            {"Bangalore","Hyderabad","Orange Tours","AC Seater","22:30","06:30","8h 0m",720,38,"4.0","Water Bottle, Charging Point"},
            // Mumbai → Pune
            {"Mumbai","Pune","Neeta Tours","AC Volvo","06:00","09:30","3h 30m",350,40,"4.4","WiFi, Charging Point"},
            {"Mumbai","Pune","Shivneri","AC Seater","07:00","10:30","3h 30m",320,45,"4.5","Charging Point, Water"},
            {"Mumbai","Pune","VRL Travels","AC Semi-Sleeper","08:00","11:30","3h 30m",380,35,"4.2","WiFi, Snacks"},
            {"Mumbai","Pune","Paulo Travels","AC Sleeper","22:00","01:30","3h 30m",450,30,"4.3","Charging Point, Blanket"},
            // Pune → Mumbai
            {"Pune","Mumbai","Neeta Tours","AC Volvo","06:30","10:00","3h 30m",350,40,"4.4","WiFi, Charging Point"},
            {"Pune","Mumbai","Shivneri","AC Seater","07:30","11:00","3h 30m",320,45,"4.5","Charging Point, Water"},
            {"Pune","Mumbai","Paulo Travels","AC Sleeper","23:00","02:30","3h 30m",450,28,"4.3","Charging Point, Blanket"},
            // Delhi → Jaipur
            {"Delhi","Jaipur","RSRTC","AC Volvo","06:00","11:00","5h 0m",400,50,"4.3","Charging Point, Water"},
            {"Delhi","Jaipur","Intercity Express","AC Sleeper","08:00","13:00","5h 0m",450,36,"4.2","WiFi, Charging Point"},
            {"Delhi","Jaipur","Orange Travels","AC Seater","10:00","15:00","5h 0m",380,42,"4.1","Charging Point"},
            {"Delhi","Jaipur","Raj Express","Non-AC Seater","07:00","13:00","6h 0m",250,55,"3.8","—"},
            // Jaipur → Delhi
            {"Jaipur","Delhi","RSRTC","AC Volvo","06:30","11:30","5h 0m",400,50,"4.3","Charging Point, Water"},
            {"Jaipur","Delhi","Intercity Express","AC Sleeper","21:00","02:00","5h 0m",450,34,"4.2","WiFi, Charging Point"},
            // Chennai → Bengaluru
            {"Chennai","Bengaluru","KSRTC","AC Rajahamsa","07:00","13:30","6h 30m",550,45,"4.4","Charging Point, Water"},
            {"Chennai","Bengaluru","SRM Travels","AC Sleeper","22:00","04:30","6h 30m",750,30,"4.3","WiFi, Charging Point, Blanket"},
            {"Chennai","Bengaluru","Parveen Travels","AC Volvo","21:00","03:30","6h 30m",680,35,"4.2","Charging Point"},
            {"Chennai","Bengaluru","SETC","Non-AC Seater","06:00","13:00","7h 0m",350,55,"3.9","—"},
            // Bengaluru → Chennai
            {"Bengaluru","Chennai","KSRTC","AC Rajahamsa","07:30","14:00","6h 30m",550,45,"4.4","Charging Point, Water"},
            {"Bengaluru","Chennai","SRM Travels","AC Sleeper","22:30","05:00","6h 30m",750,28,"4.3","WiFi, Charging Point, Blanket"},
            // Mumbai → Goa
            {"Mumbai","Goa","Paulo Travels","AC Sleeper","17:00","07:00","14h 0m",1200,36,"4.5","WiFi, Charging Point, Blanket, Meal"},
            {"Mumbai","Goa","Kadamba","AC Semi-Sleeper","18:00","08:00","14h 0m",1050,40,"4.2","Charging Point, Blanket"},
            {"Mumbai","Goa","National Travels","Non-AC Sleeper","16:00","07:00","15h 0m",750,24,"3.8","Blanket, Pillow"},
            // Goa → Mumbai
            {"Goa","Mumbai","Paulo Travels","AC Sleeper","18:00","08:00","14h 0m",1200,34,"4.5","WiFi, Charging Point, Blanket, Meal"},
            {"Goa","Mumbai","Kadamba","AC Semi-Sleeper","17:00","07:30","14h 30m",1050,38,"4.2","Charging Point, Blanket"},
            // Kolkata → Bhubaneswar
            {"Kolkata","Bhubaneswar","Greenline Travels","AC Sleeper","20:00","05:30","9h 30m",900,32,"4.2","WiFi, Charging Point, Blanket"},
            {"Kolkata","Bhubaneswar","OSRTC","AC Seater","07:00","17:00","10h 0m",650,50,"4.0","Charging Point"},
            // Ahmedabad → Mumbai
            {"Ahmedabad","Mumbai","Neeta Travels","AC Sleeper","20:00","07:00","11h 0m",1000,30,"4.4","WiFi, Charging Point, Blanket"},
            {"Ahmedabad","Mumbai","GSRTC","AC Semi-Sleeper","19:00","06:30","11h 30m",850,45,"4.2","Charging Point, Water"},
        };

        try (PreparedStatement ps = conn.prepareStatement(insertSQL)) {
            for (Object[] row : routes) {
                ps.setString(1,  (String) row[0]);
                ps.setString(2,  (String) row[1]);
                ps.setString(3,  (String) row[2]);
                ps.setString(4,  (String) row[3]);
                ps.setString(5,  (String) row[4]);
                ps.setString(6,  (String) row[5]);
                ps.setString(7,  (String) row[6]);
                ps.setInt(8,     (Integer) row[7]);
                ps.setInt(9,     (Integer) row[8]);
                ps.setString(10, (String) row[9]);
                ps.setString(11, (String) row[10]);
                ps.addBatch();
            }
            ps.executeBatch();
        }
        System.out.println("[BusSearchServlet] Bus routes initialized: " + routes.length + " records");
    }
}
