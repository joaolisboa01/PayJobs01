package br.payjobs.dados;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Objetos simples (records) que trafegam entre banco, API e tela. Não são entidades JPA.
 * Os nomes dos campos são exatamente os que o JavaScript da tela (frontend/app.js) lê e envia.
 */
public final class Modelos {

    private Modelos() {
    }

    /** Item de lista de seleção (cliente ou categoria). */
    public record Opcao(int id, String nome) {
    }

    /** Linha da listagem de solicitações, com os nomes vindos dos JOINs. */
    public record SolicitacaoView(int idSolicitacao, int idCliente, String clienteNome,
                                  int idCategoria, String categoriaNome,
                                  LocalDateTime dataHora, String estadoSolicitacao) {
    }

    /** Dados enviados pela tela para criar ou alterar uma solicitação. */
    public record SolicitacaoForm(Integer idCliente, Integer idCategoria,
                                  LocalDateTime dataHora, String estadoSolicitacao) {
    }

    public record PrestadorMedia(int idPrestador, String nome, double mediaNotas, int totalAvaliacoes) {
    }

    /** Resultado da consulta, junto com o SQL executado (exibido na tela). */
    public record ConsultaResultado(String sql, double mediaMinima, List<PrestadorMedia> linhas) {
    }
}
