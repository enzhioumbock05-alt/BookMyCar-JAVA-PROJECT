package edu.isj.bookmycar.model;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.Objects;

/** A rental interval with inclusive pickup and exclusive return dates. */
public record RentalPeriod(LocalDate startDate, LocalDate endDate) {
    public RentalPeriod {
        Objects.requireNonNull(startDate, "startDate");
        Objects.requireNonNull(endDate, "endDate");
        if (!endDate.isAfter(startDate)) {
            throw new InvalidRentalPeriodException("Return date must be after pickup date");
        }
    }

    public long numberOfDays() {
        return ChronoUnit.DAYS.between(startDate, endDate);
    }

    /** Intervals that meet exactly at a return/pickup date do not overlap. */
    public boolean overlaps(RentalPeriod other) {
        Objects.requireNonNull(other, "other");
        return startDate.isBefore(other.endDate) && other.startDate.isBefore(endDate);
    }
}
