<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.travel.model.User, java.util.List, java.util.Map" %>
<%
  User busUser = (User) session.getAttribute("loggedUser");
  if (busUser == null) { response.sendRedirect("login.jsp"); return; }
  request.setAttribute("currentPage","bus");

  @SuppressWarnings("unchecked")
  List<Map<String,String>> buses = (List<Map<String,String>>) request.getAttribute("buses");

  String from = (String) request.getAttribute("from"); if(from==null) from="";
  String to   = (String) request.getAttribute("to");   if(to==null)   to="";
  String date = (String) request.getAttribute("date"); if(date==null) date="";
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Bus — Voyager</title>
<link rel="stylesheet" href="css/style.css"/>
</head>
<body style="background-image: url('images/bg6.jpg');background-repeat: no-repeat;background-size: cover; ">
<%@ include file="WEB-INF/nav.jsp" %>

<div class="container page-wrapper" >
  <div class="page-header">
    <h1>Search <span>Bus</span></h1>
    <p>Popular inter-city routes across India</p>
  </div>

  <div class="search-box" >
    <form action="searchBus" method="get">
      <div class="form-grid">
        <div class="form-group">
          <label>From City</label>
          <input type="text" name="from" placeholder="e.g. Hyderabad" value="<%= from %>" required/>
        </div>
        <div class="form-group">
          <label>To City</label>
          <input type="text" name="to" placeholder="e.g. Bangalore" value="<%= to %>" required/>
        </div>
        <div class="form-group">
          <label>Date of Journey</label>
          <input type="date" name="date" value="<%= date %>" required/>
        </div>
        <div class="form-group" style="align-self:flex-end;">
          <button class="btn btn-primary" type="submit">Search Buses</button>
        </div>
      </div>
    </form>
  </div>

  <!-- Available routes hint -->
  <div class="card card-sm" style="margin-bottom:24px;">
    <p style="color:var(--gold);font-size:11px;text-transform:uppercase;letter-spacing:1px;margin-bottom:10px;">Available Routes</p>
    <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:8px;font-size:13px;">
      <span style="color:var(--muted);">🚌 Hyderabad ↔ Bangalore</span>
      <span style="color:var(--muted);">🚌 Mumbai ↔ Pune</span>
      <span style="color:var(--muted);">🚌 Delhi ↔ Jaipur</span>
      <span style="color:var(--muted);">🚌 Chennai ↔ Bengaluru</span>
      <span style="color:var(--muted);">🚌 Mumbai ↔ Goa</span>
      <span style="color:var(--muted);">🚌 Kolkata ↔ Bhubaneswar</span>
      <span style="color:var(--muted);">🚌 Ahmedabad ↔ Mumbai</span>
    </div>
  </div>

  <% if (request.getAttribute("error") != null) { %>
    <div class="alert alert-error">${error}</div>
  <% } %>

  <% if (buses != null) { %>

    <p style="color:var(--muted);font-size:13px;margin-bottom:16px;">
      <strong style="color:var(--text);"><%= buses.size() %></strong> buses ·
      <strong><%= from %></strong> → <strong><%= to %></strong> · <%= date %>
    </p>

    <% if (buses.isEmpty()) { %>
      <div class="empty-state card">
        <h3>No buses found</h3>
      </div>
    <% } else { %>
    <div class="results-grid">
    <% for (Map<String,String> b : buses) {
         String busName   = b.getOrDefault("busName","Bus Service");
         String busType   = b.getOrDefault("busType","");
         String dep       = b.getOrDefault("departure","—");
         String arr       = b.getOrDefault("arrival","—");
         String dur       = b.getOrDefault("duration","");
         String seats     = b.getOrDefault("seats","");
         String price     = b.getOrDefault("price","");
         String rating    = b.getOrDefault("rating","");
         String amenities = b.getOrDefault("amenities","");
         boolean isAC     = busType.toUpperCase().contains("AC");
         String priceDisp = price.isEmpty() ? "—" : "₹ " + price;
         String itemName  = busName + (busType.isEmpty()?"":" ("+busType+")");
    %>
      <div class="result-card">
        <div style="display:flex;justify-content:space-between;align-items:center;">
          <span class="badge badge-bus">Bus</span>
          <div style="display:flex;gap:6px;align-items:center;">
            <% if (isAC) { %><span style="background:rgba(74,144,217,0.15);color:var(--blue);padding:2px 8px;border-radius:4px;font-size:11px;font-weight:600;">AC</span><% } %>
            <% if (!rating.isEmpty()) { %><span style="background:var(--green);color:#fff;padding:2px 8px;border-radius:4px;font-size:11px;font-weight:700;"><%= rating %>★</span><% } %>
          </div>
        </div>

        <div class="bus-name" style="margin-top:10px;"><%= busName %></div>
        <% if (!busType.isEmpty()) { %><div style="color:var(--muted);font-size:13px;margin-bottom:8px;"><%= busType %></div><% } %>

        <div style="display:grid;grid-template-columns:1fr auto 1fr;gap:8px;align-items:center;
                    background:var(--bg3);border-radius:8px;padding:12px;margin:12px 0;">
          <div>
            <div style="font-size:18px;font-weight:700;"><%= b.getOrDefault("from",from) %></div>
            <div style="color:var(--gold);font-size:20px;font-weight:600;"><%= dep %></div>
          </div>
          <div style="text-align:center;">
            <div style="font-size:24px;">🚌</div>
            <div style="color:var(--muted);font-size:12px;"><%= dur %></div>
          </div>
          <div style="text-align:right;">
            <div style="font-size:18px;font-weight:700;"><%= b.getOrDefault("to",to) %></div>
            <div style="color:var(--gold);font-size:20px;font-weight:600;"><%= arr %></div>
          </div>
        </div>

        <% if (!amenities.isEmpty() && !amenities.equals("—")) { %>
          <div style="font-size:12px;color:var(--muted);margin-bottom:6px;">✅ <%= amenities %></div>
        <% } %>

        <% if (!seats.isEmpty()) { %>
          <div style="font-size:13px;color:var(--muted);margin-bottom:8px;">
            Seats: <strong style="color:<%= Integer.parseInt(seats) < 10 ? "var(--red)" : "var(--green)" %>;"><%= seats %> available</strong>
          </div>
        <% } %>

        <div class="price" style="margin-bottom:14px;"><%= priceDisp %> <small>per seat</small></div>

        <form action="bookNow" method="post">
          <input type="hidden" name="category"    value="Bus"/>
          <input type="hidden" name="title"       value="<%= itemName.replace("'","").replace("\"","") %>"/>
          <input type="hidden" name="provider"    value="MMT"/>
          <input type="hidden" name="price"       value="<%= price %>"/>
          <input type="hidden" name="travelDate"  value="<%= date %>"/>
          <input type="hidden" name="detailsJson" value='{"busName":"<%= busName.replace("\"","") %>","type":"<%= busType %>","from":"<%= b.getOrDefault("from",from) %>","to":"<%= b.getOrDefault("to",to) %>","departure":"<%= dep %>","arrival":"<%= arr %>","duration":"<%= dur %>","price":"<%= price %>"}' />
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
