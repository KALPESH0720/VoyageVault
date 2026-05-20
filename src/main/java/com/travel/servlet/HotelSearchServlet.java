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

/**
 * ScrapeBadger Google Hotels API
 *
 * GET https://scrapebadger.com/v1/google/hotels/search
 * Header: x-api-key: YOUR_KEY
 *
 * Required params:
 *   q         — location or hotel name (e.g. "Dubai", "Hotels in Paris")
 *   check_in  — YYYY-MM-DD
 *   check_out — YYYY-MM-DD
 *
 * Optional params:
 *   adults       — integer (default: 2)
 *   children     — integer (default: 0)
 *   currency     — USD, INR, EUR, GBP
 *   gl           — country code (us, in, gb, ae)
 *   hl           — language (en)
 *   sort_by      — relevance | lowest_price | highest_rating | most_reviewed
 *   min_price    — integer
 *   max_price    — integer
 *   rating       — 7 | 8 | 9 (guest rating filter)
 *   hotel_class  — star classes comma-separated e.g. "3,4,5"
 *
 * Response shape:
 * {
 *   "properties": [
 *     {
 *       "name": "Atlantis The Palm",
 *       "description": "...",
 *       "link": "https://...",
 *       "property_token": "...",
 *       "sponsored": false,
 *       "overall_rating": 4.5,
 *       "reviews": 8420,
 *       "location_rating": 4.0,
 *       "price": 450,
 *       "extracted_hotel_class": 5,
 *       "amenities": ["Pool", "Spa", "Free WiFi", ...],
 *       "images": [
 *         { "thumbnail": "https://...", "original_image": "https://..." }
 *       ],
 *       "nearby_places": [...],
 *       "check_in_time": "3:00 PM",
 *       "check_out_time": "12:00 PM",
 *       "essential_info": [...]
 *     }
 *   ],
 *   "pagination": { "next": "...", "current_from": 1, "current_to": 20 }
 * }
 */
