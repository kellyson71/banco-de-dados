-- 1
SELECT o.id AS ordem, o.data_abertura, v.placa, o.problema
FROM ordem_servico o
INNER JOIN veiculo v ON v.id = o.veiculo_id
WHERE o.problema LIKE '%freio%' OR o.problema LIKE '%Freio%'
ORDER BY o.data_abertura;

-- 2
SELECT o.id AS ordem, o.status, c.nome AS cliente, c.telefone, m.nome AS modelo, v.placa
FROM ordem_servico o
JOIN veiculo v ON v.id = o.veiculo_id
JOIN cliente c ON c.id = v.cliente_id
JOIN modelo m ON m.id = v.modelo_id
WHERE o.status IN ('ABERTA', 'EM ANDAMENTO')
ORDER BY o.data_abertura;

-- 3
SELECT o.id AS ordem, v.placa, p.nome AS peca, pu.quantidade, pu.preco_unitario
FROM ordem_servico o
JOIN veiculo v ON v.id = o.veiculo_id
JOIN peca_usada pu ON pu.ordem_id = o.id
JOIN peca p ON p.id = pu.peca_id
WHERE o.data_abertura >= '2026-11-01'
ORDER BY o.id, p.nome;

-- 4
SELECT m.nome AS mecanico, COUNT(o.id) AS ordens
FROM mecanico m
LEFT JOIN ordem_servico o ON o.mecanico_id = m.id
    AND o.status IN ('ABERTA', 'EM ANDAMENTO')
GROUP BY m.id, m.nome
ORDER BY ordens DESC, m.nome;

-- 5
SELECT p.nome AS peca, p.estoque, p.estoque * p.preco_venda AS valor_parado
FROM peca p
LEFT JOIN peca_usada pu ON pu.peca_id = p.id
WHERE pu.peca_id IS NULL;

-- 6
SELECT s.nome AS servico, COUNT(*) AS vezes, SUM(se.valor_cobrado) AS faturado
FROM servico s
JOIN servico_executado se ON se.servico_id = s.id
JOIN ordem_servico o ON o.id = se.ordem_id
WHERE o.status = 'CONCLUIDA'
GROUP BY s.id, s.nome
ORDER BY faturado DESC;

-- 7
SELECT c.nome AS cliente, COUNT(o.id) AS ordens_concluidas
FROM cliente c
JOIN veiculo v ON v.cliente_id = c.id
JOIN ordem_servico o ON o.veiculo_id = v.id
WHERE o.status = 'CONCLUIDA'
GROUP BY c.id, c.nome
HAVING COUNT(o.id) >= 3
ORDER BY ordens_concluidas DESC;

-- 8
SELECT nome AS cliente, telefone
FROM cliente
WHERE id IN (SELECT cliente_id FROM veiculo)
  AND id NOT IN (
    SELECT v.cliente_id
    FROM veiculo v
    JOIN ordem_servico o ON o.veiculo_id = v.id
    JOIN servico_executado se ON se.ordem_id = o.id
    JOIN servico s ON s.id = se.servico_id
    WHERE s.nome = 'Alinhamento e balanceamento'
      AND o.status = 'CONCLUIDA'
)
ORDER BY nome;

-- 9
SELECT o.id AS ordem, v.placa,
    (SELECT COALESCE(SUM(pu.quantidade * pu.preco_unitario), 0)
     FROM peca_usada pu
     WHERE pu.ordem_id = o.id) AS total_pecas,
    (SELECT COALESCE(SUM(se.valor_cobrado), 0)
     FROM servico_executado se
     WHERE se.ordem_id = o.id) AS total_servicos
FROM ordem_servico o
JOIN veiculo v ON v.id = o.veiculo_id
WHERE o.status = 'CONCLUIDA' AND o.data_conclusao >= '2026-09-01'
ORDER BY o.data_conclusao;
