package pl.shipping.server.feature.location.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.location.model.ZipCode

interface ZipCodeRepository: JpaRepository<ZipCode, Int>