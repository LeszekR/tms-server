package pl.shipping.server.feature.assorted

import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.stereotype.Repository

@Repository
interface SupplierRepository : JpaRepository<Supplier, Int> {
    // Define any custom query methods here
}
