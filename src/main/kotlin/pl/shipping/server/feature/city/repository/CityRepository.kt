package pl.shipping.server.feature.city.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.city.model.City

interface CityRepository: JpaRepository<City, Int> {
    fun findByName(name: String): City?
}