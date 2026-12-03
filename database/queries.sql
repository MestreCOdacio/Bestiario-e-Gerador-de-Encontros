-- ============================================================================
-- Consultas SQL de Portfólio — Bestiário e Gerador de Encontros
-- ============================================================================

-- 1) Listar criaturas por bioma (JOIN entre 4 tabelas: biomas, criatura_bioma,
--    criaturas e tipos_criatura), ordenadas por bioma e nível de desafio.
SELECT
    b.nome AS bioma,
    c.nome AS criatura,
    tc.nome AS tipo,
    c.nivel_desafio,
    c.raridade,
    c.vida,
    c.defesa
FROM biomas b
INNER JOIN criatura_bioma cb ON cb.bioma_id = b.id
INNER JOIN criaturas c ON c.id = cb.criatura_id
INNER JOIN tipos_criatura tc ON tc.id = c.tipo_id
ORDER BY b.nome ASC, c.nivel_desafio ASC, c.nome ASC;


-- 2) Calcular o valor esperado de ouro por criatura usando SUM e GROUP BY.
--    Fórmula do valor esperado de cada item:
--    valor_ouro * ((qtd_minima + qtd_maxima) / 2.0) * (chance_drop / 100.0)
SELECT
    c.id AS criatura_id,
    c.nome AS criatura,
    c.nivel_desafio,
    COUNT(ts.item_id) AS qtd_itens_possiveis,
    ROUND(
        COALESCE(
            SUM(i.valor_ouro * ((ts.qtd_minima + ts.qtd_maxima) / 2.0) * (ts.chance_drop / 100.0)),
            0
        ),
        2
    ) AS ouro_esperado,
    COALESCE(SUM(i.valor_ouro * ts.qtd_maxima), 0) AS ouro_maximo_possivel
FROM criaturas c
LEFT JOIN tabela_saque ts ON ts.criatura_id = c.id
LEFT JOIN itens i ON i.id = ts.item_id
GROUP BY c.id, c.nome, c.nivel_desafio
ORDER BY ouro_esperado DESC, c.nivel_desafio DESC;


-- 3) Filtrar monstros sem saque cadastrado utilizando LEFT JOIN (auditoria de dados).
SELECT
    c.id AS criatura_id,
    c.nome AS criatura_sem_saque,
    tc.nome AS tipo,
    c.nivel_desafio,
    c.raridade
FROM criaturas c
INNER JOIN tipos_criatura tc ON tc.id = c.tipo_id
LEFT JOIN tabela_saque ts ON ts.criatura_id = c.id
WHERE ts.criatura_id IS NULL
ORDER BY c.nivel_desafio ASC;
