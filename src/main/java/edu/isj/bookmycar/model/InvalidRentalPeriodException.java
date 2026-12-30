package edu.isj.bookmycar.model;

public final class InvalidRentalPeriodException extends DomainException {
    private static final long serialVersionUID = 1L;

    public InvalidRentalPeriodException(String message) {
        super(message);
    }
}
