package edu.isj.bookmycar.dao;

import java.util.List;
import java.util.Optional;

/** Generic persistence contract; concrete JDBC methods depend on the agreed SQL schema. */
public interface Repository<T, ID> {
    Optional<T> findById(ID id);
    List<T> findAll();
    T save(T entity);
    void deleteById(ID id);
}
