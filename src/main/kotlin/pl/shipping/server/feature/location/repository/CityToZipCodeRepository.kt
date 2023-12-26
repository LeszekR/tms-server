package pl.shipping.server.feature.location.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.location.model.CityToZipCode

interface CityToZipCodeRepository: JpaRepository<CityToZipCode, Int>