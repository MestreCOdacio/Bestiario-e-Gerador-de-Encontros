"""Script de inicialização e validação de integridade do banco SQLite (Etapa 2).

Executa `schema.sql` e `seed.sql`, ativa `PRAGMA foreign_keys = ON` e valida
que o banco bloqueia violações de CHECK e FOREIGN KEY, além de testar as
consultas documentadas em `queries.sql`.
"""

from pathlib import Path
import sqlite3

DB_DIR = Path(__file__).resolve().parent
DB_PATH = DB_DIR / "bestiario.db"
SCHEMA_PATH = DB_DIR / "schema.sql"
SEED_PATH = DB_DIR / "seed.sql"


def criar_e_popular_banco(db_path: Path = DB_PATH) -> sqlite3.Connection:
    """Recria o banco SQLite aplicando schema.sql e seed.sql com FKs ativas."""
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")

    conn.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.executescript(SEED_PATH.read_text(encoding="utf-8"))
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.commit()
    return conn


def validar_restricoes(conn: sqlite3.Connection) -> None:
    """Testa propositalmente inserções inválidas para confirmar bloqueio pelo SQLite."""
    casos_invalidos = [
        (
            "CHECK nivel_desafio negativo (-2.0)",
            """
            INSERT INTO criaturas (nome, tipo_id, nivel_desafio, vida, defesa, raridade)
            VALUES ('Criatura Inválida ND', 1, -2.0, 10, 10, 'comum');
            """,
        ),
        (
            "CHECK chance_drop acima de 100 (150.0)",
            """
            INSERT INTO tabela_saque (criatura_id, item_id, chance_drop, qtd_minima, qtd_maxima)
            VALUES (1, 2, 150.0, 1, 1);
            """,
        ),
        (
            "FOREIGN KEY tipo_id inexistente (999)",
            """
            INSERT INTO criaturas (nome, tipo_id, nivel_desafio, vida, defesa, raridade)
            VALUES ('Criatura Órfã', 999, 1.0, 10, 10, 'comum');
            """,
        ),
        (
            "CHECK raridade fora do domínio ('lendario')",
            """
            INSERT INTO criaturas (nome, tipo_id, nivel_desafio, vida, defesa, raridade)
            VALUES ('Criatura Raridade Inválida', 1, 1.0, 10, 10, 'lendario');
            """,
        ),
    ]

    print("=== Teste de Integridade (Restrições SQL) ===")
    for descricao, sql in casos_invalidos:
        try:
            with conn:
                conn.execute(sql)
        except sqlite3.IntegrityError as exc:
            print(f"[OK] Bloqueado com sucesso — {descricao}: {exc}")
        else:
            raise AssertionError(f"FALHA: o banco permitiu '{descricao}'!")


def exibir_resumo_e_queries(conn: sqlite3.Connection) -> None:
    """Exibe contagem das tabelas e amostra das 3 consultas de portfólio."""
    print("\n=== Contagem de Registros Populadas (Seed) ===")
    for tabela in (
        "biomas",
        "tipos_criatura",
        "criaturas",
        "itens",
        "criatura_bioma",
        "tabela_saque",
    ):
        total = conn.execute(f"SELECT COUNT(*) FROM {tabela}").fetchone()[0]
        print(f"  - {tabela}: {total} registros")

    print("\n=== Top 5 Criaturas por Ouro Esperado (Query 2) ===")
    rows_ouro = conn.execute(
        """
        SELECT
            c.nome AS criatura,
            c.nivel_desafio,
            ROUND(
                COALESCE(
                    SUM(i.valor_ouro * ((ts.qtd_minima + ts.qtd_maxima) / 2.0) * (ts.chance_drop / 100.0)),
                    0
                ),
                2
            ) AS ouro_esperado
        FROM criaturas c
        LEFT JOIN tabela_saque ts ON ts.criatura_id = c.id
        LEFT JOIN itens i ON i.id = ts.item_id
        GROUP BY c.id, c.nome, c.nivel_desafio
        ORDER BY ouro_esperado DESC
        LIMIT 5;
        """
    ).fetchall()
    for r in rows_ouro:
        print(f"  - {r['criatura']} (ND {r['nivel_desafio']}): {r['ouro_esperado']} PO esperadas")

    print("\n=== Criaturas Sem Saque Cadastrado (Query 3 — LEFT JOIN) ===")
    rows_sem_saque = conn.execute(
        """
        SELECT c.id, c.nome, tc.nome AS tipo, c.nivel_desafio
        FROM criaturas c
        INNER JOIN tipos_criatura tc ON tc.id = c.tipo_id
        LEFT JOIN tabela_saque ts ON ts.criatura_id = c.id
        WHERE ts.criatura_id IS NULL
        ORDER BY c.nivel_desafio ASC;
        """
    ).fetchall()
    for r in rows_sem_saque:
        print(f"  - [{r['id']}] {r['nome']} ({r['tipo']}, ND {r['nivel_desafio']})")


def main() -> None:
    conn = criar_e_popular_banco()
    try:
        validar_restricoes(conn)
        exibir_resumo_e_queries(conn)
    finally:
        conn.close()
    print(f"\nBanco gerado e validado com sucesso em: {DB_PATH}")


if __name__ == "__main__":
    main()
