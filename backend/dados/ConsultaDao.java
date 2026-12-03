package br.payjobs.dados;

import br.payjobs.dados.Modelos.ConsultaResultado;
import br.payjobs.dados.Modelos.PrestadorMedia;
import br.payjobs.dados.RegraNegocioException.Tipo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Consulta da disciplina de BD: "Listar prestadores com média de avaliação superior a 3.5".
 * O 3.5 virou parâmetro. A subconsulta é a consulta original; o JOIN só acrescenta o nome do prestador.
 */
public class ConsultaDao {

    private static final String SQL = """
            SELECT p.id_prestador, u.nome, a.media_notas, a.total_avaliacoes
            FROM (SELECT id_prestador, AVG(nota) AS media_notas, COUNT(*) AS total_avaliacoes
                  FROM Avaliacao
                  GROUP BY id_prestador
                  HAVING AVG(nota) > ?) a
            JOIN Prestador p ON p.id_prestador = a.id_prestador
            JOIN Usuario u ON u.id_usuario = p.id_usuario
            ORDER BY a.media_notas DESC
            """;

    public ConsultaResultado prestadoresBemAvaliados(double mediaMinima) {
        if (mediaMinima < 0 || mediaMinima > 5) {
            throw new RegraNegocioException(Tipo.INVALIDO, "A média mínima deve estar entre 0 e 5.");
        }
        try (Connection con = Conexao.abrir(); PreparedStatement ps = con.prepareStatement(SQL)) {
            ps.setDouble(1, mediaMinima);
            try (ResultSet rs = ps.executeQuery()) {
                List<PrestadorMedia> linhas = new ArrayList<>();
                while (rs.next()) {
                    linhas.add(new PrestadorMedia(
                            rs.getInt("id_prestador"),
                            rs.getString("nome"),
                            Math.round(rs.getDouble("media_notas") * 100.0) / 100.0,
                            rs.getInt("total_avaliacoes")));
                }
                // SQL em uma linha: a tela quebra antes de cada cláusula para exibir
                return new ConsultaResultado(SQL.replaceAll("\\s+", " ").trim(), mediaMinima, linhas);
            }
        } catch (SQLException e) {
            throw new DadosException("Erro ao executar a consulta", e);
        }
    }
}
