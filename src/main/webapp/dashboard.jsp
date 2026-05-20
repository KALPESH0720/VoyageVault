<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.travel.model.User, com.travel.dao.BookingDAO, java.util.List, com.travel.model.TripBooking" %>
<%
  User dashUser = (User) session.getAttribute("loggedUser");
  if (dashUser == null) { response.sendRedirect("login.jsp"); return; }
  request.setAttribute("currentPage","dashboard");

  BookingDAO bDao = new BookingDAO();
  List<TripBooking> recent = bDao.getTripBookingsByUser(dashUser.getUsername());
  int totalCount    = recent.size();
  long flightCount  = recent.stream().filter(b -> "Flight".equals(b.getCategory())).count();
  long busCount     = recent.stream().filter(b -> "Bus".equals(b.getCategory())).count();
  long hotelCount   = recent.stream().filter(b -> "Hotel".equals(b.getCategory())).count();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Dashboard — voyagevault</title>
<link rel="stylesheet" href="css/style.css"/>
</head>
<body  style="background-image: url('images/bg9.png');background-repeat: no-repeat;background-size: cover; ">
<%@ include file="WEB-INF/nav.jsp" %>

<div class="container page-wrapper">

  <div style="margin-bottom:36px; padding:36px; background-image: url('images/bg1.jpg');background-repeat: no-repeat ;height: 500px;width: 1150px;background-size: cover;background-position: center center;");
              border:1px solid var(--border); border-radius:16px; position:relative; overflow:hidden;">
    <div style="position:absolute;top:-60px;right:-60px;width:220px;height:220px;border-radius:50%;
                background:radial-gradient(circle,rgba(200,169,110,0.1),transparent 70%);"></div>
    <p style="color:var(--gold); font-size:13px; text-transform:uppercase; letter-spacing:2px; margin-bottom:8px;">Welcome back</p>
    <h1 style="font-family:'Cormorant Garamond',serif; font-size:42px; font-weight:600; margin-bottom:8px;">
      <%= dashUser.getFullName() != null ? dashUser.getFullName() : dashUser.getUsername() %>
    </h1>
    <p style="color:var(--muted); font-size:15px;">Ready for your next adventure? Search flights, buses, and hotels below.</p>
  </div>

  <!-- Stats -->
  <div class="stats-row">
    <div class="stat-card"><div class="val"><%= totalCount %></div><div class="lbl">Total Bookings</div></div>
    <div class="stat-card"><div class="val"><%= flightCount %></div><div class="lbl">Flights</div></div>
    <div class="stat-card"><div class="val"><%= busCount %></div><div class="lbl">Bus Trips</div></div>
    <div class="stat-card"><div class="val"><%= hotelCount %></div><div class="lbl">Hotels</div></div>
  </div>

  <!-- Quick Access -->
  <h2 style="font-family:'Cormorant Garamond',serif; font-size:26px; margin-bottom:20px;">Where to next?</h2>
  <div style="display:grid; grid-template-columns:repeat(auto-fill,minmax(300px,1.5fr)); gap:16px; margin-bottom:44px;">

    <a href="flights.jsp" class="result-card" style="text-decoration:none; display:block;">
      <div style="font-size:36px; margin-bottom:14px;"><img src="images/flight.jpg" height="400px" width="320px"></div>
      <div class="hotel-name">Flights</div>
      <p style="color:var(--muted); font-size:13px; margin-top:6px; line-height:1.5;">
     Best flight booking with great discounts <br>
        For whom you are waiting!! grab before gone
      </p>
      <div style="margin-top:14px; color:var(--gold); font-size:13px; font-weight:600;">Book Now →</div>
    </a>

    <a href="bus.jsp" class="result-card" style="text-decoration:none; display:block;">
      <div style="font-size:36px; margin-bottom:14px;"><img src="images/bus.jpg" height="400px" width="320px"></div>
      <div class="hotel-name">Bus</div>
      <p style="color:var(--muted); font-size:13px; margin-top:6px; line-height:1.5;">
      Exiting discounts on bus booking!!
        <br><b>LIMITED TIME OFFER</b>
      </p>
      <div style="margin-top:14px; color:var(--gold); font-size:13px; font-weight:600;">Book Now →</div>
    </a>

    <a href="hotels.jsp" class="result-card" style="text-decoration:none; display:block;">
      <div style="font-size:36px; margin-bottom:14px;"><img src="images/hotel.jpg" height="400px" width="320px"></div>
      <div class="hotel-name">Hotels</div>
      <p style="color:var(--muted); font-size:13px; margin-top:6px; line-height:1.5;">
        Compare hotel prices from 200+ OTAs,<br>
        with Amazing card discounts<br> Enjoy Your Holiday in Luxirious palace
      </p>
      <div style="margin-top:14px; color:var(--gold); font-size:13px; font-weight:600;">Book Now →</div>
    </a>

  </div>



  <!-- Recent Bookings -->
  <div class="card">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
      <h2 style="font-family:'Cormorant Garamond',serif; font-size:22px;">Recent Bookings</h2>
      <a href="myBookings" class="btn btn-ghost btn-sm">View All</a>
    </div>
    <% if (recent.isEmpty()) { %>
      <div class="empty-state" style="padding:30px 20px;">
        <h3>No bookings yet</h3>
        <p>Search for flights, buses, or hotels and click "Book Now".</p>
      </div>
    <% } else { %>
    <table>
      <thead>
        <tr><th>Type</th><th>Item</th><th>Provider</th><th>Date</th><th>Price</th><th>Status</th></tr>
      </thead>
      <tbody>
      <% for (int i = 0; i < Math.min(5, recent.size()); i++) {
           TripBooking tb = recent.get(i); %>
        <tr>
          <td><span class="badge badge-<%= tb.getCategory().toLowerCase() %>"><%= tb.getCategory() %></span></td>
          <td style="max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;"><strong><%= tb.getItemName() %></strong></td>
          <td><%= tb.getProvider() %></td>
          <td><%= tb.getBookingDate() != null ? tb.getBookingDate().toString() : "—" %></td>
          <td style="color:var(--gold);font-weight:700;"><%= tb.getPrice() != null ? tb.getPrice().toPlainString() : "—" %></td>
          <td><span class="badge badge-saved"><%= tb.getStatus() %></span></td>
        </tr>
      <% } %>
      </tbody>
    </table>
    <% } %>
  </div>
</div>
</body>
</html>
