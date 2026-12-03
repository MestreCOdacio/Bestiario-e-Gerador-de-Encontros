-- ============================================================================
-- Massa de Dados Inicial (Seed) — Bestiário e Gerador de Encontros
-- Contém: 4 biomas, 5 tipos de criatura, 15 criaturas, 15 itens,
--         vínculos em criatura_bioma e tabela_saque (com 2 criaturas sem saque
--         intencionalmente para demonstração de auditoria via LEFT JOIN).
-- ============================================================================

PRAGMA foreign_keys = ON;

-- 1. Biomas (4 registros)
INSERT INTO biomas (id, nome, descricao) VALUES
    (1, 'Floresta Sombria', 'Mata fechada de árvores retorcidas, névoa rasteira e trilhas emboscadas.'),
    (2, 'Pântano Nebuloso', 'Charco fétido de águas paradas, gases tóxicos e ruínas submersas.'),
    (3, 'Caverna Vulcânica', 'Túneis subterrâneos aquecidos por rios de magma e vapores sulfurosos.'),
    (4, 'Ruínas Antigas', 'Vestígios de uma cidadela arcana tomada por maldições e guardiões ancestrais.');

-- 2. Tipos de Criatura (5 registros)
INSERT INTO tipos_criatura (id, nome, descricao) VALUES
    (1, 'Fera', 'Animais selvagens e predadores naturais ou gigantescos.'),
    (2, 'Morto-Vivo', 'Cadáveres e espíritos reanimados por energia necromântica.'),
    (3, 'Humanoide', 'Povos bípedes organizados em bandos, clãs ou guildas hostis.'),
    (4, 'Dragão', 'Criaturas reptilianas ancestrais dotadas de sopro elemental e grande poder.'),
    (5, 'Aberração', 'Entidades bizarras de anatomia antinatural e mente alienígena.');

-- 3. Criaturas (15 registros distribuídos entre NDs 0.25 a 12 e raridades comum/incomum/raro)
INSERT INTO criaturas (id, nome, tipo_id, nivel_desafio, vida, defesa, raridade, descricao) VALUES
    (1,  'Lobo Cinzento',                  1, 0.5,  14, 13, 'comum',   'Predador ágil que caça em alcateias coordenadas.'),
    (2,  'Aranha Gigante da Teia Negra',   1, 1.0,  26, 14, 'comum',   'Aracnídeo emboscador que tece armadilhas nas copas sombrias.'),
    (3,  'Enxame de Morcegos Abissais',    1, 0.25, 18, 12, 'comum',   'Nuvem voraz de morcegos cavernícolas atraídos por calor e som.'),
    (4,  'Goblin Batedor',                 3, 0.5,  11, 13, 'comum',   'Saqueador furtivo armado com arco curto e adaga enferrujada.'),
    (5,  'Orc Furioso',                    3, 2.0,  45, 13, 'incomum', 'Guerreiro brutal que avança sem recuar usando machado pesado.'),
    (6,  'Cultista do Crepúsculo',         3, 1.0,  22, 12, 'comum',   'Fanático encapuzado versado em rituais proibidos nas ruínas.'),
    (7,  'Esqueleto Guerreiro',            2, 0.5,  16, 13, 'comum',   'Guardião ósseo animado para patrulhar corredores esquecidos.'),
    (8,  'Carniçal do Charco',             2, 2.0,  38, 13, 'incomum', 'Morto-vivo faminto cujas garras paralisam presas desavisadas.'),
    (9,  'Espectro Errante',               2, 3.0,  42, 14, 'incomum', 'Sombra incorpórea presa a um lamento eterno, sem posses materiais.'),
    (10, 'Cavaleiro da Morte Decaído',     2, 8.0, 135, 18, 'raro',    'Campeão amaldiçoado envolto em placas negras e chamas profanas.'),
    (11, 'Draco de Magma Jovem',           4, 4.0,  85, 17, 'incomum', 'Reptiliano vulcânico capaz de cuspir jatos de rocha derretida.'),
    (12, 'Wyvern das Cinzas',              4, 6.0, 110, 16, 'raro',    'Parente alado dos dragões com ferrão caudal carregado de peçonha.'),
    (13, 'Dragão Rubro Ancião',            4, 12.0, 240, 20, 'raro',   'Soberano tirânico das crateras ígneas, guardião de tesouros lendários.'),
    (14, 'Limo Cáustico',                  5, 1.0,  32, 10, 'comum',   'Massa amorfa translúcida que dissolve metal e carne por contato.'),
    (15, 'Observador das Profundezas',     5, 7.0, 120, 17, 'raro',    'Esfera flutuante repleta de olhos capazes de disparar raios arcanos.');

