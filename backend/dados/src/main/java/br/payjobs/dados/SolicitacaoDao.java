package br.payjobs.dados;

import br.payjobs.dados.Modelos.SolicitacaoForm;
import br.payjobs.dados.Modelos.SolicitacaoView;
import br.payjobs.dados.RegraNegocioException.Tipo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/** CRUD da tabela Solicitacao: SQL escrito à mão e JDBC puro. */
public class SolicitacaoDao {

    public static final List<String> ESTADOS = List.of("Aguardando Orcamento", "Contratada", "Cancelada");

    private static final String SELECT = """
            SELECT s.id_solicitacao, s.id_cliente, u.nome AS cliente_nome,
                   s.id_categoria, c.nome AS categoria_nome,
                   s.data_hora, s.estado_solicitacao
            FROM Solicitacao s
            JOIN Cliente cl ON cl.id_cliente = s.id_cliente
            JOIN Usuario u ON u.id_usuario = cl.id_usuario
            JOIN Categoria c ON c.id_categoria = s.id_categoria
            """;

    private static final String INSERT = """
            INSERT INTO Solicitacao (id_cliente, id_categoria, data_hora, estado_solicitacao)
            VALUES (?, ?, COALESCE(?, NOW()), ?)
            """;

    private static final String UPDATE = """
            UPDATE Solicitacao
            SET id_cliente = ?, id_categoria = ?,
                data_hora = COALESCE(?, data_hora),
                estado_solicitacao = COALESCE(?, estado_solicitacao)
            WHERE id_solicitacao = ?
            """;

    private static final String DELETE = "DELETE FROM Solicitacao WHERE id_solicitacao = ?";

    /** READ (lista): todas ou só as de um cliente, da mais recente para a mais antiga. */
    public List<SolicitacaoView> listar(Integer idCliente) {
        String sql = SELECT + (idCliente != null ? "WHERE s.id_cliente = ?\n" : "") + "ORDER BY s.data_hora DESC";
        try (Connection con = Conexao.abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            if (idCliente != null) {
                ps.setInt(1, idCliente);
            }
            try (ResultSet rs = ps.executeQuery()) {
                List<SolicitacaoView> lista = new ArrayList<>();
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
                return lista;
            }
        } catch (SQLException e) {
            throw new DadosException("Erro ao listar solicitações", e);
        }
    }

    /** READ (uma): lança NAO_ENCONTRADO se o id não existir. */
    public SolicitacaoView buscar(int id) {
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(SELECT + "WHERE s.id_solicitacao = ?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new RegraNegocioException(Tipo.NAO_ENCONTRADO, "Solicitação não encontrada.");
                }
                return mapear(rs);
            }
        } catch (SQLException e) {
            throw new DadosException("Erro ao buscar solicitação", e);
        }
    }

    /** CREATE: data/hora vazia = agora; estado vazio = 'Aguardando Orcamento'. */
    public SolicitacaoView inserir(SolicitacaoForm f) {
        exigirClienteECategoria(f);
        String estado = estadoOuNulo(f.estadoSolicitacao());
        int id;
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(INSERT, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, f.idCliente());
            ps.setInt(2, f.idCategoria());
            definirDataHora(ps, 3, f.dataHora());
            ps.setString(4, estado != null ? estado : ESTADOS.get(0));
            ps.executeUpdate();
            try (ResultSet chaves = ps.getGeneratedKeys()) {
                chaves.next();
                id = chaves.getInt(1);
            }
        } catch (SQLIntegrityConstraintViolationException e) {
            throw new RegraNegocioException(Tipo.INVALIDO, "Cliente ou categoria inexistente.");
        } catch (SQLException e) {
            throw new DadosException("Erro ao criar solicitação", e);
        }
        return buscar(id);
    }

    /** UPDATE: data/hora e estado vazios mantêm o valor atual. */
    public SolicitacaoView atualizar(int id, SolicitacaoForm f) {
        exigirClienteECategoria(f);
        String estado = estadoOuNulo(f.estadoSolicitacao());
        int linhas;
        try (Connection con = Conexao.abrir(); PreparedStatement ps = con.prepareStatement(UPDATE)) {
            ps.setInt(1, f.idCliente());
            ps.setInt(2, f.idCategoria());
            definirDataHora(ps, 3, f.dataHora());
            ps.setString(4, estado);
            ps.setInt(5, id);
            linhas = ps.executeUpdate();
        } catch (SQLIntegrityConstraintViolationException e) {
            throw new RegraNegocioException(Tipo.INVALIDO, "Cliente ou categoria inexistente.");
        } catch (SQLException e) {
            throw new DadosException("Erro ao atualizar solicitação", e);
        }
        if (linhas == 0) {
            throw new RegraNegocioException(Tipo.NAO_ENCONTRADO, "Solicitação não encontrada.");
        }
        return buscar(id);
    }

    /** DELETE: a chave estrangeira (RESTRICT) impede apagar se houver propostas. */
    public void excluir(int id) {
        int linhas;
        try (Connection con = Conexao.abrir(); PreparedStatement ps = con.prepareStatement(DELETE)) {
            ps.setInt(1, id);
            linhas = ps.executeUpdate();
        } catch (SQLIntegrityConstraintViolationException e) {
            throw new RegraNegocioException(Tipo.CONFLITO,
                    "Não é possível excluir: existem propostas vinculadas a esta solicitação.");
        } catch (SQLException e) {
            throw new DadosException("Erro ao excluir solicitação", e);
        }
        if (linhas == 0) {
            throw new RegraNegocioException(Tipo.NAO_ENCONTRADO, "Solicitação não encontrada.");
        }
    }

    private static void exigirClienteECategoria(SolicitacaoForm f) {
        if (f.idCliente() == null || f.idCategoria() == null) {
            throw new RegraNegocioException(Tipo.INVALIDO, "Informe o cliente e a categoria.");
        }
    }

    /** Devolve o estado validado, ou null se vier vazio. */
    private static String estadoOuNulo(String estado) {
        if (estado == null || estado.isBlank()) {
            return null;
        }
        if (!ESTADOS.contains(estado)) {
            throw new RegraNegocioException(Tipo.INVALIDO, "Estado inválido. Use: " + String.join(", ", ESTADOS) + ".");
        }
        return estado;
    }

    private static void definirDataHora(PreparedStatement ps, int posicao, LocalDateTime dataHora) throws SQLException {
        if (dataHora == null) {
            ps.setNull(posicao, Types.TIMESTAMP);
        } else {
            ps.setObject(posicao, dataHora);
        }
    }

    private static SolicitacaoView mapear(ResultSet rs) throws SQLException {
        return new SolicitacaoView(
                rs.getInt("id_solicitacao"),
                rs.getInt("id_cliente"),
                rs.getString("cliente_nome"),
                rs.getInt("id_categoria"),
                rs.getString("categoria_nome"),
                rs.getObject("data_hora", LocalDateTime.class),
                rs.getString("estado_solicitacao"));
    }
}
