# Descriptive Statistics Basics

Projeto introdutório em **R** para exploração estatística de uma base tabular com variáveis categóricas e numéricas. Transforma uma planilha bruta em um conjunto mínimo de indicadores descritivos e visualizações iniciais.

## Problema resolvido

Mostra como partir de uma planilha e chegar rapidamente a tabelas de frequência, um resumo numérico e gráficos básicos que permitem entender a base antes de qualquer modelagem.

## O que o script entrega

- tabelas de frequência para variáveis categóricas (estado civil, grau de instrução, região, número de filhos);
- resumo numérico com média, mediana, variância e desvio padrão (idade, salário, número de filhos);
- gráficos de apoio: barras, histograma e boxplot.

## Stack

- R (>= 4.0)
- readxl

## Estrutura

```text
descriptive-statistics-basics/
├── README.md
├── packages.R
├── data/
│   └── raw/
│       ├── descriptive_statistics_tables.xlsx   # base de entrada (aba "Tabela 1.1")
│       └── excel_formulas.txt                   # anotações de fórmulas de apoio
├── outputs/                                     # resultados gerados
└── src/
    └── descriptive_statistics.R
```

## Dados

A base de entrada (`data/raw/descriptive_statistics_tables.xlsx`, aba `Tabela 1.1`) já
acompanha o projeto e é versionada — não é necessário baixar nada. O script normaliza
os nomes das colunas ao carregar (de forma idêntica em qualquer sistema e locale) e
interrompe a execução com uma mensagem clara se faltar alguma coluna esperada.

A base tem 36 linhas. A coluna `Nº de filhos` está vazia em 16 delas, exatamente as dos
solteiros:

- no `numeric_summary.csv`, os ausentes são **excluídos**, não contados como zero. A média de
  filhos (1,65) vale, portanto, só para os 20 casados. As colunas `n` e `missing` mostram
  quantos valores entraram e quantos faltavam;
- no `numero_filhos_frequency.csv`, os ausentes aparecem na linha `NA` e os percentuais são
  sobre as 36 linhas.

Variância e desvio padrão são amostrais (denominador n − 1).

## Como executar

Execute a partir da **raiz do projeto** (o script resolve `packages.R`, `data/` e `outputs/`
por caminho relativo):

```bash
Rscript src/descriptive_statistics.R
```

O `packages.R` instala automaticamente os pacotes ausentes (`readxl`) a partir do CRAN.

## Resultado esperado

Arquivos gerados em `outputs/`:

- `estado_civil_frequency.csv`, `grau_instrucao_frequency.csv`, `regiao_procedencia_frequency.csv`, `numero_filhos_frequency.csv` — tabelas de frequência;
- `numeric_summary.csv` — resumo numérico;
- `estado_civil_barplot.png`, `idade_histogram.png`, `salario_boxplot.png` — gráficos.

## Licença

Código sob a [licença MIT](LICENSE). Dados, enunciados e outros materiais de terceiros seguem os termos de origem.
