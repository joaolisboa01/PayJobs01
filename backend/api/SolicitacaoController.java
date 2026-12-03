package br.payjobs.api;

import br.payjobs.dados.Modelos.SolicitacaoForm;
import br.payjobs.dados.Modelos.SolicitacaoView;
import br.payjobs.dados.SolicitacaoDao;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/** CRUD de solicitações: cada método só repassa a chamada ao DAO em JDBC puro. */
@RestController
@RequestMapping("/api/solicitacoes")
public class SolicitacaoController {

    private final SolicitacaoDao dao = new SolicitacaoDao();

    @GetMapping
    public List<SolicitacaoView> listar(@RequestParam(required = false) Integer idCliente) {
        return dao.listar(idCliente);
    }

    @GetMapping("/{id}")
    public SolicitacaoView buscar(@PathVariable int id) {
        return dao.buscar(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SolicitacaoView criar(@RequestBody SolicitacaoForm form) {
        return dao.inserir(form);
    }

    @PutMapping("/{id}")
    public SolicitacaoView atualizar(@PathVariable int id, @RequestBody SolicitacaoForm form) {
        return dao.atualizar(id, form);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> excluir(@PathVariable int id) {
        dao.excluir(id);
        return ResponseEntity.noContent().build();
    }
}
