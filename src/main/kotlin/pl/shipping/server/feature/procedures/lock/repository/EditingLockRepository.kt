package pl.shipping.server.feature.procedures.lock.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.procedures.lock.model.EditingLock
import java.time.LocalDateTime

interface EditingLockRepository : JpaRepository<EditingLock, Int> {

    fun findByTableNameAndEntityId(table: String, entityId: Int): EditingLock?

    fun findByUserName(userName: String): List<EditingLock>

    fun deleteByLockEndBefore(deadline: LocalDateTime)

    fun deleteByUserName(userName: String)

}