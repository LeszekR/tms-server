package pl.shipping.server.config.security.model

const val ROLE_OWNER = "szef"
const val ROLE_ASSISTANT = "asystent"
const val ROLE_MANAGER = "kier_sped"
const val ROLE_ACCOUNTANT = "ksiegowa"
const val ROLE_INVOICER = "fakturzysta"
const val ROLE_FORWARDER = "spedytor"
const val ROLE_EMPLOYEE_ASSISTANT = "asyst_sped"

enum class UserRole(val value: String) {
    szef(ROLE_OWNER),
    asystent(ROLE_ASSISTANT),
    kier_sped(ROLE_MANAGER),
    ksiegowa(ROLE_ACCOUNTANT),
    fakturzysta(ROLE_INVOICER),
    spedytor(ROLE_FORWARDER),
    asyst_sped(ROLE_EMPLOYEE_ASSISTANT),
    ;
}