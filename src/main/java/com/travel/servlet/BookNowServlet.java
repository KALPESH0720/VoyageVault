package com.travel.servlet;

import com.travel.dao.BookingDAO;
import com.travel.model.Booking;
import com.travel.model.SavedTrip;
import com.travel.model.TripBooking;
import com.travel.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;

/**
 * BookNowServlet — saves a booking into all three DB tables.
 * No real payment or reservation is made; this is a demo system.
 *
 * POST params:
 *   category    – Flight | Train | Hotel
 *   title       – display label  (e.g. "Air India AI101 (DEL→BOM)")
 *   provider    – raw provider string (GoFlightLabs / IRCTC / Agoda / MMT etc.)
 *   price       – numeric amount
 *   travelDate  – YYYY-MM-DD
 *   detailsJson – JSON blob from API response
 */
@WebServlet("/bookNow")
public class BookNowServlet extends HttpServlet {

    private final BookingDAO dao = new BookingDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User   user     = (User) session.getAttribute("loggedUser");
        String username = user.getUsername();

        String category    = req.getParameter("category");      // Flight | Train | Hotel
        String title       = req.getParameter("title");
        String providerRaw = req.getParameter("provider");
        String priceStr    = req.getParameter("price");
        String travelDate  = req.getParameter("travelDate");
        String detailsJson = req.getParameter("detailsJson");

        // Parse price safely
        BigDecimal price = BigDecimal.ZERO;
        try { price = new BigDecimal(priceStr.trim()); } catch (Exception ignored) {}

        // Parse date safely
        Date sqlDate = null;
        try {
            if (travelDate != null && !travelDate.trim().isEmpty())
                sqlDate = Date.valueOf(travelDate.trim());
        } catch (Exception ignored) {}

        String provider = resolveProvider(providerRaw, category);

        // ── 1. bookings table ─────────────────────────────────────────────────────
        Booking booking = new Booking();
        booking.setUsername(username);
        booking.setProviderName(provider);   // Agoda | MMT | redBus
        booking.setBookingType(category);    // Hotel | Flight | Train
        booking.setDetails(detailsJson != null ? detailsJson : "{}");
        booking.setAmount(price);
        dao.saveBooking(booking);

        // ── 2. saved_trips table ──────────────────────────────────────────────────
        SavedTrip savedTrip = new SavedTrip();
        savedTrip.setUsername(username);
        savedTrip.setCategory(category);
        savedTrip.setTitle(title);
        savedTrip.setProviderInfo(providerRaw);
        savedTrip.setPriceDisplay(formatPrice(category, price));
        savedTrip.setTravelDate(sqlDate);
        dao.saveSavedTrip(savedTrip);

        // ── 3. trip_bookings table ────────────────────────────────────────────────
        TripBooking tb = new TripBooking();
        tb.setUsername(username);
        tb.setProvider(provider);
        tb.setCategory(category);
        tb.setItemName(title);
        tb.setBookingDate(sqlDate);
        tb.setPrice(price);
        tb.setStatus("SAVED");
        dao.saveTripBooking(tb);

        resp.sendRedirect(req.getContextPath() + "/myBookings?success=true");
    }

    /**
     * Map raw provider string → one of the ENUM values: Agoda | MMT | redBus
     */
    private String resolveProvider(String raw, String category) {
        if (raw == null) raw = "";
        String r = raw.toLowerCase();
        if (r.contains("agoda"))               return "Agoda";
        if (r.contains("mmt") || r.contains("makemytrip")) return "MMT";
        // Flights → MMT, Trains → MMT, Hotels → Agoda
        if ("Hotel".equals(category))  return "Agoda";
        return "MMT";
    }

    private String formatPrice(String category, BigDecimal price) {
        String val = price.toPlainString();
        if ("Train".equals(category)) return "₹" + val;
        if ("Hotel".equals(category)) return "$" + val;
        return "$" + val; // Flight
    }
}
