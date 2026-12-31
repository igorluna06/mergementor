package io.github.igorluna06.mergementor.account.api;

import io.github.igorluna06.mergementor.account.application.AccountRegistrationService;
import io.github.igorluna06.mergementor.account.domain.Account;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/accounts")
public class AccountController {

    private final AccountRegistrationService accountRegistrationService;

    public AccountController(AccountRegistrationService accountRegistrationService) {
        this.accountRegistrationService = accountRegistrationService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AccountResponse registerLearner(
            @Valid @RequestBody RegisterAccountRequest request
    ) {
         return AccountResponse.from(accountRegistrationService.registerLearner(request.displayName(), request.email(),
                 request.password()));
    }
}
