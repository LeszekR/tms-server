package pl.shipping.server.config.exception.throwables

open class ServerException : RuntimeException {
    constructor(message: String) : super(message)
    constructor(message: String, err: Throwable?) : super(message, err)
}