<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.travel.model.*, com.travel.dao.BookingDAO, java.util.List" %>
<%
  User mbUser = (User) session.getAttribute("loggedUser");
  if (mbUser == null) { response.sendRedirect("login.jsp"); return; }
  request.setAttribute("currentPage","bookings");

  BookingDAO mbDao   = new BookingDAO();
  String username    = mbUser.getUsername();
  List<TripBooking> tripBookings = mbDao.getTripBookingsByUser(username);
  List<Booking>     bookings     = mbDao.getBookingsByUser(username);
  List<SavedTrip>   savedTrips   = mbDao.getSavedTripsByUser(username);

  long flightCount = tripBookings.stream().filter(b->"Flight".equals(b.getCategory())).count();
  long trainCount  = tripBookings.stream().filter(b->"Train".equals(b.getCategory())).count();
  long hotelCount  = tripBookings.stream().filter(b->"Hotel".equals(b.getCategory())).count();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>My Bookings — Voyager</title>
<link rel="stylesheet" href="css/style.css"/>
</head>
<body   style="background-image: url('images/bg8.jpg');background-repeat: no-repeat;background-size: cover; ">
<%@ include file="WEB-INF/nav.jsp" %>

<div class="container page-wrapper">
  <div class="page-header" style="text-align:left;">
    <h1>My <span>Bookings</span></h1>
    <p>All saved trips across flights, trains, and hotels</p>
  </div>

  <% if ("true".equals(request.getParameter("success"))) { %>
    <div class="alert alert-success">
      ✅ Booking saved successfully! This is a demo — no real payment was charged.
    </div>
  <% } %>

  <!-- Stats Row -->
  <div class="stats-row" style="margin-bottom:32px;">
    <div class="stat-card">
      <div class="val"><%= tripBookings.size() %></div>
      <div class="lbl">Total Trips</div>
    </div>
    <div class="stat-card">
      <div class="val"><%= flightCount %></div>
      <div class="lbl">Flights</div>
    </div>
    <div class="stat-card">
      <div class="val"><%= trainCount %></div>
      <div class="lbl">Trains</div>
    </div>
    <div class="stat-card">
      <div class="val"><%= hotelCount %></div>
      <div class="lbl">Hotels</div>
    </div>
    <div class="stat-card">
      <div class="val"><%= bookings.size() %></div>
      <div class="lbl">Provider Records</div>
    </div>
    <div class="stat-card">
      <div class="val"><%= savedTrips.size() %></div>
      <div class="lbl">Saved Trips</div>
    </div>
  </div>

  <!-- Tab Navigation -->
  <div class="tab-nav">
    <button class="tab-btn active" onclick="showTab('tabTrip',this)">Trip Bookings</button>
    <button class="tab-btn"        onclick="showTab('tabProvider',this)">Provider Records</button>
    <button class="tab-btn"        onclick="showTab('tabSaved',this)">Saved Trips</button>
  </div>

  <!-- ══ Tab 1: trip_bookings ══════════════════════════════════════ -->
  <div id="tabTrip" class="tab-content">
    <div class="card">
      <% if (tripBookings.isEmpty()) { %>
        <div class="empty-state">
          <h3>No bookings yet</h3>
          <p>Search flights, trains, or hotels and click "Book Now".</p>
        </div>
      <% } else { %>
      <table>
        <thead>
          <tr>
            <th>#</th>
            <th>Type</th>
            <th>Item</th>
            <th>Provider</th>
            <th>Travel Date</th>
            <th>Price</th>
            <th>Status</th>
            <th>Action</th>
          </tr>
        </thead>
        <tbody>
        <% for (TripBooking tb : tripBookings) { %>
          <tr>
            <td style="color:var(--muted); font-size:12px;">#<%= tb.getId() %></td>
            <td>
              <span class="badge badge-<%= tb.getCategory().toLowerCase() %>">
                <%= tb.getCategory() %>
              </span>
            </td>
            <td style="max-width:220px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">
              <strong><%= tb.getItemName() %></strong>
            </td>
            <td><%= tb.getProvider() %></td>
            <td><%= tb.getBookingDate() != null ? tb.getBookingDate().toString() : "—" %></td>
            <td style="color:var(--gold); font-weight:700;">
              <%= tb.getPrice() != null ? tb.getPrice().toPlainString() : "—" %>
            </td>
            <td><span class="badge badge-saved"><%= tb.getStatus() %></span></td>
            <td>
              <form action="myBookings" method="post" style="display:inline;"
                    onsubmit="return confirm('Delete this booking record?')">
                <input type="hidden" name="action" value="delete"/>
                <input type="hidden" name="id" value="<%= tb.getId() %>"/>
                <button class="btn btn-danger btn-sm" type="submit">Delete</button>
              </form>
            </td>
          </tr>
        <% } %>
        </tbody>
      </table>
      <% } %>
    </div>
  </div>

  <!-- ══ Tab 2: bookings (provider records) ════════════════════════ -->
  <div id="tabProvider" class="tab-content" style="display:none;">
    <div class="card">
      <% if (bookings.isEmpty()) { %>
        <div class="empty-state"><h3>No provider records</h3></div>
      <% } else { %>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Type</th>
            <th>Provider</th>
            <th>Amount</th>
            <th>Booked At</th>
            <th>Details (JSON)</th>
          </tr>
        </thead>
        <tbody>
        <% for (Booking b : bookings) { %>
          <tr>
            <td style="color:var(--muted); font-size:12px;">#<%= b.getBookingId() %></td>
            <td>
              <span class="badge badge-<%= b.getBookingType().toLowerCase() %>">
                <%= b.getBookingType() %>
              </span>
            </td>
            <td><%= b.getProviderName() %></td>
            <td style="color:var(--gold); font-weight:700;">
              <%= b.getAmount() != null ? b.getAmount().toPlainString() : "—" %>
            </td>
            <td style="font-size:12px; color:var(--muted);">
              <%= b.getBookingDate() != null ? b.getBookingDate().toString().substring(0,16) : "—" %>
            </td>
            <td>
              <span style="font-size:11px; color:var(--muted); font-family:monospace;
                           max-width:200px; display:block; overflow:hidden;
                           text-overflow:ellipsis; white-space:nowrap;"
                    title="<%= b.getDetails() != null ? b.getDetails().replace("\"","&quot;") : "" %>">
                <%= b.getDetails() != null ? b.getDetails() : "" %>
              </span>
            </td>
          </tr>
        <% } %>
        </tbody>
      </table>
      <% } %>
    </div>
  </div>

  <!-- ══ Tab 3: saved_trips ════════════════════════════════════════ -->
  <div id="tabSaved" class="tab-content" style="display:none;">
    <% if (savedTrips.isEmpty()) { %>
      <div class="empty-state card"><h3>No saved trips</h3></div>
    <% } else { %>
    <div class="results-grid">
      <% for (SavedTrip st : savedTrips) { %>
        <div class="result-card">
          <span class="badge badge-<%= st.getCategory().toLowerCase() %>"><%= st.getCategory() %></span>
          <div class="hotel-name" style="margin-top:10px;"><%= st.getTitle() %></div>
          <div class="meta">
            <span>Provider <strong><%= st.getProviderInfo() != null ? st.getProviderInfo() : "—" %></strong></span>
          </div>
          <div class="meta">
            <span>Travel <strong><%= st.getTravelDate() != null ? st.getTravelDate().toString() : "—" %></strong></span>
          </div>
          <div class="price"><%= st.getPriceDisplay() != null ? st.getPriceDisplay() : "—" %></div>
          <p style="font-size:11px; color:var(--muted); margin-top:8px;">
            Saved on <%= st.getCreatedAt() != null ? st.getCreatedAt().toString().substring(0,10) : "" %>
          </p>
        </div>
      <% } %>
    </div>
    <% } %>
  </div>

</div>

<script>
function showTab(id, btn) {
  document.querySelectorAll('.tab-content').forEach(function(el){ el.style.display='none'; });
  document.querySelectorAll('.tab-btn').forEach(function(b){ b.classList.remove('active'); });
  document.getElementById(id).style.display = '';
  btn.classList.add('active');
}
</script>
</body>
</html>
