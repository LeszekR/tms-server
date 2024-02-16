package pl.shipping.server.feature.procedures.lock.dto

import java.time.LocalDateTime

data class EditingLockResponseDto(val lockEnd: LocalDateTime)