CREATE DATABASE Distribuidora
GO 
USE Distribuidora
GO
CREATE TABLE Produto (
codigo	INT				NOT NULL,
nome	VARCHAR(50)		NOT NULL,
valor	DECIMAL(7,2)	NOT NULL
PRIMARY KEY(codigo)
)
GO
CREATE TABLE Entrada (
codigo_transacao	INT				NOT NULL,
codigo_produto		INT				NOT NULL,
quantidade			INT				NOT NULL,
valor_total			DECIMAL(7,2)	NOT NULL
PRIMARY KEY(codigo_transacao)
FOREIGN KEY(codigo_produto) REFERENCES Produto(codigo)
)
GO
CREATE TABLE Saida (
codigo_transacao	INT				NOT NULL,
codigo_produto		INT				NOT NULL,
quantidade			INT				NOT NULL,
valor_total			DECIMAL(7,2)	NOT NULL
PRIMARY KEY(codigo_transacao)
FOREIGN KEY(codigo_produto) REFERENCES Produto(codigo)
)

INSERT INTO Produto VALUES
(1, 'Chinelo', 15.0),
(2,	'Camiseta', 30.0)

--Criar uma procedure que receba um código (‘e’ para ENTRADA e ‘s’ para SAIDA), criar uma exceção de
--erro para código inválido, receba o codigo_transacao, codigo_produto e a quantidade e preencha a
--tabela correta, com o valor_total de cada transação de cada produto.
GO
ALTER PROCEDURE sp_entrada_saida (@tipo CHAR(1), @codigo_transacao INT, @codigo_produto INT, @quantidade INT, 
								   @valor DECIMAL(7,2), @saida VARCHAR(200) OUTPUT) AS

DECLARE	@query	  VARCHAR(MAX),
		@erro     VARCHAR(MAX),
		@tabela	  VARCHAR(7),
		@valor_total DECIMAL(7,2)

SET @valor_total = @valor * @quantidade

IF LOWER(@tipo) = 'e' 
BEGIN
	SET @tabela = 'Entrada'
END
ELSE
BEGIN
	IF LOWER(@tipo) = 's'
	BEGIN
		SET @tabela = 'Saida'
	END 
END

BEGIN TRY
SET @query = 'INSERT INTO ' + @tabela + ' VALUES (' + CAST(@codigo_transacao AS VARCHAR(10)) + ', '
                                                    + CAST(@codigo_produto AS VARCHAR(10)) + ', '
                                                    + CAST(@quantidade AS VARCHAR(10)) + ', '
                                                    + CAST(@valor_total AS VARCHAR(10)) + ')'

EXEC (@query)

SET @saida = 'Produto ' + CAST(@codigo_produto AS VARCHAR(10)) + ' foi inserido na tabela ' + @tabela
END TRY
BEGIN CATCH
	SET @erro = ERROR_MESSAGE()
	IF(@erro LIKE '%FOREIGN KEY%')
	BEGIN
		RAISERROR('O produto digitado não existe, tente novamente.', 16, 1)
	END
    ELSE
	BEGIN
        RAISERROR('Ocorreu um erro, tente novamente.', 16, 1)
	END
END CATCH

DECLARE @out1 VARCHAR(200)
EXEC sp_entrada_saida 's', 10, 2, 500, 30.0, @out1 OUTPUT
PRINT @out1

DELETE FROM Saida