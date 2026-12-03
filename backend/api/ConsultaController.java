package br.payjobs.api;

import br.payjobs.dados.ConsultaDao;
import br.payjobs.dados.Modelos.ConsultaResultado;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Formulário de consulta (disciplina de BD). */
@RestController
@RequestMapping("/api/consultas")
public class ConsultaController {

    private final ConsultaDao dao = new ConsultaDao();

    @GetMapping("/prestadores-bem-avaliados")
    public ConsultaResultado prestadoresBemAvaliados(@RequestParam(defaultValue = "3.5") double mediaMinima) {
        return dao.prestadoresBemAvaliados(mediaMinima);
    }
}
