package pl.shipping.server.feature.vat.api

import org.springframework.stereotype.Service

@Service
class VatApi {

    fun checkVatId(vatId: String): Boolean {
        return true //todo #16 implement
    }
}
