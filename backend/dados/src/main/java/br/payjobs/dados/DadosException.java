package br.payjobs.dados;

/** Falha técnica no acesso ao banco (SQLException encapsulada). */
public class DadosException extends RuntimeException {
    private static final long serialVersionUID = 1L;

    public DadosException(String mensagem, Throwable causa) {
        super(mensagem, causa);
    }
}
