# Desafio DIO - Personalizando Acessos e Automatizando Ações no MySQL

Repositório com a solução completa do desafio de Banco de Dados da DIO, contendo modelagem, triggers, views, stored procedures e controle de acesso para os cenários **Company** e **E-commerce**.

**Autor:** Fábio da Silva Martins  
**LinkedIn:** [www.linkedin.com/in/fabio-da-silva-martins-0171711b4](https://www.linkedin.com/in/fabio-da-silva-martins-0171711b4)  
**GitHub:** [https://github.com/fabioeritamesquitamartins-droid](https://github.com/fabioeritamesquitamartins-droid)

---

## 📁 Estrutura do Repositório

```
Desafio de projeto - Personalizando Acessos e Automatizando ações no MySQL/
│
├── README.md
│
├── cenários em sql/
│   ├── cenario1_company_completo.sql
│   └── ecommerce_dio.sql
│
├── Prints Company/
│   ├── 01_estrutura_banco_company_tabelas_views.png
│   ├── 01_view_emp_depto_local_resultado.png
│   ├── 02_permissoes_show_grants_gerente_employee.png
│   ├── 02_view_depto_gerentes_resultado.png
│   ├── 03_teste_acesso_view_gerentes_estrutura.png
│   ├── 03_view_projetos_mais_emp_resultado.png
│   ├── 04_view_projeto_depto_gerente_resultado.png
│   ├── 05_view_emp_dependente_gerente_resultado.png
│   ├── 07a_criacao_usuarios_permissoes.png
│   ├── 07b_teste_usuario_gerente_ok.png
│   └── 07c_teste_usuario_employee_erro.png
│
└── Prints E-Commerce/
    ├── 01_estrutura_tabelas_ecommerce.png
    ├── 02_indices_ecommerce.png
    ├── 03_triggers_ecommerce.png
    ├── 04_teste_trigger_baixa_estoque_ecommerce.png
    ├── 04_teste_trigger_uk_constraint_ecommerce.png
    ├── 05_view_produtos_mais_vendidos_ecommerce.png
    ├── 06_view_clientes_top_faturamento_ecommerce.png
    ├── 07_view_faturamento_mensal_ecommerce.png
    ├── 08_procedures_ecommerce.png
    ├── 09_teste_procedure_ecommerce.png
    └── 09a_teste_procedure_ecommerce.png
```

---

## 📊 Cenário 1: Company - Gestão de Funcionários e Controle de Acesso

Banco de dados para gerenciamento organizacional com foco em consultas analíticas e implementação de controle de acesso por perfil usando `CREATE USER` e `GRANT`.

### 1.1 Modelagem e Views Analíticas

**Print:** `Prints Company/01_estrutura_banco_company_tabelas_views.png`  
Estrutura do banco `company` com as tabelas `EMPLOYEE`, `DEPARTMENT`, `PROJECT`, `WORKS_ON`, `DEPT_LOCATIONS` e `DEPENDENT`, e as 5 views criadas.

**Print:** `Prints Company/01_view_emp_depto_local_resultado.png`  
View `vw_emp_depto_local` - Exibe número de funcionários por departamento e localidade usando `COUNT` e `GROUP BY`.

**Print:** `Prints Company/02_view_depto_gerentes_resultado.png`  
View `vw_depto_gerentes` - Lista todos os departamentos e seus respectivos gerentes com `JOIN` entre `DEPARTMENT` e `EMPLOYEE`.

**Print:** `Prints Company/03_view_projetos_mais_emp_resultado.png`  
View `vw_projetos_mais_emp` - Identifica projetos com maior número de colaboradores usando `COUNT` em `WORKS_ON` ordenado `DESC`.

**Print:** `Prints Company/04_view_projeto_depto_gerente_resultado.png`  
View `vw_projeto_depto_gerente` - Relaciona projetos aos departamentos e gerentes responsáveis com `JOIN` triplo.

**Print:** `Prints Company/05_view_emp_dependente_gerente_resultado.png`  
View `vw_emp_dependente_gerente` - Lista empregados que possuem dependentes e indica se também são gerentes com `CASE WHEN`.

### 1.2 Controle de Acesso e Segurança

**Print:** `Prints Company/07a_criacao_usuarios_permissoes.png`  
Criação de 2 usuários com `CREATE USER` e definição de permissões com `GRANT`:
- `gerente@localhost` - `SELECT` em todas as 5 views
- `employee@localhost` - `SELECT` restrito em 2 views

**Print:** `Prints Company/02_permissoes_show_grants_gerente_employee.png`  
Comprovação das permissões dos usuários `gerente` e `employee` usando `SHOW GRANTS`.

**Print:** `Prints Company/07b_teste_usuario_gerente_ok.png`  
Teste: Usuário `gerente` acessa a view com dados de gerentes sem restrições.

**Print:** `Prints Company/07c_teste_usuario_employee_erro.png`  
Teste de segurança: Usuário `employee` recebe `Error 1142: SELECT command denied` ao tentar acessar view restrita, comprovando o `GRANT`.

**Print:** `Prints Company/03_teste_acesso_view_gerentes_estrutura.png`  
Estrutura da view `vw_depto_gerentes` validada no teste de acesso.

---

## 🛒 Cenário 2: E-commerce - Vendas e Estoque Automatizado

Sistema completo de e-commerce com automação de estoque via triggers, views para BI e stored procedures para operações CRUD.

### 2.1 Modelagem e Índices

**Print:** `Prints E-Commerce/01_estrutura_tabelas_ecommerce.png`  
Estrutura das tabelas `produto`, `cliente`, `pedido` e `item_pedido` com chaves estrangeiras garantindo integridade referencial.

**Print:** `Prints E-Commerce/02_indices_ecommerce.png`  
Índices criados para otimização de consultas, incluindo `UNIQUE KEY uk_pedido_produto` na tabela `item_pedido`.

### 2.2 Triggers e Regras de Negócio

**Print:** `Prints E-Commerce/03_triggers_ecommerce.png`  
Implementação de 3 triggers para controle automático de estoque: `trg_item_pedido_insert`, `trg_item_pedido_update` e `trg_item_pedido_delete`.

**Print:** `Prints E-Commerce/04_teste_trigger_baixa_estoque_ecommerce.png`  
Teste do trigger de baixa de estoque no `INSERT` de itens do pedido.

**Print:** `Prints E-Commerce/04_teste_trigger_uk_constraint_ecommerce.png`  
Teste validando 2 regras de negócio:
1. Erro `1062 Duplicate entry` comprova `UNIQUE KEY` impedindo produto duplicado no mesmo pedido.
2. Erro `1265 Data truncated` identificou que coluna `status` usa `ENUM('PENDENTE','PAGO','ENVIADO')`.

### 2.3 Views Analíticas

**Print:** `Prints E-Commerce/05_view_produtos_mais_vendidos_ecommerce.png`  
View `vw_produtos_mais_vendidos` - Ranking dos 5 produtos mais vendidos considerando apenas `status = 'ENVIADO'`. Usa `JOIN` triplo, `SUM` e `GROUP BY`.

**Print:** `Prints E-Commerce/06_view_clientes_top_faturamento_ecommerce.png`  
View `vw_clientes_top_faturamento` - Top clientes por valor total gasto usando `COUNT DISTINCT` e `ROUND(SUM())`.

**Print:** `Prints E-Commerce/07_view_faturamento_mensal_ecommerce.png`  
View `vw_faturamento_mensal` - Faturamento consolidado por mês/ano com `DATE_FORMAT`, `SUM` e `GROUP BY`.

### 2.4 Stored Procedures

**Print:** `Prints E-Commerce/08_procedures_ecommerce.png`  
Procedure `sp_gerenciar_produto` criada para operações CRUD centralizadas na tabela `produto`. Usa parâmetro `p_opcao INT`: 1=INSERIR, 2=ATUALIZAR, 3=DELETAR.

**Print:** `Prints E-Commerce/09_teste_procedure_ecommerce.png`  
Teste de execução: `CALL sp_gerenciar_produto(1, NULL, 'Teclado Mecânico RGB', 299.90, 25, 1)`. Validação com `SELECT COUNT(*)` antes/depois comprovou a inserção.

**Print:** `Prints E-Commerce/09a_teste_procedure_ecommerce.png`  
Validação adicional da procedure com consulta do produto inserido via `ORDER BY id_produto DESC`.

---

## 🛠 Tecnologias Utilizadas

- **SGBD:** MySQL 8.0
- **IDE:** DBeaver / MySQL Workbench
- **Versionamento:** Git e GitHub
- **Conceitos:** Modelagem Relacional, Normalização, Triggers, Views, Stored Procedures, Índices, Constraints, GRANT/REVOKE, Funções de Agregação, CASE WHEN

## 🚀 Como Executar

1. Clone este repositório
2. Abra os arquivos da pasta `cenários em sql/` no DBeaver ou MySQL Workbench
3. Execute `cenario1_company_completo.sql` e `ecommerce_dio.sql`
4. Os prints nas pastas `Prints Company` e `Prints E-Commerce` comprovam cada requisito

## ✅ Requisitos Atendidos

**Cenário 1 - Company:**
- [x] Banco modelado com 6 tabelas e populado
- [x] 5 views analíticas criadas e testadas
- [x] Controle de acesso com 2 perfis usando GRANT
- [x] Teste de segurança validando Error 1142

**Cenário 2 - E-commerce:**
- [x] 3 triggers de controle de estoque AFTER INSERT/UPDATE/DELETE
- [x] 3 views de relatórios gerenciais com agregações
- [x] 1 stored procedure com parâmetro de controle
- [x] Regras de negócio com UNIQUE KEY e ENUM
- [x] Debug de constraints documentado

---

**Desenvolvido por:** Fábio da Silva Martins  
**Projeto:** Bootcamp DIO - Banco de Dados  
**Data:** Maio/2026

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/fabio-da-silva-martins-0171711b4)
[![GitHub](https://img.shields.io/badge/GitHub-100000?style=for-the-badge&logo=github&logoColor=white)](https://github.com/fabioeritamesquitamartins-droid)
