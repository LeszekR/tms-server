package pl.shipping.server.feature.location.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.location.model.Country

interface CountryRepository: JpaRepository<Country, String> {
}