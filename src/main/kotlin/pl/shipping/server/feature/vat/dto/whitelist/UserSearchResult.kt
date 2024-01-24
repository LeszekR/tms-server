package pl.shipping.server.feature.vat.dto.whitelist

class UserSearchResult(
    val identifier: String,
    val subjects: List<Subject>? = null,
    val error: SearchError? = null,
) {

    fun isCorrect(): Boolean {
        return error == null
    }

    fun isIncorrect(): Boolean {
        return !isCorrect()
    }
}