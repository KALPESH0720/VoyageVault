package com.travel.model;

import java.math.BigDecimal;
import java.sql.Date;

public class TripBooking {
    private int id;
    private String username;
    private String provider;   // Agoda, MakeMyTrip, redBus
    private String category;   // Hotel, Flight, Bus
    private String itemName;
    private Date bookingDate;
    private BigDecimal price;
    private String status;

    public TripBooking() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getProvider() { return provider; }
    public void setProvider(String provider) { this.provider = provider; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public String getItemName() { return itemName; }
    public void setItemName(String itemName) { this.itemName = itemName; }
    public Date getBookingDate() { return bookingDate; }
    public void setBookingDate(Date bookingDate) { this.bookingDate = bookingDate; }
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
