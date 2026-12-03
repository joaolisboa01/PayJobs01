package br.payjobs.api;

import br.payjobs.dados.ApoioDao;
import br.payjobs.dados.Modelos.Opcao;
import br.payjobs.dados.SolicitacaoDao;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/** Listas usadas para preencher os campos de seleção da tela. */
@RestController
@RequestMapping("/api")
public class ApoioController {

    private final ApoioDao dao = new ApoioDao();

    @GetMapping("/clientes")
    public List<Opcao> clientes() {
        return dao.listarClientes();
    }

    @GetMapping("/categorias")
    public List<Opcao> categorias() {
        return dao.listarCategorias();
    }

    @GetMapping("/estados")
    public List<String> estados() {
        return SolicitacaoDao.ESTADOS;
    }
}
