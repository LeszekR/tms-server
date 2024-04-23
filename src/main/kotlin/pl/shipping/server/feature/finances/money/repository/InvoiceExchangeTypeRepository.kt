package pl.shipping.server.feature.finances.money.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.finances.money.model.InvoiceExchangeType

interface InvoiceExchangeTypeRepository: JpaRepository<InvoiceExchangeType, String>