package edu.isj.bookmycar.model;

import java.math.BigDecimal;
import java.util.Objects;

/** Shared state and behavior for rentable fleet vehicles. */
public abstract class Vehicle {
    private final String id;
    private final String registrationNumber;
    private final String make;
    private final String model;
    private final int year;
    private final BigDecimal dailyRate;
    private VehicleStatus status;

    protected Vehicle(String id, String registrationNumber, String make, String model,
                      int year, BigDecimal dailyRate, VehicleStatus status) {
        this.id = requireText(id, "id");
        this.registrationNumber = requireText(registrationNumber, "registrationNumber");
        this.make = requireText(make, "make");
        this.model = requireText(model, "model");
        if (year < 1886) {
            throw new IllegalArgumentException("Vehicle year must be 1886 or later");
        }
        this.year = year;
        this.dailyRate = Objects.requireNonNull(dailyRate, "dailyRate");
        if (dailyRate.signum() < 0) {
            throw new IllegalArgumentException("Daily rate cannot be negative");
        }
        this.status = Objects.requireNonNull(status, "status");
    }

    private static String requireText(String value, String fieldName) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(fieldName + " cannot be blank");
        }
        return value.trim();
    }

    public abstract VehicleCategory getCategory();

    public String getId() { return id; }
    public String getRegistrationNumber() { return registrationNumber; }
    public String getMake() { return make; }
    public String getModel() { return model; }
    public int getYear() { return year; }
    public BigDecimal getDailyRate() { return dailyRate; }
    public VehicleStatus getStatus() { return status; }

    public void changeStatus(VehicleStatus status) {
        this.status = Objects.requireNonNull(status, "status");
    }
}
