package edu.isj.bookmycar.model;

import java.math.BigDecimal;

/** Commercial vehicle example; field names are provisional pending UML review. */
public final class Van extends Vehicle {
    private final int payloadCapacityKg;

    public Van(String id, String registrationNumber, String make, String model,
               int year, BigDecimal dailyRate, VehicleStatus status, int payloadCapacityKg) {
        super(id, registrationNumber, make, model, year, dailyRate, status);
        if (payloadCapacityKg < 1) {
            throw new IllegalArgumentException("Payload capacity must be positive");
        }
        this.payloadCapacityKg = payloadCapacityKg;
    }

    @Override
    public VehicleCategory getCategory() {
        return VehicleCategory.VAN;
    }

    public int getPayloadCapacityKg() {
        return payloadCapacityKg;
    }
}
