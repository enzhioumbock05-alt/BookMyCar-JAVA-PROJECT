package edu.isj.bookmycar.model;

import java.math.BigDecimal;
import java.util.Objects;

/** Basic quote: daily rate multiplied by the number of rental days. */
public final class DailyPricingStrategy implements PricingStrategy {
    @Override
    public BigDecimal calculateTotal(Vehicle vehicle, RentalPeriod period) {
        Objects.requireNonNull(vehicle, "vehicle");
        Objects.requireNonNull(period, "period");
        return vehicle.getDailyRate().multiply(BigDecimal.valueOf(period.numberOfDays()));
    }
}
