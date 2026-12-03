package br.payjobs.dados;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Abre conexões JDBC com o MySQL. Configuração por variáveis de ambiente:
 * DB_USER e DB_PASSWORD; opcionais DB_HOST, DB_PORT, DB_NAME, DB_SSL_MODE ou DB_URL (URL JDBC completa).
 */
public final class Conexao {

    private Conexao() {
    }

    public static Connection abrir() throws SQLException {
        String url = env("DB_URL", "");
        if (url.isEmpty()) {
            url = "jdbc:mysql://" + env("DB_HOST", "localhost") + ":" + env("DB_PORT", "3306")
                    + "/" + env("DB_NAME", "payjobs_bd")
                    + "?useUnicode=true&characterEncoding=UTF-8&sslMode=" + env("DB_SSL_MODE", "PREFERRED");
        }
        return DriverManager.getConnection(url, env("DB_USER", "root"), env("DB_PASSWORD", ""));
    }

    private static String env(String chave, String padrao) {
        String valor = System.getenv(chave);
        return valor == null || valor.isBlank() ? padrao : valor;
    }
}
