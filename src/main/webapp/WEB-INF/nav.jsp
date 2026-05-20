<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.travel.model.User" %>
<%
  User navUser = (User) session.getAttribute("loggedUser");
  if (navUser == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  String currentPage = (String) request.getAttribute("currentPage");
%>
<nav>
  <a class="nav-logo" href="dashboard.jsp">✈ VoyageVault</a>
  <div class="nav-links" style="align-items: center">
    <a href="dashboard.jsp" class="<%= "dashboard".equals(currentPage) ? "active":"" %>">Dashboard</a>
    <a href="flights.jsp"   class="<%= "flights".equals(currentPage)   ? "active":"" %>">Flights</a>
    <a href="bus.jsp"       class="<%= "bus".equals(currentPage)       ? "active":"" %>">Bus</a>
    <a href="hotels.jsp"    class="<%= "hotels".equals(currentPage)    ? "active":"" %>">Hotels</a>
    <a href="myBookings"    class="<%= "bookings".equals(currentPage)  ? "active":"" %>">My Bookings</a>
    <img src="images/profile.png"   height="30px" width="30px">
    <span style="color:var(--muted); font-size:14px; padding:0 8px;padding-left: 0; align-items: center"><%= navUser.getFullName() != null ? navUser.getFullName() : navUser.getUsername() %></span>
    <a href="logout" class="logout">Logout</a>
  </div>
</nav>
