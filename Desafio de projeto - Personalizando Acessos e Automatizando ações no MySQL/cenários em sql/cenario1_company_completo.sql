-- =====================================================
-- DESAFIO DIO: Cenário 1 - COMPANY
-- Ordem: DDL completo -> Carga de dados -> Constraints
-- =====================================================

DROP DATABASE IF EXISTS company;
CREATE DATABASE company 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;
USE company;

-- =====================================================
-- PARTE 1: DDL - CRIA TODAS AS TABELAS PRIMEIRO
-- =====================================================

-- 1. DEPARTMENT: sem FK de gerente ainda
CREATE TABLE DEPARTMENT (
    Dname           VARCHAR(25) NOT NULL,
    Dnumber         INT NOT NULL,
    Mgr_ssn         CHAR(9),
    Mgr_start_date  DATE,
    PRIMARY KEY (Dnumber),
    UNIQUE (Dname)
) ENGINE=InnoDB;

-- 2. EMPLOYEE: tabela central
CREATE TABLE EMPLOYEE (
    Fname       VARCHAR(15) NOT NULL,
    Minit       CHAR(1),
    Lname       VARCHAR(15) NOT NULL,
    Ssn         CHAR(9) NOT NULL,
    Bdate       DATE,
    Address     VARCHAR(50),
    Sex         CHAR(1),
    Salary      DECIMAL(10,2),
    Super_ssn   CHAR(9),
    Dno         INT NOT NULL,
    PRIMARY KEY (Ssn),
    FOREIGN KEY (Super_ssn) REFERENCES EMPLOYEE(Ssn) 
        ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (Dno) REFERENCES DEPARTMENT(Dnumber)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 3. DEPT_LOCATIONS: chave composta Dnumber + Dlocation
CREATE TABLE DEPT_LOCATIONS (
    Dnumber     INT NOT NULL,
    Dlocation   VARCHAR(15) NOT NULL,
    PRIMARY KEY (Dnumber, Dlocation),
    FOREIGN KEY (Dnumber) REFERENCES DEPARTMENT(Dnumber)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 4. PROJECT
CREATE TABLE PROJECT (
    Pname       VARCHAR(25) NOT NULL,
    Pnumber     INT NOT NULL,
    Plocation   VARCHAR(15),
    Dnum        INT NOT NULL,
    PRIMARY KEY (Pnumber),
    UNIQUE (Pname),
    FOREIGN KEY (Dnum) REFERENCES DEPARTMENT(Dnumber)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5. WORKS_ON: relação N:M entre EMPLOYEE e PROJECT
CREATE TABLE WORKS_ON (
    Essn    CHAR(9) NOT NULL,
    Pno     INT NOT NULL,
    Hours   DECIMAL(4,1),
    PRIMARY KEY (Essn, Pno),
    FOREIGN KEY (Essn) REFERENCES EMPLOYEE(Ssn)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Pno) REFERENCES PROJECT(Pnumber)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 6. DEPENDENT
CREATE TABLE DEPENDENT (
    Essn            CHAR(9) NOT NULL,
    Dependent_name  VARCHAR(15) NOT NULL,
    Sex             CHAR(1),
    Bdate           DATE,
    Relationship    VARCHAR(8),
    PRIMARY KEY (Essn, Dependent_name),
    FOREIGN KEY (Essn) REFERENCES EMPLOYEE(Ssn)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Adiciona FK do gerente em DEPARTMENT após EMPLOYEE existir
ALTER TABLE DEPARTMENT 
ADD CONSTRAINT FK_DEPT_MGR 
FOREIGN KEY (Mgr_ssn) REFERENCES EMPLOYEE(Ssn)
ON DELETE SET NULL ON UPDATE CASCADE;

-- =====================================================
-- PARTE 2: DML - CARGA DE DADOS
-- =====================================================

SET FOREIGN_KEY_CHECKS = 0;
SET AUTOCOMMIT = 0;

-- 1. DEPARTMENTS: 8 departamentos
INSERT INTO DEPARTMENT (Dname, Dnumber, Mgr_ssn, Mgr_start_date) VALUES
('Headquarters', 1, NULL, NULL),
('Administration', 4, NULL, NULL),
('Research', 5, NULL, NULL),
('Software', 6, NULL, NULL),
('Hardware', 7, NULL, NULL),
('Sales', 8, NULL, NULL),
('Finance', 9, NULL, NULL),
('Human Resources', 10, NULL, NULL);

-- 2. EMPLOYEE: 8 gerentes principais primeiro
INSERT INTO EMPLOYEE (Fname, Minit, Lname, Ssn, Bdate, Address, Sex, Salary, Super_ssn, Dno) VALUES
('James', 'E', 'Borg', '888665555', '1937-11-10', '450 Stone, Houston, TX', 'M', 55000, NULL, 1),
('Jennifer', 'S', 'Wallace', '987654321', '1941-06-20', '291 Berry, Bellaire, TX', 'F', 43000, '888665555', 4),
('Franklin', 'T', 'Wong', '333445555', '1955-12-08', '638 Voss, Houston, TX', 'M', 40000, '888665555', 5),
('John', 'B', 'Smith', '123456789', '1965-01-09', '731 Fondren, Houston, TX', 'M', 30000, '333445555', 5),
('Alicia', 'J', 'Zelaya', '999887777', '1968-07-19', '3321 Castle, Spring, TX', 'F', 25000, '987654321', 4),
('Ramesh', 'K', 'Narayan', '666884444', '1962-09-15', '975 Fire Oak, Humble, TX', 'M', 38000, '333445555', 5),
('Joyce', 'A', 'English', '453453453', '1972-07-31', '5631 Rice, Houston, TX', 'F', 25000, '333445555', 5),
('Ahmad', 'V', 'Jabbar', '987987987', '1969-03-29', '980 Dallas, Houston, TX', 'M', 25000, '987654321', 4);

-- Atualiza gerentes dos deptos agora que os SSNs existem
UPDATE DEPARTMENT SET Mgr_ssn = '888665555', Mgr_start_date = '1981-06-19' WHERE Dnumber = 1;
UPDATE DEPARTMENT SET Mgr_ssn = '987654321', Mgr_start_date = '1995-01-01' WHERE Dnumber = 4;
UPDATE DEPARTMENT SET Mgr_ssn = '333445555', Mgr_start_date = '1988-05-22' WHERE Dnumber = 5;

-- Procedure pra gerar 992 funcionários aleatórios restantes
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_popular_funcionarios $$
CREATE PROCEDURE sp_popular_funcionarios()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_ssn CHAR(9);
    DECLARE v_dno INT;
    DECLARE v_super_ssn CHAR(9);
    DECLARE v_salario DECIMAL(10,2);
    DECLARE v_sexo CHAR(1);
    
    WHILE i <= 992 DO
        SET v_ssn = LPAD(100000000 + i, 9, '0');
        SET v_dno = ELT(FLOOR(1 + RAND() * 8), 1,4,5,6,7,8,9,10);
        
        IF RAND() < 0.05 THEN
            SET v_super_ssn = NULL;
        ELSE
            SET v_super_ssn = ELT(FLOOR(1 + RAND() * 3), '888665555', '987654321', '333445555');
        END IF;
        
        SET v_salario = 20000 + FLOOR(RAND() * 50000);
        SET v_sexo = IF(RAND() < 0.5, 'M', 'F');
        
        INSERT INTO EMPLOYEE (Fname, Minit, Lname, Ssn, Bdate, Address, Sex, Salary, Super_ssn, Dno)
        VALUES (
            CONCAT('Emp', i),
            CHAR(65 + FLOOR(RAND() * 26)),
            CONCAT('Lastname', i),
            v_ssn,
            DATE_ADD('1970-01-01', INTERVAL FLOOR(RAND() * 18250) DAY),
            CONCAT(i, ' Random St, City, TX'),
            v_sexo,
            v_salario,
            v_super_ssn,
            v_dno
        );
        
        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL sp_popular_funcionarios();
DROP PROCEDURE sp_popular_funcionarios;

-- Atualiza gerentes dos deptos 6,7,8,9,10 com funcionários existentes
UPDATE DEPARTMENT SET Mgr_ssn = '100000001', Mgr_start_date = '2020-01-01' WHERE Dnumber = 6;
UPDATE DEPARTMENT SET Mgr_ssn = '100000010', Mgr_start_date = '2020-01-01' WHERE Dnumber = 7;
UPDATE DEPARTMENT SET Mgr_ssn = '100000020', Mgr_start_date = '2020-01-01' WHERE Dnumber = 8;
UPDATE DEPARTMENT SET Mgr_ssn = '100000030', Mgr_start_date = '2020-01-01' WHERE Dnumber = 9;
UPDATE DEPARTMENT SET Mgr_ssn = '100000040', Mgr_start_date = '2020-01-01' WHERE Dnumber = 10;

-- 3. DEPT_LOCATIONS
INSERT INTO DEPT_LOCATIONS (Dnumber, Dlocation) VALUES
(1, 'Houston'),
(4, 'Stafford'),
(5, 'Bellaire'), (5, 'Sugarland'), (5, 'Houston'),
(6, 'Houston'), (6, 'Bellaire'),
(7, 'Sugarland'),
(8, 'Chicago'), (8, 'New York'),
(9, 'Houston'),
(10, 'Stafford');

-- 4. PROJECT
INSERT INTO PROJECT (Pname, Pnumber, Plocation, Dnum) VALUES
('ProductX', 1, 'Bellaire', 5),
('ProductY', 2, 'Sugarland', 5),
('ProductZ', 3, 'Houston', 5),
('Computerization', 10, 'Stafford', 4),
('Reorganization', 20, 'Houston', 1),
('Newbenefits', 30, 'Stafford', 4),
('MobileApp', 40, 'Houston', 6),
('CloudMigration', 50, 'Bellaire', 6),
('HardwareRevamp', 60, 'Sugarland', 7),
('SalesCampaign', 70, 'New York', 8);

-- 5. WORKS_ON: cada funcionário trabalha em 1-3 projetos
INSERT INTO WORKS_ON (Essn, Pno, Hours)
SELECT 
    e.Ssn,
    p.Pnumber,
    ROUND(5 + RAND() * 35, 1)
FROM EMPLOYEE e
CROSS JOIN PROJECT p
WHERE RAND() < 0.3;

-- 6. DEPENDENT: alguns funcionários têm dependentes
INSERT INTO DEPENDENT (Essn, Dependent_name, Sex, Bdate, Relationship)
SELECT 
    Ssn,
    CONCAT('Dep', RIGHT(Ssn, 3)),
    IF(RAND() < 0.5, 'M', 'F'),
    DATE_ADD('2000-01-01', INTERVAL FLOOR(RAND() * 8000) DAY),
    ELT(FLOOR(1 + RAND() * 3), 'Son', 'Daughter', 'Spouse')
FROM EMPLOYEE
WHERE RAND() < 0.4;

SET AUTOCOMMIT = 1;
SET FOREIGN_KEY_CHECKS = 1;

-- Confirmação
SELECT 'Banco COMPANY criado com sucesso. 6 tabelas OK.' AS Status,
       (SELECT COUNT(*) FROM DEPARTMENT) AS Departamentos,
       (SELECT COUNT(*) FROM EMPLOYEE) AS Funcionarios,
       (SELECT COUNT(*) FROM WORKS_ON) AS Alocacoes,
       (SELECT COUNT(*) FROM PROJECT) AS Projetos,
       (SELECT COUNT(*) FROM DEPENDENT) AS Dependentes;
       
       USE company;

CREATE OR REPLACE VIEW vw_emp_depto_local AS
SELECT 
    d.Dname AS Departamento,
    dl.Dlocation AS Localidade,
    COUNT(e.Ssn) AS Numero_Empregados
FROM DEPARTMENT d
JOIN DEPT_LOCATIONS dl ON d.Dnumber = dl.Dnumber
LEFT JOIN EMPLOYEE e ON d.Dnumber = e.Dno
GROUP BY d.Dnumber, d.Dname, dl.Dlocation
ORDER BY d.Dname, dl.Dlocation;


SELECT * FROM vw_emp_depto_local LIMIT 10;

CREATE OR REPLACE VIEW vw_depto_gerentes AS
SELECT 
    d.Dnumber AS Num_Depto,
    d.Dname AS Departamento,
    CONCAT(e.Fname, ' ', e.Minit, '. ', e.Lname) AS Nome_Gerente,
    e.Ssn AS SSN_Gerente,
    d.Mgr_start_date AS Data_Inicio_Gerencia
FROM DEPARTMENT d
LEFT JOIN EMPLOYEE e ON d.Mgr_ssn = e.Ssn
ORDER BY d.Dnumber;

SELECT * FROM vw_depto_gerentes;

CREATE OR REPLACE VIEW vw_projetos_mais_emp AS
SELECT 
    p.Pnumber AS Num_Projeto,
    p.Pname AS Projeto,
    p.Plocation AS Localizacao,
    d.Dname AS Departamento,
    COUNT(w.Essn) AS Qtd_Empregados
FROM PROJECT p
LEFT JOIN WORKS_ON w ON p.Pnumber = w.Pno
LEFT JOIN DEPARTMENT d ON p.Dnum = d.Dnumber
GROUP BY p.Pnumber, p.Pname, p.Plocation, d.Dname
ORDER BY Qtd_Empregados DESC;

SELECT * FROM vw_projetos_mais_emp;

CREATE OR REPLACE VIEW vw_projeto_depto_gerente AS
SELECT 
    p.Pnumber AS Num_Projeto,
    p.Pname AS Projeto,
    p.Plocation AS Localizacao_Projeto,
    d.Dname AS Departamento,
    CONCAT(e.Fname, ' ', e.Minit, '. ', e.Lname) AS Nome_Gerente
FROM PROJECT p
JOIN DEPARTMENT d ON p.Dnum = d.Dnumber
LEFT JOIN EMPLOYEE e ON d.Mgr_ssn = e.Ssn
ORDER BY p.Pname;

SELECT * FROM vw_projeto_depto_gerente;

CREATE OR REPLACE VIEW vw_emp_dependente_gerente AS
SELECT 
    e.Ssn,
    CONCAT(e.Fname, ' ', e.Minit, '. ', e.Lname) AS Empregado,
    e.Sex AS Sexo_Emp,
    d.Dependent_name AS Nome_Dependente,
    d.Sex AS Sexo_Dep,
    d.Relationship AS Parentesco,
    CASE 
        WHEN e.Ssn IN (SELECT Mgr_ssn FROM DEPARTMENT WHERE Mgr_ssn IS NOT NULL) 
        THEN 'Sim' 
        ELSE 'Não' 
    END AS Eh_Gerente
FROM EMPLOYEE e
INNER JOIN DEPENDENT d ON e.Ssn = d.Essn
ORDER BY Empregado, Nome_Dependente;

SELECT * FROM vw_emp_dependente_gerente LIMIT 15;

-- Usuário Gerente: acesso total
CREATE USER IF NOT EXISTS 'gerente'@'localhost' IDENTIFIED BY 'gerente123';
GRANT SELECT ON company.vw_emp_depto_local TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_depto_gerentes TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_projetos_mais_emp TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_projeto_depto_gerente TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_emp_dependente_gerente TO 'gerente'@'localhost';

-- Usuário Employee: acesso restrito
CREATE USER IF NOT EXISTS 'employee'@'localhost' IDENTIFIED BY 'emp123';
GRANT SELECT ON company.vw_emp_depto_local TO 'employee'@'localhost';
GRANT SELECT ON company.vw_projetos_mais_emp TO 'employee'@'localhost';
-- Propositalmente NÃO demos GRANT nas views 2, 4 e 5

FLUSH PRIVILEGES;

-- Mostra as permissões do gerente
SHOW GRANTS FOR 'gerente'@'localhost';

-- Teste: gerente consegue ver a view de gerentes
SELECT CURRENT_USER(), USER(); -- Mostra quem está logado
SELECT * FROM vw_depto_gerentes LIMIT 5;

-- Mostra as permissões do employee
SHOW GRANTS FOR 'employee'@'localhost';

-- Teste: employee NÃO consegue ver a view de gerentes
SELECT * FROM vw_depto_gerentes;