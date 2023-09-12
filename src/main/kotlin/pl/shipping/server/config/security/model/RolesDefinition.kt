package pl.shipping.server.config.security.model

const val ROLE_OWNER = "szef"
const val ROLE_ASSISTANT = "assystent"
const val ROLE_MANAGER = "kier_sped"
const val ROLE_ACCOUNTANT = "ksiegowa"
const val ROLE_INVOICER = "fakturzysta"
const val ROLE_EMPLOYEE = "spedytor"
const val ROLE_EMPLOYEE_ASSISTANT = "asysy_sped"

enum class RolesDefinition(val value: String) {
    Owner(ROLE_OWNER),
    Assistant(ROLE_ASSISTANT),
    Manager(ROLE_MANAGER),
    Accountant(ROLE_ACCOUNTANT),
    Invoicer(ROLE_INVOICER),
    Employee(ROLE_EMPLOYEE),
    AssistantEmployee(ROLE_EMPLOYEE_ASSISTANT),
    ;
}