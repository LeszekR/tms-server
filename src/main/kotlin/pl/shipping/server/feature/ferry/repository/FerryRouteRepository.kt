package pl.shipping.server.feature.ferry.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.ferry.model.FerryRoute

interface FerryRouteRepository: JpaRepository<FerryRoute, Short> {
}