-- 4. Itens (15 registros)
INSERT INTO itens (id, nome, categoria, valor_ouro, descricao) VALUES
    (1,  'Pele de Lobo Intacta',        'Componente',  8,   'Couro espesso útil para confecção de capas e armaduras leves.'),
    (2,  'Glândula de Veneno Aracnídeo','Componente',  25,  'Ingrediente alquímico extraído de aranhas gigantes.'),
    (3,  'Adaga Enferrujada',           'Arma',        5,   'Lâmina simples e gasta, comum entre batedores goblins.'),
    (4,  'Bolsa de Moedas Antigas',     'Tesouro',     15,  'Pequena algibeira contendo moedas cunhadas em reinos caídos.'),
    (5,  'Machado Grande de Ferro',     'Arma',        40,  'Arma pesada de duas mãos com marcas de batalha.'),
    (6,  'Grimório Profano Fragmentado','Tesouro',     60,  'Tomo com anotações de rituais sombrios e selos arcanos.'),
    (7,  'Poção de Cura Menor',         'Poção',       30,  'Frasco rubi que restaura o vigor de aventureiros feridos.'),
    (8,  'Espada Curta Desgastada',     'Arma',        12,  'Espada antiga ainda funcional encontrada com guardiões ósseos.'),
    (9,  'Essência Necromântica',       'Componente',  55,  'Pó luminescente condensado a partir de mortos-vivos poderosos.'),
    (10, 'Espada Longa Rúnica',         'Arma',       350,  'Lâmina forjada com runas arcanas de alto valor marcial.'),
    (11, 'Escama Ígnea de Dragão',      'Componente', 180,  'Escama resistente ao fogo cobiçada por mestres ferreiros.'),
    (12, 'Ferrão de Wyvern',            'Componente', 140,  'Aguilhão venenoso usado em armas e elixires raros.'),
    (13, 'Cálice Real Cravejado',       'Tesouro',    600,  'Relíquia de ouro maciço adornada com rubis ancestrais.'),
    (14, 'Núcleo Ácido Cristalizado',   'Componente',  22,  'Resíduo mineralizado deixado por limos subterrâneos.'),
    (15, 'Orbe Ocular Arcano',          'Tesouro',    420,  'Cristal focalizador imbuído com a visão mágica de uma aberração.');

-- 5. Vínculos Criatura x Bioma (N:N)
INSERT INTO criatura_bioma (criatura_id, bioma_id) VALUES
    -- Floresta Sombria (bioma 1)
    (1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (9, 1), (12, 1),
    -- Pântano Nebuloso (bioma 2)
    (2, 2), (4, 2), (7, 2), (8, 2), (9, 2), (12, 2), (14, 2),
    -- Caverna Vulcânica (bioma 3)
    (3, 3), (5, 3), (11, 3), (12, 3), (13, 3), (14, 3), (15, 3),
    -- Ruínas Antigas (bioma 4)
    (4, 4), (6, 4), (7, 4), (8, 4), (9, 4), (10, 4), (14, 4), (15, 4);

-- 6. Tabela de Saque (N:N com chance_drop e quantidades)
-- Nota: Criaturas 3 (Enxame de Morcegos Abissais) e 9 (Espectro Errante) ficam
-- propositalmente sem saque cadastrado para validar auditorias via LEFT JOIN.
INSERT INTO tabela_saque (criatura_id, item_id, chance_drop, qtd_minima, qtd_maxima) VALUES
    (1,  1,  75.0, 1, 2),
    (2,  2,  65.0, 1, 2),
    (4,  3,  80.0, 1, 1),
    (4,  4,  45.0, 1, 2),
    (5,  5,  60.0, 1, 1),
    (5,  7,  35.0, 1, 2),
    (6,  6,  40.0, 1, 1),
    (6,  7,  50.0, 1, 1),
    (7,  8,  70.0, 1, 1),
    (7,  4,  30.0, 1, 1),
    (8,  9,  55.0, 1, 2),
    (10, 10, 50.0, 1, 1),
    (10, 9,  85.0, 1, 3),
    (11, 11, 70.0, 1, 2),
    (11, 4,  60.0, 1, 3),
    (12, 12, 65.0, 1, 1),
    (12, 11, 40.0, 1, 2),
    (13, 11, 100.0, 2, 4),
    (13, 13, 80.0, 1, 2),
    (13, 10, 45.0, 1, 1),
    (14, 14, 75.0, 1, 2),
    (15, 15, 60.0, 1, 1),
    (15, 6,  50.0, 1, 2);
