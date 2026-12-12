INSTALL excel;
LOAD excel;


-- Leitura do Arquivo
SELECT *
FROM read_xlsx(
	'<seu caminho>\login_logout.xlsx', 
	sheet='Login_Logout', 
	all_varchar = TRUE
);


SELECT *
FROM read_xlsx(
	'<seu caminho>\escala.xlsx'
);

-- Criação de tabela física
CREATE TABLE  login AS
SELECT *
FROM read_xlsx(
	'<seu caminho>\login_logout.xlsx', 
	sheet='Login_Logout', 
	all_varchar = TRUE
);

CREATE TABLE escala AS
SELECT *
FROM read_xlsx(
	'<seu caminho>\escala.xlsx'
);



-- Visualização da tabela física
SELECT *
FROM ESCALA;

SELECT *
FROM LOGIN;

-- Correção das tabelas
CREATE TABLE LOGIN_CORRIGIDO AS 
SELECT *, date_sub('seconds',inicio::timestamp, fim::timestamp) AS carga
FROM (
	SELECT 
		"Operador" AS operador,
		TIMESTAMP '1899-12-30' + TRY_CAST("Início" AS FLOAT) * INTERVAL '1 day' AS inicio, -- Solução para converter número em data
		TIMESTAMP '1899-12-30' + TRY_CAST("Fim" AS FLOAT) * INTERVAL '1 day' AS fim,
		"Motivo de desconexão" AS motivo
	FROM LOGIN
	WHERE inicio IS not NULL
);

CREATE TABLE ESCALA_CORRIGIDO AS 
SELECT *, date_sub('seconds',entrada::timestamp, saida::timestamp) AS carga
FROM (
	SELECT 
		"Operador" AS operador,
		"Status" AS status,
		"Turno" AS turno,
		"Entrada prevista" AS entrada,
		"Saída prevista" AS saida
	FROM ESCALA
) AS ESCALA_CORRIGIDO;



-- Visualização das tabelas corrigidas
SELECT *
FROM LOGIN_CORRIGIDO;


SELECT *	
FROM ESCALA_CORRIGIDO;


-- Fazendo união da tabela e unindo os dados
SELECT *, ABS(e.carga - l.carga) AS ausencia, L.carga AS tempo_logado
FROM LOGIN_CORRIGIDO L
LEFT JOIN ESCALA_CORRIGIDO E ON E.operador = L.operador; 



-- Criando uma base analitica

CREATE TABLE BASE_ANALITICA AS
SELECT *, ABS(e.carga - l.carga) AS ausencia, L.carga AS tempo_logado
FROM LOGIN_CORRIGIDO L
LEFT JOIN ESCALA_CORRIGIDO E ON E.operador = L.operador;


SELECT *
FROM BASE_ANALITICA;



-- Realizando os cálculos
SELECT operador, (ausencia / carga_1) * 100 AS "absenteismo", (tempo_logado / carga_1) * 100 AS "produtividade"
FROM BASE_ANALITICA;



/*
	DESAFIO --------------
	
	O que fazer para o caso de nulo na ESCALA?
	Como calcular os indicadores para turno da madrugada?
	Para a coluna 'operador' deveriamos deixar nesse padrão?
*/
