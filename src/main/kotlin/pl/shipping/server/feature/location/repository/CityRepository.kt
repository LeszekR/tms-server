package pl.shipping.server.feature.location.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.location.model.City

interface CityRepository: JpaRepository<City, Int> {
    fun findByName(name: String): City?
}