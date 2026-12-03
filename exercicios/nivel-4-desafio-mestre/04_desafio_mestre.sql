-- NÍVEL 4: DESAFIO MESTRE (EXERCÍCIOS 46 A 50)

-- 46. Liste os pedidos cujo valor é maior que o ticket médio geral da loja.

SELECT id_pedido, valor_total
FROM pedidos
WHERE valor_total > (
	SELECT AVG(valor_total)
	FROM pedidos
);

-- 47. Mostre os clientes cujo total gasto é maior que a média de gasto de todos os clientes.

SELECT c.nome, SUM(valor_total) AS total_gasto
FROM clientes AS c
INNER JOIN pedidos AS p ON c.id_cliente = p.id_cliente
GROUP BY c.nome
HAVING SUM(p.valor_total) > (
	SELECT AVG(total_por_cliente)
	FROM (
		SELECT SUM(valor_total) AS total_por_cliente
		FROM pedidos
		GROUP BY id_cliente
	) 
)
ORDER BY total_gasto DESC;

-- 48. Crie um ranking dos clientes pelo total gasto, numerando do 1º ao último.

SELECT c.nome, SUM(p.valor_total) AS total_gasto,
	RANK() OVER (ORDER BY SUM(p.valor_total) DESC) AS posicao
FROM clientes AS c
INNER JOIN pedidos AS p ON c.id_cliente = p.id_cliente
GROUP BY c.nome;

-- 49. Para cada categoria, mostre o produto mais caro dela.

SELECT nome_produto, categoria, preco
FROM (
	SELECT nome_produto, categoria, preco,
           ROW_NUMBER() OVER (
               PARTITION BY categoria
               ORDER BY preco DESC
           ) AS posicao
    FROM produtos
) AS ranqueados
WHERE posicao = 1;

-- 50. Mostre o faturamento de cada categoria e quanto ela representa (%) do faturamento total.

SELECT pr.categoria,
       SUM(ip.quantidade * ip.preco_unitario) AS faturamento,
       ROUND(
           100.0 * SUM(ip.quantidade * ip.preco_unitario)
           / SUM(SUM(ip.quantidade * ip.preco_unitario)) OVER (),
           2
       ) AS percentual
FROM itens_pedido AS ip
INNER JOIN produtos AS pr ON ip.id_produto = pr.id_produto
GROUP BY pr.categoria
ORDER BY faturamento DESC;