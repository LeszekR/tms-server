package pl.shipping.server.feature.user.carrier.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.carrier.model.Carrier

interface CarrierRepository : JpaRepository<Carrier, Int>