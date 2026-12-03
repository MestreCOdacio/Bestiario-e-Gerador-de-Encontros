-- ============================================================================
-- Esquema Relacional (3FN) — Bestiário e Gerador de Encontros
-- Banco: SQLite 3
-- ============================================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS tabela_saque;
DROP TABLE IF EXISTS criatura_bioma;
DROP TABLE IF EXISTS criaturas;
DROP TABLE IF EXISTS itens;
DROP TABLE IF EXISTS biomas;
DROP TABLE IF EXISTS tipos_criatura;

-- 1. Tipos de Criatura (Relacionamento 1:N com criaturas)
CREATE TABLE tipos_criatura (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL UNIQUE CHECK (length(trim(nome)) > 0),
    descricao TEXT
);

-- 2. Biomas (Relacionamento N:N com criaturas via criatura_bioma)
CREATE TABLE biomas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL UNIQUE CHECK (length(trim(nome)) > 0),
    descricao TEXT
);

-- 3. Criaturas (Entidade central do Bestiário)
CREATE TABLE criaturas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL UNIQUE CHECK (length(trim(nome)) > 0),
    tipo_id INTEGER NOT NULL,
    nivel_desafio REAL NOT NULL CHECK (nivel_desafio > 0),
    vida INTEGER NOT NULL CHECK (vida > 0),
    defesa INTEGER NOT NULL CHECK (defesa > 0),
    raridade TEXT NOT NULL CHECK (raridade IN ('comum', 'incomum', 'raro')),
    descricao TEXT,
    FOREIGN KEY (tipo_id) REFERENCES tipos_criatura(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 4. Itens (Catálogo de recompensas e componentes)
CREATE TABLE itens (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL UNIQUE CHECK (length(trim(nome)) > 0),
    categoria TEXT NOT NULL CHECK (length(trim(categoria)) > 0),
    valor_ouro INTEGER NOT NULL CHECK (valor_ouro >= 0),
    descricao TEXT
);

-- 5. Criatura x Bioma (Tabela associativa N:N)
CREATE TABLE criatura_bioma (
    criatura_id INTEGER NOT NULL,
    bioma_id INTEGER NOT NULL,
    PRIMARY KEY (criatura_id, bioma_id),
    FOREIGN KEY (criatura_id) REFERENCES criaturas(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (bioma_id) REFERENCES biomas(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- 6. Tabela de Saque (Tabela associativa N:N com atributos próprios da relação)
CREATE TABLE tabela_saque (
    criatura_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL,
    chance_drop REAL NOT NULL CHECK (chance_drop > 0 AND chance_drop <= 100),
    qtd_minima INTEGER NOT NULL DEFAULT 1 CHECK (qtd_minima >= 1),
    qtd_maxima INTEGER NOT NULL DEFAULT 1 CHECK (qtd_maxima >= qtd_minima),
    PRIMARY KEY (criatura_id, item_id),
    FOREIGN KEY (criatura_id) REFERENCES criaturas(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES itens(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ============================================================================
-- Índices de Busca (otimização para filtros da API e gerador de encontros)
-- ============================================================================
CREATE INDEX idx_criaturas_tipo_id ON criaturas(tipo_id);
CREATE INDEX idx_criaturas_nivel_desafio ON criaturas(nivel_desafio);
CREATE INDEX idx_criaturas_raridade ON criaturas(raridade);
CREATE INDEX idx_criatura_bioma_bioma_id ON criatura_bioma(bioma_id);
CREATE INDEX idx_tabela_saque_item_id ON tabela_saque(item_id);
