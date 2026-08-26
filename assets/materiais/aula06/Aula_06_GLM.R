# TÍTULO:        Aula 06 - Modelos Lineares Generalizados (GLM)
# AUTOR:         Yan Torres
# PROJETO:       Disciplina Multivariada (CHS0037)
# DATA CRIAÇÃO:  2026-08-25
# ÚLTIMA EDIÇÃO: AAAA-MM-DD
# ------------------------------------------------------------------------------


# 1. Carregando pacotes -----------------------------------------------------
# rode as linhas abaixo se algum pacote não estiver instalado
# install.packages("NOME_DO_PACOTE")
# install.packages("piecewiseSEM")
# install.packages("bbmle")

library(tidyverse)
library(ecodados)
library(MASS)         # glm.nb()
library(DHARMa)       # simulateResiduals(), testDispersion(), testZeroInflation()
library(visdat)       # vis_miss()
library(piecewiseSEM) # rsquared()
library(bbmle)        # AICctab()


# 2. Importando dados ---------------------------------------------------------

fragmentos <- ecodados::fragmentos
lagartos   <- ecodados::lagartos


# 3. GLM - Contagem (Poisson / Binomial Negativa) --------------------------------

glimpse(fragmentos)

ggplot(data = fragmentos, aes(x = dfrag, y = Riqueza_obs)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm")
hist(fragmentos$Riqueza_obs)

mod_pois <- glm(Riqueza_obs ~ dfrag, family = poisson(link = "log"), data = fragmentos)

# Diagnóstico do modelo (ver se não ficou estranho demais...)
x11()
# Indicou super dispersão (overdispersion)
simulation_output <- simulateResiduals(fittedModel = mod_pois, plot = TRUE)
# Investigando
testDispersion(mod_pois)
testZeroInflation(mod_pois)

# Vamos dizer que o modelo deu certo e vamos olhar os resultados
piecewiseSEM::rsquared(mod_pois)
summary(mod_pois)

# Como a Poisson deu errado, alternativas a ela são: Binomial Negativa e Quasi-Poisson
mod_nb <- glm.nb(Riqueza_obs ~ dfrag, data = fragmentos)

# Diagnóstico
simulation_output <- simulateResiduals(fittedModel = mod_nb, plot = TRUE)
# Resolveu o problema de overdispersion, mas tem um detalhe em relação ao último quartil - pareceu mais adequado
piecewiseSEM::rsquared(mod_nb)
summary(mod_nb)


# 4. GLM - Incidência (0/1, Presença ou Ausência = Binomial) ---------------------

glimpse(lagartos)

# Checar dados faltantes
vis_miss(lagartos, cluster = TRUE)
# Remover dados NA da variável Sex
lagartos_clean <- remove_missing(lagartos, vars = "Sex")
vis_miss(lagartos_clean, cluster = TRUE)

# Criar modelos com diferentes funções de ligação
mod_logit  <- glm(Tail_state ~ SVL * Sex, family = binomial(link = "logit"), data = lagartos_clean)
mod_probit <- glm(Tail_state ~ SVL * Sex, family = binomial(link = "probit"), data = lagartos_clean)
bbmle::AICctab(mod_logit, mod_probit, nobs = nrow(lagartos_clean))

simulateResiduals(fittedModel = mod_probit, plot = TRUE)
summary(mod_probit)
