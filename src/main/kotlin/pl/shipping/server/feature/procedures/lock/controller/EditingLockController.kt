package pl.shipping.server.feature.procedures.lock.controller

import lombok.RequiredArgsConstructor
import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.procedures.lock.dto.EditingLockRequestDto
import pl.shipping.server.feature.procedures.lock.dto.EditingLockResponseDto
import pl.shipping.server.feature.procedures.lock.service.EditingLockService

@RestController
@RequestMapping("locks")
@RequiredArgsConstructor
class EditingLockController(private val service: EditingLockService) {

    @PostMapping
    fun setLock(@RequestBody request: EditingLockRequestDto) : EditingLockResponseDto {
       return service.setLock(request);
    }

    @DeleteMapping
    fun releaseLock() {
        return service.releaseLock();
    }
}
