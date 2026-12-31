package io.github.igorluna06.mergementor.account.api;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.nio.charset.StandardCharsets;

public record RegisterAccountRequest(

        @NotBlank(message = "Informe o nome de exibição.")
        @Size(max = 50, message = "O nome de exibição deve ter no máximo 50 caracteres.")
        String displayName,

        @NotBlank(message = "Informe o e-mail.")
        @Email(message = "Informe um e-mail válido.")
        @Size(max = 254, message = "O e-mail deve ter no máximo 254 caracteres.")
        String email,

        @NotBlank(message = "Informe a senha.")
        @Size(min = 8, message = "A senha deve ter pelo menos 8 caracteres.")
        String password
) {

    private static final int MAX_PASSWORD_BYTES = 72;

    @AssertTrue(message = "A senha é longa demais.")
    public boolean isPasswordWithinByteLimit() {
        return password == null
                || password.getBytes(StandardCharsets.UTF_8).length <= MAX_PASSWORD_BYTES;
    }

    @Override
    public String toString() {
        return "RegisterAccountRequest[dados omitidos]";
    }
}