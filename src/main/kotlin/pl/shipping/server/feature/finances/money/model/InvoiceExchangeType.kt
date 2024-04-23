package pl.shipping.server.feature.finances.money.model

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table

@Entity
@Table(name = "enm_typ_wal_faktury")
class InvoiceExchangeType(
    @Id
    @Column(name = "nazwa")
    val name: String
)