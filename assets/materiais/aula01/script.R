######################################################################
# Título:      Aula 01 - Primeiros Passos no R
# Disciplina:  CHS0037 - Análise Multivariada (PPGSis)
# Autor:       Yan Torres
# Data:        17/08/2026
######################################################################


# 1. Operações básicas -----------------------------------------------
# O R funciona como uma calculadora: escreva a expressão e rode a linha
# (Ctrl+Enter no RStudio) para ver o resultado no console.

2 + 2
100 * (45 + 2)


# 2. Criando objetos ---------------------------------------------------
# O operador de atribuição é " <- " (não "="). Ele guarda um valor
# dentro de um nome, que passa a existir no seu Environment.
#
# Cuidado: atribuir um novo valor a um nome que já existe SOBRESCREVE
# o valor anterior, sem aviso.

frutas <- "banana"
frutas <- c("banana", "acerola", "goiaba")   # sobrescreveu o valor acima

peso <- 15
peso <- c(15, 8, 7)                           # sobrescreveu o valor acima

frutas
peso


# 3. Funções e documentação --------------------------------------------
# Toda função no R segue a estrutura: nomedafuncao(parametros)
# Para consultar a documentação de qualquer função, use "?".

class(frutas)   # tipo do objeto: character
class(peso)     # tipo do objeto: numeric

str(frutas)     # estrutura resumida do objeto

?class          # abre a página de ajuda da função class()


# 4. Criando um data frame -----------------------------------------
# Um data frame junta vetores de mesmo tamanho em formato de tabela,
# cada vetor virando uma coluna.

df <- data.frame(frutas, peso)
df

df$frutas   # acessa só a coluna "frutas"
df$peso     # acessa só a coluna "peso"


# 5. Manipulando colunas -------------------------------------------
# Operações matemáticas em uma coluna geram um novo vetor
# se quiser guardar o resultado, é preciso atribuí-lo a um objeto.

df$peso * 1000       # só exibe o resultado, não altera "df"
log10(df$peso)       # idem

log_peso <- log10(df$peso)   # agora sim: guarda o resultado
log_peso

df_log <- cbind(df, log_peso)   # junta a nova coluna ao data frame
df_log


# 6. Limpando o ambiente -----------------------------------------------
# Boa prática: remova objetos que não vai mais usar, para manter o
# Environment organizado. Faça isso só quando tiver certeza de que
# não precisará mais do objeto no restante do script.

rm(frutas)
