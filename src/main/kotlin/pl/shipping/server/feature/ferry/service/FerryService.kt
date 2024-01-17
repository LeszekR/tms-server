package pl.shipping.server.feature.ferry.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.ferry.exception.FerryException
import pl.shipping.server.feature.ferry.model.FerryRoute
import pl.shipping.server.feature.ferry.repository.FerryRouteRepository

@Service
class FerryService(private val ferryRouteRepository: FerryRouteRepository) {

    fun getList(): List<FerryRoute> {
        return ferryRouteRepository.findAll()
    }

    fun upsert(ferryRoute: FerryRoute): FerryRoute {
        return ferryRouteRepository.save(ferryRoute)
    }

    fun deactivate(id: Short) {
        ferryRouteRepository.findById(id).map {
            val deactivated = it.copy(deleted = true)
            ferryRouteRepository.save(deactivated)
        }.orElseThrow { FerryException("Trasa promowa o id $id nie istnieje")}
    }
}