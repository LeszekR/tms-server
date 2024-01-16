package pl.shipping.server.feature.assorted

import org.springframework.data.jpa.repository.JpaRepository

interface AdrRepository : JpaRepository<Adr, Int> {
    // Define any custom query methods here
}