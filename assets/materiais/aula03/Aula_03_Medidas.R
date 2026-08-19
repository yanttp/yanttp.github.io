# ==============================================================================
# CHS0037 - Análise Multivariada e sua Aplicação em Sistemática e Conservação
# Aula 03 - Medidas descritivas
# Script espelho (versão anotada do professor)
# Autor: Yan Torres
# ------------------------------------------------------------------------------
# OBS: este script é material de referência (espelho) para consulta e reuso de
# código, não um pipeline pensado para rodar do início ao fim de uma vez.
# A parte de manipulação de dados (dplyr/tidyr/stringr/forcats/janitor) está
# em arquivo separado: Espelho_Manipulacao_Dados.R
# ==============================================================================


# 1. Pacotes ------------------------------------------------------------------

library(tidyverse)
library(readxl)
library(writexl)
library(janitor)


# 2. Dados ----------------------------------------------------------------------

## 2.1 Morfometria de pinguins (planilha filtrada)
dados <- read_xlsx("2. Filtered Data/morfo_pinguins.xlsx",
                    sheet = "Morfometria_pinguins")
dados_clean <- dados |>
  clean_names() |>
  drop_na(body_mass_kg)   # remove NAs da coluna de interesse antes de resumir

## 2.2 Pinguins (pacote palmerpenguins, usado no resumo por grupo)
penguins <- palmerpenguins::penguins

## 2.3 Roedores (usado no exercício)
roedores <- read_csv("1 . Raw Data/combined.csv")


# 3. Salvando outputs --------------------------------------------------------------
# Exemplos de uso (ajustar caminho/objeto antes de rodar):
# writexl::write_xlsx(dados_clean, "3. Output Data/dados_clean.xlsx")
# write_tsv(dados_clean, "3. Output Data/dados_clean.tsv")
# write_delim(dados_clean, "3. Output Data/dados_clean.csv", delim = ";")


# 4. Estatística descritiva ---------------------------------------------------------

## Média
mean(dados_clean$body_mass_kg)
dados_clean |> pull(body_mass_kg) |> mean()

## Desvio-padrão
sd(dados_clean$body_mass_kg)
dados_clean |> pull(body_mass_kg) |> sd()

## Coeficiente de variação (CV)
(sd(dados_clean$body_mass_kg) / mean(dados_clean$body_mass_kg)) * 100

## Mediana
median(dados_clean$body_mass_kg)
dados_clean |> pull(body_mass_kg) |> median()

## Quartis
quantile(dados_clean$body_mass_kg)

## Resumo por grupo com summarise
penguins_summarise <- penguins |>
  group_by(species) |>
  summarize(body_mass_g_mean = mean(body_mass_g, na.rm = TRUE),
            body_mass_g_sd   = sd(body_mass_g, na.rm = TRUE))
penguins_summarise


# 5. Exercícios: roedores ------------------------------------------------------------

glimpse(roedores)

## Transformar colunas de texto em fator
roedores <- roedores |>
  mutate(across(where(is.character), as.factor))

glimpse(roedores)

roedores |>
  pull(plot_type) |>
  levels()

roedores |>
  pull(species_id) |>
  levels()

## Reordenar níveis por frequência
roedores <- roedores |>
  mutate(species_id = fct_infreq(species_id))

roedores |>
  pull(species_id) |>
  levels()
