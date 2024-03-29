package pl.shipping.server.feature.user.external.driver.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.external.driver.model.Driver

interface DriverRepository: JpaRepository<Driver, Int> {
    fun findByDeleted(deleted: Boolean): List<Driver>
    fun findByDeletedOrderByLastName(deleted: Boolean): List<Driver>
    fun countByDrivingLicenceAndDocument(drivingLicence: String, document: String): Int
    fun countByDrivingLicenceAndDocumentAndIdNot(drivingLicence: String, document: String, id: Int): Int
}