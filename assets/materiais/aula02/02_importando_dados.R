######################################################################
# Título:      Aula 02 - Importando e Manipulando Dados
# Disciplina:  CHS0037 - Análise Multivariada (PPGSis)
# Autor:       Yan Torres
# Data:        18/08/2026
######################################################################

# Atalhos úteis -----------------------------------------------------
# Inserir Tópico       - Ctrl + Shift + R
# Limpar o console     - Ctrl + L
# Escrever pipe (%>%)  - Ctrl + Shift + M


# 1. Instalando e carregando pacotes ---------------------------------
# install.packages() só precisa rodar UMA VEZ por computador (por isso
# fica comentado abaixo). library() precisa rodar toda vez que você
# abre uma nova sessão do R.

# install.packages("tidyverse")   # Conjunto de funções para manipulação e visualização de dados
# install.packages("readxl")      # Ler arquivos do Excel
# install.packages("writexl")     # Gravar arquivos em Excel
# install.packages("devtools")    # Ferramenta para baixar pacotes fora do CRAN
# devtools::install_github("paternogbc/ecodados")  # Pacote do livro Análises Ecológicas no R
# (install_github precisa do devtools:: na frente, ou de devtools já carregado antes)

library(tidyverse)
library(readxl)
library(writexl)
library(devtools)
library(ecodados)


# 2. Importando dados de dentro do R ---------------------------------
# Vários pacotes trazem datasets prontos para prática - data() mostra
# a lista de datasets disponíveis nos pacotes carregados.

data()                  # Lista datasets disponíveis
data(iris)               # Carrega o dataset "iris" no Environment
dados_iris <- iris       # Copia para um nome mais descritivo
rm(iris)                 # Remove o objeto original (evita nome duplicado)

# Função do R base (dados brutos + resumo estatístico)
iris
summary(iris)

# Função do tidyverse (dados em formato tibble, mais fácil de ler)
dados_iris_tv <- as_tibble(dados_iris)
dados_iris_tv
glimpse(dados_iris_tv)   # Prévia da tabela em outro formato (útil quando o dataset é grande)


# 3. Importando dados de fora do R ------------------------------------
# Cada formato de arquivo tem sua função de leitura correspondente.
# Confira sempre se o caminho ("01_dados_brutos/...") bate com a
# estrutura de pastas do seu projeto.

roedores <- read_csv("01_dados_brutos/combined.csv")                                 # Arquivo separado por vírgula
insetos  <- read_tsv("01_dados_brutos/insetos.txt")                                  # Arquivo separado por tabulação
pinguins <- read_xlsx("01_dados_brutos/morfo_pinguins.xlsx", sheet = "dados_totais") # Planilha específica de um Excel


# 4. Explorando os dados ------------------------------------------------
dados_iris_tv

# distinct() e unique() fazem a mesma coisa (retornam valores únicos),
# mas unique() funciona em vetores soltos, enquanto distinct() funciona
# dentro do fluxo do tidyverse (colunas de tibbles).
?distinct

unique(dados_iris$Species)
unique(roedores$species_id)
length(unique(roedores$species_id))   # Quantas espécies diferentes existem


# 5. Praticando o pipe (%>%) ---------------------------------------------
# O pipe encadeia funções, passando o resultado de uma etapa como
# entrada da próxima - facilita ler o código "de cima para baixo".

1:100                    # Intervalo de 1 a 100
sum(1:100)                # Soma do intervalo
log(sum(1:100))           # Logaritmo da soma
exp(log(sum(1:100)))      # Exponencial do logaritmo da soma (volta ao valor original)

# A mesma sequência de operações acima, escrita com pipe:
1:100 %>%
  sum() %>%
  log() %>%
  exp()

# Contando espécies únicas com pipe
dados_iris_tv %>%
  distinct(Species)

roedores %>%
  distinct(species_id)

# Quantos indivíduos por espécie?
roedores %>%
  group_by(species_id) %>%   # Agrupa as linhas por espécie
  count() %>%                 # Conta quantas linhas existem em cada grupo
  arrange(desc(n)) %>%        # Ordena do mais frequente para o menos frequente
  print(n = Inf)               # Mostra todas as linhas (não só as 10 primeiras)

# Exercício - praticando o pipe com outras funções
1:100 %>%
  cumsum() %>%    # Soma acumulada (cada valor é a soma de tudo até ali)
  log10()

set.seed(42)         # Fixa a semente aleatória, para o resultado ser sempre igual
rnorm(100) %>%        # 100 números aleatórios de uma distribuição normal
  abs() %>%            # Valor absoluto (remove sinais negativos)
  sqrt() %>%           # Raiz quadrada
  sum()

set.seed(42)
sample(1:10, 10000, rep = TRUE) %>%   # Sorteia 10.000 números de 1 a 10, com reposição
  sort() %>%
  sum()


# 6. Indexação ------------------------------------------------------------
# Notação [linha, coluna]. Deixar um dos lados vazio significa
# "todas as linhas" ou "todas as colunas".

dados_iris_tv[2, 3]   # Valor exato - linha 2, coluna 3
dados_iris_tv[2, ]    # Todas as colunas da linha 2
dados_iris_tv[, 2]    # Todas as linhas da coluna 2


# 7. Filtrando com operadores lógicos --------------------------------------
summary(dados_iris_tv)

dados_iris_tv %>%
  filter(Sepal.Length > 6)

# & exige que as DUAS condições sejam verdadeiras ao mesmo tempo
dados_iris_tv %>%
  filter(Sepal.Length >= 6 & Petal.Width < 3)

# | exige que PELO MENOS UMA condição seja verdadeira
dados_iris_tv %>%
  filter(Sepal.Length > 6 | Petal.Width < 3)

# ==  significa "igual a"
dados_iris_tv %>%
  filter(Species == "setosa")

# !=  significa "diferente de"
dados_iris_tv %>%
  filter(Species != "setosa")

# Duas categorias específicas de uma vez
dados_iris_tv %>%
  filter(Species == "versicolor" | Species == "virginica")

# Filtros podem ser encadeados com outras funções do pipe
dados_iris_tv %>%
  filter(Sepal.Length > 6) %>%
  distinct(Species)


# 8. Exercício - roedores ---------------------------------------------------
glimpse(roedores)

# 8.1 Criar um objeto (dataset) com os anos de 1977 a 1987
range(roedores$year)          # Confirma o intervalo de anos disponível no dataset
lista_anos <- 1977:1987

# %in% verifica se cada valor está dentro do vetor - mesmo resultado do
# filtro com >= e <= abaixo, mas mais direto quando já se tem uma lista
roedores %>%
  filter(year >= 1977 & year <= 1987)

dataset_77_87 <- roedores %>%
  filter(year %in% lista_anos)

# 8.2 Dimensões desse novo dataset (linhas e colunas)
dataset_77_87
dim(dataset_77_87)

# 8.3 Filtrar o gênero Dipodomys e ver quais espécies ele tem
dataset_77_87 %>%
  filter(genus == "Dipodomys") %>%
  distinct(species)

dataset_77_87 %>%
  filter(genus == "Dipodomys") %>%
  count(species) %>%
  arrange(-n)
