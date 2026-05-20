package com.travel.servlet;

import com.travel.util.APIConfig;
import com.travel.util.HttpUtil;
import com.travel.util.JsonParser;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.*;
@WebServlet("/searchFlights")
public class FlightSearchServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String origin      = req.getParameter("origin");
        String destination = req.getParameter("destination");
        String date        = req.getParameter("date");
        String tripType    = req.getParameter("tripType");
        String returnDate  = req.getParameter("returnDate");
        String adults      = req.getParameter("adults");
        String travelClass = req.getParameter("travelClass");
        String stops       = req.getParameter("stops");

        if (origin == null || destination == null || date == null
                || origin.trim().isEmpty() || destination.trim().isEmpty() || date.trim().isEmpty()) {
            req.setAttribute("error", "Please fill Origin, Destination and Date.");
            req.getRequestDispatcher("/flights.jsp").forward(req, resp);
            return;
        }

        if (adults      == null || adults.isEmpty())      adults      = "1";
        if (travelClass == null || travelClass.isEmpty()) travelClass = "economy";
        if (stops       == null || stops.isEmpty())       stops       = "any";

        boolean isRoundTrip = "roundtrip".equals(tripType)
                && returnDate != null && !returnDate.trim().isEmpty();

        StringBuilder url = new StringBuilder(APIConfig.BASE_URL)
                .append(APIConfig.FLIGHT_ENDPOINT)
                .append("?departure_id=").append(enc(origin.trim().toUpperCase()))
                .append("&arrival_id=").append(enc(destination.trim().toUpperCase()))
                .append("&outbound_date=").append(enc(date.trim()))
                .append("&trip_type=").append(isRoundTrip ? "round_trip" : "one_way")
                .append("&adults=").append(enc(adults))
                .append("&travel_class=").append(enc(travelClass))
                .append("&currency=INR")
                .append("&gl=in")
                .append("&hl=en")
                .append("&stops=").append(enc(stops));

        if (isRoundTrip) {
            url.append("&return_date=").append(enc(returnDate.trim()));
        }

        String json = HttpUtil.get(url.toString(), APIConfig.API_KEY);

        List<Map<String,String>> flights = parseFlights(
                json, origin.trim().toUpperCase(), destination.trim().toUpperCase(), date.trim());

        req.setAttribute("flights",     flights);
        req.setAttribute("rawJson",     json.length() > 1000 ? json.substring(0,1000)+"..." : json);
        req.setAttribute("origin",      origin.trim().toUpperCase());
        req.setAttribute("destination", destination.trim().toUpperCase());
        req.setAttribute("date",        date.trim());
        req.setAttribute("returnDate",  returnDate != null ? returnDate.trim() : "");
        req.setAttribute("tripType",    tripType);
        req.setAttribute("adults",      adults);
        req.setAttribute("travelClass", travelClass);
        req.getRequestDispatcher("/flights.jsp").forward(req, resp);
    }

    private List<Map<String,String>> parseFlights(String json, String from, String to, String date) {
        List<Map<String,String>> results = new ArrayList<>();
        if (json == null || json.isEmpty()) return results;

        for (String arrayKey : new String[]{"best_flights", "other_flights"}) {
            String array = JsonParser.getArray(json, arrayKey);
            for (String itinerary : JsonParser.splitArray(array)) {
                if (results.size() >= 20) break;
                Map<String,String> f = parseItinerary(itinerary, from, to, date);
                if (f != null) results.add(f);
            }
        }
        return results;
    }

    private Map<String,String> parseItinerary(String itin, String from, String to, String date) {
        String legsArray = JsonParser.getArray(itin, "legs");
        List<String> legs = JsonParser.splitArray(legsArray);
        if (legs.isEmpty()) return null;

        String firstLeg = legs.get(0);
        String lastLeg  = legs.get(legs.size() - 1);

        String depAirport     = JsonParser.getString(firstLeg, "departure_airport");
        String depAirportName = JsonParser.getString(firstLeg, "departure_airport_name");
        String depTimeRaw     = JsonParser.getString(firstLeg, "departure_time");

        String arrAirport     = JsonParser.getString(lastLeg,  "arrival_airport");
        String arrAirportName = JsonParser.getString(lastLeg,  "arrival_airport_name");
        String arrTimeRaw     = JsonParser.getString(lastLeg,  "arrival_time");

        // Airline from first leg
        String airline     = JsonParser.getString(firstLeg, "airline");
        String flightNo    = JsonParser.getString(firstLeg, "flight_number");
        String airplane    = JsonParser.getString(firstLeg, "aircraft");
        String airlineLogo = JsonParser.getString(firstLeg, "airline_logo");

        // Duration: "total_duration_minutes" at itinerary level
        // Falls back to summing "duration_minutes" across legs
        String totalDurStr = JsonParser.getNumber(itin, "total_duration_minutes");
        if (totalDurStr.isEmpty()) {

            int total = 0;
            for (String leg : legs) {
                String d = JsonParser.getNumber(leg, "duration_minutes");
                if (!d.isEmpty()) try { total += (int)Double.parseDouble(d); } catch (Exception ignored) {}
            }
            totalDurStr = total > 0 ? String.valueOf(total) : "";
        }

        String durDisplay = "";
        if (!totalDurStr.isEmpty()) {
            try {
                int mins = (int) Double.parseDouble(totalDurStr);
                durDisplay = (mins / 60) + "h " + (mins % 60) + "m";
            } catch (Exception e) { durDisplay = totalDurStr + " min"; }
        }

        String price    = JsonParser.getNumber(itin, "price");
        String currency = JsonParser.getString(itin, "currency");
        if (currency.isEmpty()) currency = "INR";
        String layoversArr = JsonParser.getArray(itin, "layovers");
        int stopCount = JsonParser.splitArray(layoversArr).size();
        // Also count by legs — if more than 1 leg, there are stops
        if (stopCount == 0 && legs.size() > 1) stopCount = legs.size() - 1;
        String stopsDisplay = stopCount == 0 ? "Non-stop"
                : stopCount == 1 ? "1 stop" : stopCount + " stops";

        String dep = cleanIsoTime(depTimeRaw);
        String arr = cleanIsoTime(arrTimeRaw);
        if (depAirport.isEmpty()) depAirport = from;
        if (arrAirport.isEmpty()) arrAirport = to;
        if (depAirportName.isEmpty()) depAirportName = depAirport;
        if (arrAirportName.isEmpty()) arrAirportName = arrAirport;

        Map<String,String> f = new LinkedHashMap<>();
        f.put("airline",     airline.isEmpty() ? "Airline" : airline);
        f.put("flightNo",    flightNo);
        f.put("airplane",    airplane);
        f.put("airlineLogo", airlineLogo);
        f.put("departure",   dep);
        f.put("arrival",     arr);
        f.put("depAirport",  depAirportName);
        f.put("arrAirport",  arrAirportName);
        f.put("from",        depAirport);
        f.put("to",          arrAirport);
        f.put("duration",    durDisplay);
        f.put("stops",       stopsDisplay);
        f.put("price",       price);
        f.put("currency",    currency);
        f.put("date",        date);
        return f;
    }

    private String cleanIsoTime(String raw) {
        if (raw == null || raw.isEmpty()) return "—";

        if (raw.contains("T")) raw = raw.substring(raw.indexOf('T') + 1);
        if (raw.contains(" ")) raw = raw.substring(raw.lastIndexOf(' ') + 1);
        return raw.length() >= 5 ? raw.substring(0, 5) : raw;
    }

    private String enc(String s) {
        try { return URLEncoder.encode(s, "UTF-8"); } catch (Exception e) { return s; }
    }
}