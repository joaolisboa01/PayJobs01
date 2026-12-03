package br.payjobs.dados;

/** Erro causado pelo usuário: dado inválido, registro inexistente ou conflito de integridade. */
public class RegraNegocioException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    public enum Tipo { INVALIDO, NAO_ENCONTRADO, CONFLITO }

    private final Tipo tipo;

    public RegraNegocioException(Tipo tipo, String mensagem) {
        super(mensagem);
        this.tipo = tipo;
    }

    public Tipo getTipo() {
        return tipo;
    }
}
