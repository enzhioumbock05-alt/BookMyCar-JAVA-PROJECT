package edu.isj.bookmycar.model;

import java.math.BigDecimal;

/** Calculates a rental quote without coupling the model to persistence. */
public interface PricingStrategy {
    BigDecimal calculateTotal(Vehicle vehicle, RentalPeriod period);
}
