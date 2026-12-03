package br.payjobs.dados;

import br.payjobs.dados.Modelos.Opcao;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/** Listas de apoio para os campos de seleção da tela. */
public class ApoioDao {

    private static final String CLIENTES = """
            SELECT cl.id_cliente AS id, u.nome
            FROM Cliente cl
            JOIN Usuario u ON u.id_usuario = cl.id_usuario
            ORDER BY u.nome ASC
            """;

    private static final String CATEGORIAS = "SELECT id_categoria AS id, nome FROM Categoria ORDER BY nome ASC";

    public List<Opcao> listarClientes() {
        return opcoes(CLIENTES);
    }

    public List<Opcao> listarCategorias() {
        return opcoes(CATEGORIAS);
    }

    private static List<Opcao> opcoes(String sql) {
        try (Connection con = Conexao.abrir(); Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            List<Opcao> lista = new ArrayList<>();
            while (rs.next()) {
                lista.add(new Opcao(rs.getInt("id"), rs.getString("nome")));
            }
            return lista;
        } catch (SQLException e) {
            throw new DadosException("Erro ao carregar listas de apoio", e);
        }
    }
}
