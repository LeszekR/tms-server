package pl.shipping.server.feature.procedures.lock.service

import jakarta.transaction.Transactional
import org.springframework.scheduling.annotation.Scheduled
import org.springframework.stereotype.Service
import pl.shipping.server.config.security.service.AuthenticationService
import pl.shipping.server.feature.procedures.lock.dto.EditingLockRequestDto
import pl.shipping.server.feature.procedures.lock.dto.EditingLockResponseDto
import pl.shipping.server.feature.procedures.lock.exception.EditingLockException
import pl.shipping.server.feature.procedures.lock.model.EditingLock
import pl.shipping.server.feature.procedures.lock.repository.EditingLockRepository
import java.time.LocalDateTime

@Service
class EditingLockService(private val repository: EditingLockRepository) {

    companion object {
        const val DEFAULT_LOCK_TIME = 2L //todo  temporary low for testing
    }

    @Transactional
    fun setLock(request: EditingLockRequestDto): EditingLockResponseDto {
        val userName = AuthenticationService.getAuthDetails().credentials as String
        val lockStart = LocalDateTime.now()

        val existingLocks = fetchActiveLocks(request, lockStart)
        checkIfAlreadyLockedByOthers(existingLocks.values, userName)

        val lockEnd = lockStart.plusMinutes(DEFAULT_LOCK_TIME)

        request.lockData.forEach {
            val updatedOrNew = existingLocks[it.key]
                ?.copy(lockEnd = lockEnd)
                ?: EditingLock(tableName = it.key, entityId = it.value, userName = userName, lockStart = lockStart, lockEnd = lockEnd)
            repository.save(updatedOrNew)
        }
        return EditingLockResponseDto(lockEnd)
    }

    private fun fetchActiveLocks(request: EditingLockRequestDto, plannedLockStart: LocalDateTime): Map<String, EditingLock> {
        return request.lockData.entries
            .mapNotNull { repository.findByTableNameAndEntityId(it.key, it.value) }
            .filter { removeOutDated(it, plannedLockStart) }
            .associateBy { it.tableName }
    }

    private fun removeOutDated(it: EditingLock, plannedLockStart: LocalDateTime): Boolean {
        if(it.lockEnd.isBefore(plannedLockStart)) {
            repository.delete(it)
            return false
        }
        return true
    }

    private fun checkIfAlreadyLockedByOthers(existingLocks: Collection<EditingLock>, userName: String) {
        val lockedByOthers = existingLocks.stream().anyMatch { it.userName != userName }

        if (lockedByOthers) {
            val lockingUsers = existingLocks.joinToString { it.userName }
            throw EditingLockException("Nie można teraz edytować wybranych wierszy. Edycja zablokowana przez: $lockingUsers")
        }
    }

    @Scheduled(cron = "0 0 1 * * ?")
    @Transactional
    fun cleanupOutdatedLocks() {
        repository.deleteByLockEndBefore(LocalDateTime.now())
    }

    @Transactional
    fun releaseLock() {
        val userName = AuthenticationService.getAuthDetails().credentials as String
        repository.deleteByUserName(userName)
    }
}
