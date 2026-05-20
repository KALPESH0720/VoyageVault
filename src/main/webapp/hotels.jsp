<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.travel.model.User, java.util.List, java.util.Map" %>
<%
  User htUser = (User) session.getAttribute("loggedUser");
  if (htUser == null) { response.sendRedirect("login.jsp"); return; }
  request.setAttribute("currentPage","hotels");

  @SuppressWarnings("unchecked")
  List<Map<String,String>> hotels = (List<Map<String,String>>) request.getAttribute("hotels");

  String city     = (String) request.getAttribute("city");     if(city==null) city="";
  String checkin  = (String) request.getAttribute("checkin");  if(checkin==null) checkin="";
  String checkout = (String) request.getAttribute("checkout"); if(checkout==null) checkout="";
  String rooms    = (String) request.getAttribute("rooms");    if(rooms==null) rooms="1";
  String adults   = (String) request.getAttribute("adults");   if(adults==null) adults="2";
  String currency = (String) request.getAttribute("currency"); if(currency==null) currency="USD";
  String rawJson  = (String) request.getAttribute("rawJson");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Hotels — Voyager</title>
<link rel="stylesheet" href="css/style.css"/>
</head>
<body  style="background-image: url('images/bg7.jpg');background-repeat: no-repeat;background-size: cover; ">
<%@ include file="WEB-INF/nav.jsp" %>

