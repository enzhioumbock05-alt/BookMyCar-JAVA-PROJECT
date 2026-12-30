package edu.isj.bookmycar.model;

import java.math.BigDecimal;

/** Passenger vehicle example; field names are provisional pending UML review. */
public final class Car extends Vehicle {
    private final int seatCount;

    public Car(String id, String registrationNumber, String make, String model,
               int year, BigDecimal dailyRate, VehicleStatus status, int seatCount) {
        super(id, registrationNumber, make, model, year, dailyRate, status);
        if (seatCount < 1) {
            throw new IllegalArgumentException("Seat count must be positive");
        }
        this.seatCount = seatCount;
    }

    @Override
    public VehicleCategory getCategory() {
        return VehicleCategory.CAR;
    }

    public int getSeatCount() {
        return seatCount;
    }
}
