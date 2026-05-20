package com.travel.servlet;

import com.travel.dao.BookingDAO;
import com.travel.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/myBookings")
public class MyBookingsServlet extends HttpServlet {
    private final BookingDAO dao = new BookingDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("loggedUser");
        String username = user.getUsername();

        req.setAttribute("bookings",     dao.getBookingsByUser(username));
        req.setAttribute("savedTrips",   dao.getSavedTripsByUser(username));
        req.setAttribute("tripBookings", dao.getTripBookingsByUser(username));
        req.getRequestDispatcher("/myBookings.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("loggedUser");
        String action = req.getParameter("action");

        if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            dao.deleteTripBooking(id, user.getUsername());
        }

        resp.sendRedirect(req.getContextPath() + "/myBookings");
    }
}
