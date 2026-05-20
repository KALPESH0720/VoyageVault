package com.travel.model;

import java.sql.Date;
import java.sql.Timestamp;

public class SavedTrip {
    private int id;
    private String username;
    private String category;   // Flight, Train, Bus, Hotel
    private String title;
    private String providerInfo;
    private String priceDisplay;
    private Date travelDate;
    private Timestamp createdAt;

    public SavedTrip() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getProviderInfo() { return providerInfo; }
    public void setProviderInfo(String providerInfo) { this.providerInfo = providerInfo; }
    public String getPriceDisplay() { return priceDisplay; }
    public void setPriceDisplay(String priceDisplay) { this.priceDisplay = priceDisplay; }
    public Date getTravelDate() { return travelDate; }
    public void setTravelDate(Date travelDate) { this.travelDate = travelDate; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