<div class="container page-wrapper">
  <div class="page-header">
    <h1>Search <span>Hotels</span></h1>
  </div>

  <div class="search-box">
    <form action="searchHotels" method="get">
      <div class="form-grid">
        <div class="form-group">
          <label>City / Destination</label>
          <input type="text" name="city" placeholder="e.g. Dubai, London, Mumbai"
                 value="<%= city %>" required/>
        </div>
        <div class="form-group">
          <label>Check-in</label>
          <input type="date" name="checkin" value="<%= checkin %>" required/>
        </div>
        <div class="form-group">
          <label>Check-out</label>
          <input type="date" name="checkout" value="<%= checkout %>" required/>
        </div>
        <div class="form-group">
          <label>Adults</label>
          <select name="adults">
            <option value="1" <%= "1".equals(adults)?"selected":"" %>>1</option>
            <option value="2" <%= "2".equals(adults)?"selected":"" %>>2</option>
            <option value="3" <%= "3".equals(adults)?"selected":"" %>>3</option>
            <option value="4" <%= "4".equals(adults)?"selected":"" %>>4</option>
          </select>
        </div>
        <div class="form-group">
          <label>Currency</label>
          <select name="currency">
            <option value="USD" <%= "USD".equals(currency)?"selected":"" %>>USD</option>
            <option value="INR" <%= "INR".equals(currency)?"selected":"" %>>INR</option>
            <option value="EUR" <%= "EUR".equals(currency)?"selected":"" %>>EUR</option>
            <option value="GBP" <%= "GBP".equals(currency)?"selected":"" %>>GBP</option>
          </select>
        </div>
        <div class="form-group">
          <label>Star Class</label>
          <select name="stars">
            <option value="">Any</option>
            <option value="3">3 Stars</option>
            <option value="4">4 Stars</option>
            <option value="5">5 Stars</option>
            <option value="4,5">4 &amp; 5 Stars</option>
          </select>
        </div>
        <div class="form-group">
          <label>Sort By</label>
          <select name="sortBy">
            <option value="relevance">Relevance</option>
            <option value="lowest_price">Lowest Price</option>
            <option value="highest_rating">Highest Rating</option>
            <option value="most_reviewed">Most Reviewed</option>
          </select>
        </div>
        <div class="form-group" style="align-self:flex-end;">
          <button class="btn btn-primary" type="submit">Search Hotels</button>
        </div>
      </div>
    </form>
  </div>

  <% if (request.getAttribute("error") != null) { %>
    <div class="alert alert-error">${error}</div>
  <% } %>

  <% if (hotels != null) { %>


    <p style="color:var(--muted);font-size:13px;margin-bottom:16px;">
      <strong style="color:var(--text);"><%= hotels.size() %></strong> hotels in
      <strong><%= city %></strong> · <%= checkin %> → <%= checkout %>
    </p>

    <% if (hotels.isEmpty()) { %>
      <div class="empty-state card">
        <h3>No hotels found</h3>
      </div>
    <% } else { %>
    <div class="results-grid">
    <% for (Map<String,String> h : hotels) {
         String hotelName   = h.getOrDefault("hotelName","Hotel");
         String description = h.getOrDefault("description","");
         String rating      = h.getOrDefault("rating","");
         String reviews     = h.getOrDefault("reviews","");
         String price       = h.getOrDefault("price","");
         String starsDisp   = h.getOrDefault("starsDisplay","");
         String checkInT    = h.getOrDefault("checkIn","");
         String checkOutT   = h.getOrDefault("checkOut","");
         String thumbnail   = h.getOrDefault("thumbnail","");
         String amenities   = h.getOrDefault("amenities","");
         String provider    = h.getOrDefault("provider","Agoda");
         String priceDisp   = price.isEmpty() ? "—" : currency + " " + price;
    %>
      <div class="result-card">
        <span class="badge badge-hotel">Hotel</span>

        <% if (!thumbnail.isEmpty()) { %>
          <img src="<%= thumbnail %>" alt="<%= hotelName.replace("\"","") %>"
               style="width:100%;height:150px;object-fit:cover;border-radius:8px;margin:10px 0 6px;"
               onerror="this.style.display='none'"/>
        <% } %>

        <div class="hotel-name" style="margin-top:8px;"><%= hotelName %></div>

        <% if (!starsDisp.isEmpty()) { %>
          <div style="color:var(--gold);font-size:13px;margin:3px 0;"><%= starsDisp %></div>
        <% } %>

        <% if (!rating.isEmpty()) { %>
          <div style="margin:6px 0;">
            <span style="background:var(--green);color:#fff;padding:2px 8px;border-radius:4px;font-size:12px;font-weight:700;"><%= rating %></span>
            <% if (!reviews.isEmpty()) { %>
              <span style="color:var(--muted);font-size:12px;margin-left:6px;"><%= reviews %> reviews</span>
            <% } %>
          </div>
        <% } %>

        <% if (!description.isEmpty()) { %>
          <p style="color:var(--muted);font-size:12px;margin:6px 0;line-height:1.5;"><%= description %></p>
        <% } %>

        <% if (!amenities.isEmpty()) { %>
          <div style="font-size:12px;color:var(--muted);margin:6px 0;">
            🏊 <em><%= amenities %></em>
          </div>
        <% } %>

        <div style="display:flex;gap:12px;margin:8px 0;font-size:12px;">
          <% if (!checkInT.isEmpty()) { %>
            <span style="color:var(--muted);">Check-in: <strong style="color:var(--text);"><%= checkInT %></strong></span>
          <% } %>
          <% if (!checkOutT.isEmpty()) { %>
            <span style="color:var(--muted);">Check-out: <strong style="color:var(--text);"><%= checkOutT %></strong></span>
          <% } %>
        </div>

        <div style="font-size:12px;color:var(--muted);margin-bottom:10px;">
          Stay: <strong style="color:var(--text);"><%= checkin %></strong> → <strong style="color:var(--text);"><%= checkout %></strong>
        </div>

        <div class="price" style="margin-bottom:14px;"><%= priceDisp %> <small>/night</small></div>

        <form action="bookNow" method="post">
          <input type="hidden" name="category"    value="Hotel"/>
          <input type="hidden" name="title"       value="<%= hotelName.replace("'","").replace("\"","") %>"/>
          <input type="hidden" name="provider"    value="<%= provider %>"/>
          <input type="hidden" name="price"       value="<%= price %>"/>
          <input type="hidden" name="travelDate"  value="<%= checkin %>"/>
          <input type="hidden" name="detailsJson" value='{"hotelName":"<%= hotelName.replace("\"","").replace("'","") %>","rating":"<%= rating %>","price":"<%= price %>","currency":"<%= currency %>","checkin":"<%= checkin %>","checkout":"<%= checkout %>"}'/>
          <button class="btn btn-primary btn-full btn-sm" type="submit">Book Now</button>
        </form>
      </div>
    <% } %>
    </div>
    <% } %>
  <% } %>
</div>
</body>
</html>
