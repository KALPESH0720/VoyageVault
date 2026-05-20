package com.travel.util;

public class APIConfig {

    // ── ScrapeBadger ─────────────────────────────────────────────
    // Docs: https://docs.scrapebadger.com
    // Auth: Header  x-api-key: YOUR_KEY
    // Base: https://scrapebadger.com/v1

    public static final String BASE_URL = "https://scrapebadger.com/v1";
    public static final String API_KEY  = "your scrapebadger api key";

    // Flight endpoint: GET /v1/google/flights/search
    // Required params: departure_id (IATA), arrival_id (IATA), outbound_date (YYYY-MM-DD)
    // Optional:        return_date, trip_type (one_way|round_trip), adults, travel_class, currency, gl, hl
    public static final String FLIGHT_ENDPOINT = "/google/flights/search";

    // Hotel endpoint: GET /v1/google/hotels/search
    // Required params: q (city/location name), check_in (YYYY-MM-DD), check_out (YYYY-MM-DD)
    // Optional:        adults, currency, gl, hl, hotel_class, min_price, max_price, sort_by
    public static final String HOTEL_ENDPOINT  = "/google/hotels/search";
}
