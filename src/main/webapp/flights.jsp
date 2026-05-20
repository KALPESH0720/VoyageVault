<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.travel.model.User, java.util.List, java.util.Map" %>
<%
  User flUser = (User) session.getAttribute("loggedUser");
  if (flUser == null) { response.sendRedirect("login.jsp"); return; }
  request.setAttribute("currentPage","flights");

  @SuppressWarnings("unchecked")
  List<Map<String,String>> flights       = (List<Map<String,String>>) request.getAttribute("flights");
  @SuppressWarnings("unchecked")
  List<Map<String,String>> returnFlights = (List<Map<String,String>>) request.getAttribute("returnFlights");

  String origin      = (String) request.getAttribute("origin");      if(origin==null) origin="";
  String destination = (String) request.getAttribute("destination"); if(destination==null) destination="";
  String date        = (String) request.getAttribute("date");        if(date==null) date="";
  String returnDate  = (String) request.getAttribute("returnDate");  if(returnDate==null) returnDate="";
  String tripType    = (String) request.getAttribute("tripType");    if(tripType==null) tripType="oneway";
  String adults      = (String) request.getAttribute("adults");      if(adults==null) adults="1";
  String rawJson     = (String) request.getAttribute("rawJson");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Flights — Voyager</title>
<link rel="stylesheet" href="css/style.css"/>
</head>
<body style="background-image: url('images/bg5.jpg'); background-size: cover;background-repeat: no-repeat">
<%@ include file="WEB-INF/nav.jsp" %>

