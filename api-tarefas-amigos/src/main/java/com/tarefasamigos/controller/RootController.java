package com.tarefasamigos.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.servlet.view.RedirectView;

/**
 * A raiz {@code /} não tinha mapeamento (404 no navegador). Redireciona para o Swagger.
 */
@Controller
public class RootController {

    @GetMapping("/")
    public RedirectView raiz() {
        return new RedirectView("/swagger-ui.html");
    }
}
