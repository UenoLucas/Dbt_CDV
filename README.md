# Teste técnico de Engenharia de Dados · Clube do Valor

Projeto dbt Core com DuckDB para transformar de dados de corretora fictícia

## Pré-requisitos

- Para execução local, o ambiente validado usou Python 3.10 com `venv` e `pip`.
- Acesso ao PyPI para instalar as dependências na primeira execução. O `requirements.txt` define as versões do dbt Core, do adaptador dbt-duckdb e do DuckDB.
- Docker para contrução das imagens, caso use a alternativa Docker para o dbt ou o painel opcional do Rill.

O DuckDB funciona como um arquivo local. A execução do pipeline dispensa um servidor de banco de dados e credenciais.

## Como executar

Em um terminal Bash, entre na pasta do projeto dbt a partir da raiz do repositório. Todos os comandos abaixo partem de `teste_cdv/`.

```bash
cd teste_cdv
```

### Execução local

```bash
python_cmd=
for candidate in python3 python; do
  if command -v "$candidate" >/dev/null 2>&1 &&
     "$candidate" -c 'import sys; sys.exit(sys.version_info.major != 3)' 2>/dev/null; then
    python_cmd="$candidate"
    break
  fi
done

if [[ -z "$python_cmd" ]]; then
  echo 'Python 3 não encontrado no PATH. Instale o Python 3 e tente novamente.' >&2
else
  "$python_cmd" -m venv .venv &&
  source .venv/bin/activate &&
  python -m pip install -r requirements.txt &&
  dbt seed --profiles-dir . &&
  dbt run --profiles-dir . &&
  dbt test --profiles-dir .
fi
```

### Alternativa com Docker

Se o ambiente local estiver indisponível ou apresentar incompatibilidade, execute o bloco abaixo. A imagem inclui Python 3.10 e as dependências do projeto.

```bash
docker build -t teste-cdv . &&
docker run --rm -v "$PWD:/app" teste-cdv seed --profiles-dir . &&
docker run --rm -v "$PWD:/app" teste-cdv run --profiles-dir . &&
docker run --rm -v "$PWD:/app" teste-cdv test --profiles-dir .
```

A montagem da pasta mantém `cdv.duckdb` no projeto. Os artefatos de execução do dbt ficam em `/tmp/dbt-target` dentro de cada container, com um cache separado do ambiente local.

## Visualizar a documentação no navegador

Depois de executar o pipeline localmente, rode os comandos abaixo na pasta do projeto, com a `.venv` ativada. O primeiro gera a documentação e o segundo inicia o servidor local.

```bash
dbt docs generate --profiles-dir . &&
dbt docs serve --profiles-dir . --host 127.0.0.1 --port 8081
```

Abra [a documentação do dbt](http://127.0.0.1:8081) para consultar as descrições dos modelos e das colunas e explorar o grafo de dependências.

## Modelos

- **Seeds.** CSVs originais de transações e registros de clientes da corretora.
- **Staging.** Padroniza e faz a tipagem dos dados. Entre cadastros repetidos, prioriza o registro com cidade preenchida. Transações com IDs distintos permanecem separadas.
- **Intermediate.** Uso de `INNER JOIN` porque toda transação válida deve estar associada a um cliente cadastrado. O teste `relationships` verifica a correspondência no staging e sinaliza IDs que seriam descartados na junção. Compras recebem sinal positivo e vendas recebem sinal negativo.
- **Marts.** Um fact de transações com registro único utilizando materialização incremental. A dimension é para informações de clientes. E duas consultas analíticas: 1 - Posição de cada cliente. 2 - Volume mensal de transações. 

## Qualidade dos dados

O `dbt test` sinaliza dados conhecidos com severidade de aviso. O seed de transações tem um cliente ausente, e o de clientes tem dois IDs repetidos. O teste singular `assert_no_negative_position` também gera um aviso e retorna os registros que tem compatibilidade com o filtro.

## Painel com Rill (Opcional)

Com o Docker em execução e o pipeline dbt concluído, rode o bloco abaixo na pasta `teste_cdv`, onde estão o arquivo `cdv.duckdb` e o diretório `rill/`.

```bash
(
rill_data_dir=$(mktemp -d "$PWD/.rill-data.XXXXXX") || exit 1
trap 'rm -f -- "$rill_data_dir/cdv.duckdb"; rmdir -- "$rill_data_dir"' EXIT
cp cdv.duckdb "$rill_data_dir/cdv.duckdb" &&
docker build -t teste-cdv-rill ./rill &&
docker run --rm -p 127.0.0.1:9009:9009 \
  -v "$rill_data_dir:/data:ro" teste-cdv-rill
)
```

Abra o [Rill no navegador](http://localhost:9009) e escolha um painel.

- **Carteira de clientes** mostra as ações compradas e vendidas, a quantidade líquida e o valor líquido negociado por cliente e ativo.
- **Volume mensal negociado** usa o mart `mart_monthly_trading_volume` para mostrar o total de operações, a quantidade negociada e o volume financeiro por mês
