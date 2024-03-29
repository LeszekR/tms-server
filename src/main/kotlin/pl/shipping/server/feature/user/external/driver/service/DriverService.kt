package pl.shipping.server.feature.user.external.driver.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.external.driver.exception.DriverException
import pl.shipping.server.feature.user.external.driver.model.Driver
import pl.shipping.server.feature.user.external.driver.repository.DriverRepository

@Service
class DriverService(private val driverRepository: DriverRepository) {
    fun getList(activeOnly: Boolean): List<Driver> {
        return if (activeOnly) driverRepository.findByDeletedOrderByLastName(false)
        else driverRepository.findAll()
    }

    fun upsert(driver: Driver): Driver {
        checkIfDataIsUnique(driver)
        return driverRepository.save(driver)
    }

    /**
     * TODO complete validation
     * Tylko z tablicą "kierowca" wiąże się jeden dość złożony mechanizm.
     * W chwili dodawania kierowcy, edycji jego nr dokumentów, program sprawdza, czy kierowca z takim imieniem i nazwiskiem lub prawem jazdy,
     * lub dowodem osobistym, lub paszportem nie występuje już w bazie.
     * Jeśli występuje tu uruchamia się osobna procedura zabezpieczająca przed dublowaniem kierowców w bazie.
     *  Ale dla celów twojego priorytetu możesz napisać czysty CRUD, a później dodamy tę maszynkę.
     * (Swoją drogą nie jestem pewien czy zabezpieczenie przed duplikowaniem kierowców,
     * a także ustawianie id maila RODO i w ogóle sam mail RODO są opisane w specyfikacji.
     *  Właśnie mi to uświadomiło, że może być trochę mechanizmów zrealizowanych w VBA, które przeoczyłem tworząc specyfikację)
     * */
    private fun checkIfDataIsUnique(driver: Driver) {
        val count = driver.id
            ?.let { driverRepository.countByDrivingLicenceAndDocumentAndIdNot(driver.drivingLicence, driver.document, it) }
            ?: driverRepository.countByDrivingLicenceAndDocument(driver.drivingLicence, driver.document)
        if (count > 0) throw DriverException("Kierowca z takim zestawem dokumentów już istnieje w bazie")
    }

    fun deactivate(id: Int) {
        driverRepository.findById(id)
            .map { driverRepository.save(it.copy(deleted = true)) }
            .orElseThrow { DriverException("Kierowca o id $id nie istnieje") }
    }
}