@WebServlet("/searchHotels")
public class HotelSearchServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String city     = req.getParameter("city");
        String checkin  = req.getParameter("checkin");
        String checkout = req.getParameter("checkout");
        String rooms    = req.getParameter("rooms");
        String adults   = req.getParameter("adults");
        String currency = req.getParameter("currency");
        String minPrice = req.getParameter("minPrice");
        String maxPrice = req.getParameter("maxPrice");
        String stars    = req.getParameter("stars");    // "3,4,5"
        String sortBy   = req.getParameter("sortBy");

        if (city == null || city.trim().isEmpty()
                || checkin == null || checkin.trim().isEmpty()
                || checkout == null || checkout.trim().isEmpty()) {
            req.setAttribute("error", "Please fill city, check-in and check-out.");
            req.getRequestDispatcher("/hotels.jsp").forward(req, resp);
            return;
        }

        // Defaults
        if (adults   == null || adults.isEmpty())   adults   = "2";
        if (rooms    == null || rooms.isEmpty())    rooms    = "1";
        if (currency == null || currency.isEmpty()) currency = "USD";
        if (sortBy   == null || sortBy.isEmpty())   sortBy   = "relevance";

        // Build URL per ScrapeBadger docs
        StringBuilder url = new StringBuilder(APIConfig.BASE_URL)
                .append(APIConfig.HOTEL_ENDPOINT)
                .append("?q=").append(enc("Hotels in " + city.trim()))
                .append("&check_in=").append(enc(checkin.trim()))
                .append("&check_out=").append(enc(checkout.trim()))
                .append("&adults=").append(enc(adults))
                .append("&currency=").append(enc(currency.trim().toUpperCase()))
                .append("&gl=").append(getGl(currency))
                .append("&hl=en")
                .append("&sort_by=").append(enc(sortBy));

        if (minPrice != null && !minPrice.isEmpty()) url.append("&min_price=").append(enc(minPrice));
        if (maxPrice != null && !maxPrice.isEmpty()) url.append("&max_price=").append(enc(maxPrice));
        if (stars    != null && !stars.isEmpty())    url.append("&hotel_class=").append(enc(stars));

        String json = HttpUtil.get(url.toString(), APIConfig.API_KEY);

        // Parse properties array
        List<Map<String,String>> hotels = parseHotels(json, checkin.trim(), checkout.trim(), currency);

        req.setAttribute("hotels",     hotels);
        req.setAttribute("rawJson",    json.length() > 600 ? json.substring(0,600)+"..." : json);
        req.setAttribute("city",       city.trim());
        req.setAttribute("checkin",    checkin.trim());
        req.setAttribute("checkout",   checkout.trim());
        req.setAttribute("rooms",      rooms);
        req.setAttribute("adults",     adults);
        req.setAttribute("currency",   currency.trim().toUpperCase());
        req.getRequestDispatcher("/hotels.jsp").forward(req, resp);
    }

    /**
     * Parse the ScrapeBadger hotels response.
     * "properties" array → List<Map>
     */
    private List<Map<String,String>> parseHotels(String json, String checkin,
                                                  String checkout, String currency) {
        List<Map<String,String>> results = new ArrayList<>();
        if (json == null || json.isEmpty()) return results;

        String propsArray = JsonParser.getArray(json, "properties");
        List<String> props = JsonParser.splitArray(propsArray);

        for (String prop : props) {
            if (results.size() >= 20) break;

            String name        = JsonParser.getString(prop, "name");
            if (name.isEmpty()) continue;

            String description = JsonParser.getString(prop, "description");
            String rating      = JsonParser.getNumber(prop, "overall_rating");
            String reviews     = JsonParser.getNumber(prop, "reviews");
            String price       = JsonParser.getNumber(prop, "price");
            String hotelClass  = JsonParser.getNumber(prop, "extracted_hotel_class");
            String checkIn     = JsonParser.getString(prop, "check_in_time");
            String checkOut    = JsonParser.getString(prop, "check_out_time");
            String link        = JsonParser.getString(prop, "link");

            // Get thumbnail from first image
            String imagesArray = JsonParser.getArray(prop, "images");
            List<String> imageObjs = JsonParser.splitArray(imagesArray);
            String thumbnail = "";
            if (!imageObjs.isEmpty()) {
                thumbnail = JsonParser.getString(imageObjs.get(0), "thumbnail");
                if (thumbnail.isEmpty())
                    thumbnail = JsonParser.getString(imageObjs.get(0), "original_image");
            }

            // Get amenities (first 5)
            List<String> amenities = JsonParser.getAllStrings(
                    JsonParser.getArray(prop, "amenities"), "");
            // amenities in ScrapeBadger response are plain strings in array, not objects
            // so use a simple bracket extraction
            String amenitiesRaw = JsonParser.getArray(prop, "amenities");
            List<String> amenityList = extractStringArray(amenitiesRaw);

            // Build stars display
            String starsDisplay = "";
            try {
                int s = Integer.parseInt(hotelClass.isEmpty() ? "0" : hotelClass);
                for (int i = 0; i < s; i++) starsDisplay += "★";
            } catch (Exception ignored) {}

            Map<String,String> h = new LinkedHashMap<>();
            h.put("hotelName",   name);
            h.put("description", description.length() > 120 ? description.substring(0,120)+"..." : description);
            h.put("rating",      rating);
            h.put("reviews",     reviews);
            h.put("price",       price);
            h.put("hotelClass",  hotelClass);
            h.put("starsDisplay",starsDisplay);
            h.put("checkIn",     checkIn);
            h.put("checkOut",    checkOut);
            h.put("thumbnail",   thumbnail);
            h.put("link",        link);
            h.put("amenities",   String.join(", ", amenityList.size() > 5 ? amenityList.subList(0,5) : amenityList));
            h.put("currency",    currency);
            h.put("checkin",     checkin);
            h.put("checkout",    checkout);
            // Provider mapping: Agoda for 5-star, MMT for others
            h.put("provider",    "5".equals(hotelClass) ? "Agoda" : "MMT");
            results.add(h);
        }
        return results;
    }

    /** Extract plain string values from a JSON string array like ["WiFi","Pool","Spa"] */
    private List<String> extractStringArray(String arrayJson) {
        List<String> items = new ArrayList<>();
        if (arrayJson == null || arrayJson.equals("[]")) return items;
        java.util.regex.Matcher m = java.util.regex.Pattern
                .compile("\"([^\"]+)\"").matcher(arrayJson);
        while (m.find()) items.add(m.group(1));
        return items;
    }

    /** Map currency to gl (country) param */
    private String getGl(String currency) {
        if (currency == null) return "us";
        switch (currency.toUpperCase()) {
            case "INR": return "in";
            case "GBP": return "gb";
            case "EUR": return "de";
            case "AED": return "ae";
            default:    return "us";
        }
    }

    private String enc(String s) {
        try { return URLEncoder.encode(s, "UTF-8"); }
        catch (Exception e) { return s; }
    }
}
