package io.github.igorluna06.mergementor.account.application;

public class EmailAlreadyRegisteredException extends RuntimeException {
    public EmailAlreadyRegisteredException() {
        super("Este e-mail já está cadastrado.");
    }
}
