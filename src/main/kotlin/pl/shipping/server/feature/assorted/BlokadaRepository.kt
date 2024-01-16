package pl.shipping.server.feature.assorted

import org.springframework.data.jpa.repository.JpaRepository

interface BlokadaRepository : JpaRepository<Blokada, BlokadaKey> {
}
