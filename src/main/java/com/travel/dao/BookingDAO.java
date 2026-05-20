package com.travel.dao;

import com.travel.model.Booking;
import com.travel.model.SavedTrip;
import com.travel.model.TripBooking;
import com.travel.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    // ─── bookings table ─────────────────────────────────────────────────────────

    public boolean saveBooking(Booking b) {
        String sql = "INSERT INTO bookings (username, provider_name, booking_type, details, amount) VALUES (?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, b.getUsername());
            ps.setString(2, b.getProviderName());
            ps.setString(3, b.getBookingType());
            ps.setString(4, b.getDetails());
            ps.setBigDecimal(5, b.getAmount());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Booking> getBookingsByUser(String username) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT * FROM bookings WHERE username=? ORDER BY booking_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Booking b = new Booking();
                b.setBookingId(rs.getInt("booking_id"));
                b.setUsername(rs.getString("username"));
                b.setProviderName(rs.getString("provider_name"));
                b.setBookingType(rs.getString("booking_type"));
                b.setDetails(rs.getString("details"));
                b.setAmount(rs.getBigDecimal("amount"));
                b.setBookingDate(rs.getTimestamp("booking_date"));
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // ─── saved_trips table ──────────────────────────────────────────────────────

    public boolean saveSavedTrip(SavedTrip st) {
        String sql = "INSERT INTO saved_trips (username, category, title, provider_info, price_display, travel_date) VALUES (?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, st.getUsername());
            ps.setString(2, st.getCategory());
            ps.setString(3, st.getTitle());
            ps.setString(4, st.getProviderInfo());
            ps.setString(5, st.getPriceDisplay());
            ps.setDate(6, st.getTravelDate());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<SavedTrip> getSavedTripsByUser(String username) {
        List<SavedTrip> list = new ArrayList<>();
        String sql = "SELECT * FROM saved_trips WHERE username=? ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                SavedTrip st = new SavedTrip();
                st.setId(rs.getInt("id"));
                st.setUsername(rs.getString("username"));
                st.setCategory(rs.getString("category"));
                st.setTitle(rs.getString("title"));
                st.setProviderInfo(rs.getString("provider_info"));
                st.setPriceDisplay(rs.getString("price_display"));
                st.setTravelDate(rs.getDate("travel_date"));
                st.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(st);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // ─── trip_bookings table ─────────────────────────────────────────────────────

    public boolean saveTripBooking(TripBooking tb) {
        String sql = "INSERT INTO trip_bookings (username, provider, category, item_name, booking_date, price, status) VALUES (?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tb.getUsername());
            ps.setString(2, tb.getProvider());
            ps.setString(3, tb.getCategory());
            ps.setString(4, tb.getItemName());
            ps.setDate(5, tb.getBookingDate());
            ps.setBigDecimal(6, tb.getPrice());
            ps.setString(7, tb.getStatus() != null ? tb.getStatus() : "SAVED");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<TripBooking> getTripBookingsByUser(String username) {
        List<TripBooking> list = new ArrayList<>();
        String sql = "SELECT * FROM trip_bookings WHERE username=? ORDER BY booking_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                TripBooking tb = new TripBooking();
                tb.setId(rs.getInt("id"));
                tb.setUsername(rs.getString("username"));
                tb.setProvider(rs.getString("provider"));
                tb.setCategory(rs.getString("category"));
                tb.setItemName(rs.getString("item_name"));
                tb.setBookingDate(rs.getDate("booking_date"));
                tb.setPrice(rs.getBigDecimal("price"));
                tb.setStatus(rs.getString("status"));
                list.add(tb);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean deleteTripBooking(int id, String username) {
        String sql = "DELETE FROM trip_bookings WHERE id=? AND username=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setString(2, username);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
