# 🗄️ TechMart Corporate Systems (`db_techmart`)

Projeto completo de modelagem, implementação, automação e administração de banco de dados relacional desenvolvido no **MySQL Workbench** como Avaliação Somativa da Unidade Curricular de **Banco de Dados Relacionais** (Metodologia SENAI de Educação Profissional - MSEP).

---

## 📋 Sobre o Projeto

A **TechMart Corporate Systems** é uma rede nacional de tecnologia e equipamentos corporativos em expansão que precisava centralizar suas operações, substituindo planilhas isoladas por um banco de dados relacional robusto e normalizado. 

O sistema **`db_techmart`** foi projetado para resolver gargalos críticos de negócio, como:
* Vendas realizadas sem saldo disponível em estoque;
* Duplicidade no cadastro de clientes e categorias;
* Falta de rastreabilidade entre vendas, filiais, colaboradores e hierarquia de supervisão;
* Ausência de controle de acesso por perfil e falta de rotina de backup e recuperação.

---

## 📂 Estrutura do Repositório

O projeto está dividido em 4 scripts SQL numerados, refletindo a evolução sequencial das 3 Sprints de desenvolvimento:

```text
📦 techmart-db
 ┣ 📜 01_sprint1_ddl.sql              # Estrutura física do banco (DDL) normalizada na 3FN
 ┣ 📜 02_sprint2_dml_dql.sql          # Carga de dados (DML) e 10 relatórios gerenciais (DQL)
 ┣ 📜 03_sprint3_automacao_dcl.sql    # Procedures, Functions, Triggers e Controle de Acesso (DCL)
 ┗ 📜 04_backup_db_techmart_full.sql  # Dump completo (estrutura, dados, rotinas e gatilhos)
```

---

## 🚀 Detalhamento das Sprints

### 🔹 Sprint 1: Modelagem 3FN e Estrutura Física (`01_sprint1_ddl.sql`)
* Criação do banco de dados `db_techmart` e suas **10 tabelas** normalizadas até a 3ª Forma Normal (3FN).
* Definição de chaves primárias (`PRIMARY KEY`), chaves estrangeiras (`FOREIGN KEY`), restrições de unicidade (`UNIQUE`), valores padrão (`DEFAULT`) e auto-relacionamento de supervisão na tabela de colaboradores.

### 🔹 Sprint 2: Carga de Dados e Inteligência de Negócio (`02_sprint2_dml_dql.sql`)
* **DML:** População inicial das tabelas respeitando rigorosamente a hierarquia de integridade referencial (sem desabilitar `FOREIGN_KEY_CHECKS`).
* **DQL:** Resolução de **10 demandas gerenciais** para a diretoria utilizando junções (`INNER`, `LEFT`, `SELF JOIN`), agrupamentos (`GROUP BY`, `HAVING`), uniões (`UNION`) e subconsultas.

### 🔹 Sprint 3: Automação, Segurança e Contingência (`03_sprint3_automacao_dcl.sql` & `04_backup_db_techmart_full.sql`)
* **Stored Procedure (`sp_aplicar_desconto_categoria`):** Aplicação automatizada de campanhas promocionais por categoria.
* **User-Defined Function (`fn_classificar_fidelidade_cliente`):** Classificação dinâmica do perfil de fidelidade dos clientes.
* **Triggers:** 3 gatilhos (`BEFORE INSERT`, `AFTER INSERT` e `AFTER DELETE`) para bloqueio de vendas sem estoque e atualização automática do valor total dos pedidos.
* **Segurança (DCL):** Criação de usuários (`admin_dba`, `gerente_comercial` e `operador_pdv`) aplicando o princípio do privilégio mínimo (`GRANT` e `REVOKE`).
* **Contingência:** Backup lógico completo incluindo tabelas, dados, rotinas e gatilhos.

---

## 🧠 Competências e Aprendizados Aplicados

Durante o desenvolvimento deste projeto, foram aplicadas na prática competências técnicas e profissionais de administração de bancos de dados:

* **Modelagem e Arquitetura (DDL):** Tradução de regras de negócio textuais para um modelo físico normalizado (até a **3ª Forma Normal**), garantindo integridade referencial (`PK`, `FK`, `UNIQUE`, `NOT NULL`, `DEFAULT`) e modelando hierarquias por meio de **auto-relacionamento**.
* **Manipulação e Inteligência de Dados (DML & DQL):** Carga segura respeitando dependências entre tabelas pai e filha, além da construção de consultas analíticas avançadas com `INNER/LEFT/RIGHT/SELF JOIN`, `GROUP BY`, `HAVING`, `UNION` e subconsultas (`IN`, `EXISTS`, `NOT EXISTS`, *CTEs*).
* **Programação no SGBD:** Desenvolvimento de *Stored Procedures*, *User-Defined Functions (UDFs)* e *Triggers* (`BEFORE`/`AFTER`, `NEW`, `OLD`, `SIGNAL`) com controle de delimitadores (`DELIMITER`) para blindagem de estoque e automação de regras comerciais.
* **Segurança e Contingência (DCL):** Aplicação do princípio do privilégio mínimo na gestão de acessos (`CREATE USER`, `GRANT`, `REVOKE`) e execução de rotinas completas de backup lógico e restauração (*Disaster Recovery*).
* **Boas Práticas e Documentação:** Organização modular em Sprints, padronização de cabeçalhos, criação de scripts de teste comentados e auditoria preventiva de integridade.

---

## ⚙️ Como Executar no MySQL Workbench

Para testar e homologar o banco de dados localmente, execute os scripts no **MySQL Workbench** seguindo **rigorosamente a ordem abaixo** *(ativar as triggers antes da carga inicial duplicaria os totais dos pedidos históricos)*:

1. Abra sua conexão local no **MySQL Workbench**.
2. **Criar a estrutura:** Abra o arquivo `01_sprint1_ddl.sql` (`File > Open SQL Script...`) e execute o script inteiro clicando no ícone de raio (⚡) sem selecionar linhas.
3. **Popular e consultar:** Abra e execute o arquivo `02_sprint2_dml_dql.sql` por completo para inserir os dados e visualizar os 10 relatórios nas abas de resultado.
4. **Ativar regras e permissões:** Abra e execute o arquivo `03_sprint3_automacao_dcl.sql` para criar a Procedure, a Function, as Triggers e os perfis de usuários.

### 📦 Restauração via Backup Completo (`04_backup_db_techmart_full.sql`)
Caso prefira restaurar o ambiente pronto diretamente pelo arquivo de contingência no Workbench:
1. No menu superior, acesse **Server > Data Import**.
2. Selecione a opção **Import from Self-Contained File** e aponte para o arquivo `04_backup_db_techmart_full.sql`.
3. Clique em **Start Import**.

*(Para gerar um novo backup completo pelo Workbench, acesse **Server > Data Export**, selecione o schema `db_techmart`, marque as opções **Dump Stored Procedures and Functions** e **Dump Triggers**, escolha **Export to Self-Contained File** e clique em **Start Export**).*

---

## 🛠️ Tecnologias Utilizadas

* **SGBD:** MySQL
* **Ferramenta de Desenvolvimento e Administração:** MySQL Workbench
* **Linguagem:** SQL (DDL, DML, DQL, DCL)

---

## 👤 Autor

**Leonardo Correia Damasceno**  
*Estudante de Desenvolvimento / Banco de Dados Relacionais — SENAI*