<div class="container page-wrapper" >
  <div class="page-header">
    <h1>Search <span>Flights</span></h1>
    <p>Powered by Google Flights via ScrapeBadger</p>
  </div>

  <div class="search-box">
    <form action="searchFlights" method="get">
      <div class="form-grid">
        <div class="form-group">
          <label>Trip Type</label>
          <select name="tripType" id="tripSel" onchange="toggleReturn()">
            <option value="oneway"    <%= !"roundtrip".equals(tripType)?"selected":"" %>>One Way</option>
            <option value="roundtrip" <%=  "roundtrip".equals(tripType)?"selected":"" %>>Round Trip</option>
          </select>
        </div>
        <div class="form-group">
          <label>From (IATA)</label>
          <input type="text" name="origin" placeholder="e.g. BOM" maxlength="3"
                 value="<%= origin %>" required style="text-transform:uppercase;"/>
        </div>
        <div class="form-group">
          <label>To (IATA)</label>
          <input type="text" name="destination" placeholder="e.g. DEL" maxlength="3"
                 value="<%= destination %>" required style="text-transform:uppercase;"/>
        </div>
        <div class="form-group">
          <label>Departure Date</label>
          <input type="date" name="date" value="<%= date %>" required/>
        </div>
        <div class="form-group" id="retGroup" style="<%= !"roundtrip".equals(tripType)?"display:none":"" %>">
          <label>Return Date</label>
          <input type="date" name="returnDate" value="<%= returnDate %>"/>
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
          <label>Class</label>
          <select name="travelClass">
            <option value="economy">Economy</option>
            <option value="premium_economy">Premium Economy</option>
            <option value="business">Business</option>
            <option value="first">First</option>
          </select>
        </div>
        <div class="form-group">
          <label>Stops</label>
          <select name="stops">
            <option value="any">Any</option>
            <option value="nonstop">Non-stop only</option>
            <option value="one_stop">1 stop max</option>
          </select>
        </div>
        <div class="form-group" style="align-self:flex-end;">
          <button class="btn btn-primary" type="submit">Search Flights</button>
        </div>
      </div>
    </form>
  </div>

  <!-- Airport codes -->
  <div class="card card-sm" style="margin-bottom:24px;">
    <p style="color:var(--gold);font-size:11px;text-transform:uppercase;letter-spacing:1px;margin-bottom:8px;">Common Airport Codes</p>
    <div style="display:flex;flex-wrap:wrap;gap:12px;font-size:13px;color:var(--muted);">
      <span>Mumbai — <strong style="color:var(--text);">BOM</strong></span>
      <span>Delhi — <strong style="color:var(--text);">DEL</strong></span>
      <span>Bengaluru — <strong style="color:var(--text);">BLR</strong></span>
      <span>Chennai — <strong style="color:var(--text);">MAA</strong></span>
      <span>Hyderabad — <strong style="color:var(--text);">HYD</strong></span>
      <span>Kolkata — <strong style="color:var(--text);">CCU</strong></span>
      <span>Goa — <strong style="color:var(--text);">GOI</strong></span>
      <span>London — <strong style="color:var(--text);">LHR</strong></span>
      <span>Dubai — <strong style="color:var(--text);">DXB</strong></span>
      <span>New York — <strong style="color:var(--text);">JFK</strong></span>
    </div>
  </div>

  <% if (request.getAttribute("error") != null) { %>
    <div class="alert alert-error">${error}</div>
  <% } %>

  <% if (flights != null) { %>


    <% if (!"roundtrip".equals(tripType)) { %>
      <p style="color:var(--muted);font-size:13px;margin-bottom:16px;">
        <strong style="color:var(--text);"><%= flights.size() %></strong> flights ·
        <strong><%= origin %></strong> → <strong><%= destination %></strong> · <%= date %>
      </p>
    <% } else { %>
      <h3 style="font-family:'Cormorant Garamond',serif;font-size:22px;color:var(--gold);margin-bottom:16px;">↗ Outbound · <%= origin %> → <%= destination %></h3>
    <% } %>

    <% if (flights.isEmpty()) { %>
      <div class="empty-state card" style="margin-bottom:24px;">
        <h3>No flights found</h3>
        <p>Check your API key in APIConfig.java, use valid IATA codes, and pick a future date.</p>
      </div>
    <% } else { %>
    <div class="results-grid" style="margin-bottom:32px;">
    <% for (Map<String,String> f : flights) {
         String airline    = f.getOrDefault("airline","Airline");
         String flightNo   = f.getOrDefault("flightNo","");
         String airplane   = f.getOrDefault("airplane","");
         String logo       = f.getOrDefault("airlineLogo","");
         String dep        = f.getOrDefault("departure","—");
         String arr        = f.getOrDefault("arrival","—");
         String depAirport = f.getOrDefault("depAirport","");
         String arrAirport = f.getOrDefault("arrAirport","");
         String dur        = f.getOrDefault("duration","");
         String stops      = f.getOrDefault("stops","");
         String price      = f.getOrDefault("price","");
         String priceDisp  = price.isEmpty() ? "—" : "₹ " + price;
         String itemName   = airline + (flightNo.isEmpty()?"":" "+flightNo) + " ("+origin+"→"+destination+")";
    %>
      <div class="result-card">
        <div style="display:flex;justify-content:space-between;align-items:center;">
          <span class="badge badge-flight">Flight</span>
          <% if (!stops.isEmpty()) { %>
            <span style="font-size:11px;color:<%= stops.contains("Non")?"var(--green)":"var(--muted)" %>;font-weight:600;"><%= stops %></span>
          <% } %>
        </div>

        <div style="display:flex;align-items:center;gap:10px;margin-top:10px;">
          <% if (!logo.isEmpty()) { %>
            <img src="<%= logo %>" alt="<%= airline %>" style="width:32px;height:32px;object-fit:contain;border-radius:4px;" onerror="this.style.display='none'"/>
          <% } %>
          <div>
            <div class="airline"><%= airline %></div>
            <% if (!flightNo.isEmpty()) { %>
              <div style="color:var(--muted);font-size:12px;"><%= flightNo %><%= airplane.isEmpty()?"":" · "+airplane %></div>
            <% } %>
          </div>
        </div>

        <div style="display:grid;grid-template-columns:1fr auto 1fr;gap:8px;align-items:center;
                    background:var(--bg3);border-radius:8px;padding:12px;margin:12px 0;">
          <div>
            <div style="font-size:24px;font-weight:700;"><%= origin %></div>
            <div style="color:var(--gold);font-size:20px;font-weight:600;"><%= dep %></div>
            <div style="color:var(--muted);font-size:11px;"><%= depAirport.length()>25?depAirport.substring(0,25)+"...":depAirport %></div>
          </div>
          <div style="text-align:center;">
            <div style="color:var(--muted);font-size:22px;">✈</div>
            <div style="color:var(--muted);font-size:12px;"><%= dur %></div>
          </div>
          <div style="text-align:right;">
            <div style="font-size:24px;font-weight:700;"><%= destination %></div>
            <div style="color:var(--gold);font-size:20px;font-weight:600;"><%= arr %></div>
            <div style="color:var(--muted);font-size:11px;"><%= arrAirport.length()>25?arrAirport.substring(0,25)+"...":arrAirport %></div>
          </div>
        </div>

        <div class="price"><%= priceDisp %> <small>per person</small></div>

        <form action="bookNow" method="post" style="margin-top:12px;">
          <input type="hidden" name="category"    value="Flight"/>
          <input type="hidden" name="title"       value="<%= itemName.replace("'","").replace("\"","") %>"/>
          <input type="hidden" name="provider"    value="MMT"/>
          <input type="hidden" name="price"       value="<%= price %>"/>
          <input type="hidden" name="travelDate"  value="<%= date %>"/>
          <input type="hidden" name="detailsJson" value='{"airline":"<%= airline.replace("\"","") %>","flightNo":"<%= flightNo %>","from":"<%= origin %>","to":"<%= destination %>","departure":"<%= dep %>","arrival":"<%= arr %>","duration":"<%= dur %>","stops":"<%= stops %>","price":"<%= price %>"}' />
          <button class="btn btn-primary btn-full btn-sm" type="submit">Book Now</button>
        </form>
      </div>
    <% } %>
    </div>
    <% } %>

    <!-- Return leg for roundtrip -->
    <% if ("roundtrip".equals(tripType) && returnFlights != null) { %>
      <h3 style="font-family:'Cormorant Garamond',serif;font-size:22px;color:var(--gold);margin-bottom:16px;">↙ Return · <%= destination %> → <%= origin %></h3>
      <% if (returnFlights.isEmpty()) { %>
        <div class="empty-state card"><h3>No return flights found</h3><p>Try a different return date.</p></div>
      <% } else { %>
      <div class="results-grid">
      <% for (Map<String,String> f : returnFlights) {
           String airline  = f.getOrDefault("airline","Airline");
           String dep      = f.getOrDefault("departure","—");
           String arr      = f.getOrDefault("arrival","—");
           String dur      = f.getOrDefault("duration","");
           String stops    = f.getOrDefault("stops","");
           String price    = f.getOrDefault("price","");
           String logo     = f.getOrDefault("airlineLogo","");
           String priceD   = price.isEmpty() ? "—" : "₹ " + price;
           String iName    = airline + " ("+destination+"→"+origin+")";
      %>
        <div class="result-card">
          <span class="badge badge-flight">Return</span>
          <div style="display:flex;align-items:center;gap:10px;margin-top:10px;">
            <% if (!logo.isEmpty()) { %><img src="<%= logo %>" alt="" style="width:28px;height:28px;object-fit:contain;" onerror="this.style.display='none'"/><% } %>
            <div class="airline"><%= airline %></div>
          </div>
          <div style="display:grid;grid-template-columns:1fr auto 1fr;gap:8px;align-items:center;background:var(--bg3);border-radius:8px;padding:12px;margin:12px 0;">
            <div><div style="font-size:22px;font-weight:700;"><%= destination %></div><div style="color:var(--gold);font-size:18px;font-weight:600;"><%= dep %></div></div>
            <div style="text-align:center;"><div style="color:var(--muted);font-size:20px;">✈</div><div style="color:var(--muted);font-size:12px;"><%= dur %></div></div>
            <div style="text-align:right;"><div style="font-size:22px;font-weight:700;"><%= origin %></div><div style="color:var(--gold);font-size:18px;font-weight:600;"><%= arr %></div></div>
          </div>
          <div class="price"><%= priceD %></div>
          <form action="bookNow" method="post" style="margin-top:12px;">
            <input type="hidden" name="category"    value="Flight"/>
            <input type="hidden" name="title"       value="<%= iName.replace("'","").replace("\"","") %>"/>
            <input type="hidden" name="provider"    value="MMT"/>
            <input type="hidden" name="price"       value="<%= price %>"/>
            <input type="hidden" name="travelDate"  value="<%= returnDate %>"/>
            <input type="hidden" name="detailsJson" value='{"airline":"<%= airline.replace("\"","") %>","from":"<%= destination %>","to":"<%= origin %>","price":"<%= price %>"}' />
            <button class="btn btn-primary btn-full btn-sm" type="submit">Book Now</button>
          </form>
        </div>
      <% } %>
      </div>
      <% } %>
    <% } %>
  <% } %>
</div>
<script>
function toggleReturn(){
  document.getElementById('retGroup').style.display =
    document.getElementById('tripSel').value==='roundtrip'?'':'none';
}
</script>
</body>
</html>
