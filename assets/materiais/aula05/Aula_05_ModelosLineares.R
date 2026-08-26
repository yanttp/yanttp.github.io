# TÍTULO:        Aula 05 - Testes de Hipótese e Modelos Lineares
# AUTOR:         Yan Torres
# PROJETO:       Disciplina Multivariada (CHS0037)
# DATA CRIAÇÃO:  2026-08-25
# ÚLTIMA EDIÇÃO: AAAA-MM-DD
# ------------------------------------------------------------------------------


# 1. Carregando pacotes -----------------------------------------------------
# rode a linha abaixo se algum pacote não estiver instalado
# install.packages("NOME_DO_PACOTE")

library(tidyverse)
library(ecodados)
library(car)       # leveneTest(), qqPlot(), vif()
library(lmtest)    # bptest(), lrtest()
library(ggpubr)    # stat_regline_equation()
library(sjPlot)    # plot_model(), theme_sjplot(), theme_sjplot2()
library(cowplot)   # plot_grid()


# 2. Importando dados ---------------------------------------------------------

crc_PN            <- ecodados::teste_t_var_igual
dados_anova       <- ecodados::anova_simples
dados_regressao   <- ecodados::regressoes
dados_anova_fatorial <- ecodados::anova_dois_fatores
dados_ancova      <- ecodados::ancova


# 3. Teste t ------------------------------------------------------------------
# Precisa atender a dois pressupostos: Normalidade e Homocedasticidade
glimpse(crc_PN)

# Variável Resposta ~ Variável Explicativa
test_t <- lm(CRC ~ Estacao, data = crc_PN)

# Normalidade dos resíduos - Shapiro-Wilk / Kolmogorov-Smirnov
shapiro.test(residuals(test_t)) # OK, p = 0.67
qqPlot(residuals(test_t))

# Homocedasticidade - Levene / Bartlett
leveneTest(CRC ~ Estacao, data = crc_PN) # OK, p = 0.28

# Rodar teste t
t.test(CRC ~ Estacao, data = crc_PN, var.equal = TRUE)

# Visualização do Teste t
t_test_graph <- ggplot(data = crc_PN, aes(x = Estacao, y = CRC, color = Estacao)) +
  geom_boxplot(fill = c("darkorange", "pink1"), colour = "black") +
  labs(x = "Estações", y = expression(paste("CRC (mm) - ", italic("P. nattereri")))) +
  tema_livro()

t_test_graph

ggsave(plot = t_test_graph, "04_graficos/t_test_grafico.tiff", dpi = 300)


# 4. ANOVA ----------------------------------------------------------------------

glimpse(dados_anova)

dados_anova %>%
  distinct(Tratamento)

# Modelo (e testar os resíduos)
anova_adubo <- aov(Crescimento ~ Tratamento, data = dados_anova)

# Validar pressupostos
# Normalidade - OK!
shapiro.test(residuals(anova_adubo))
qqPlot(residuals(anova_adubo))

# Homocedasticidade - OK!
leveneTest(Crescimento ~ Tratamento, data = dados_anova)

# Resultados da ANOVA
summary(anova_adubo)
anova(anova_adubo)

# Diferenças par a par (post-hoc = Tukey)
TukeyHSD(anova_adubo)

# Visualização
anova_plot <- ggplot(data = dados_anova, aes(x = Tratamento, y = Crescimento, fill = Tratamento)) +
  geom_boxplot(show.legend = FALSE, alpha = 0.6) +
  scale_fill_brewer(palette = "Set1") +
  scale_x_discrete(labels = c("Tradicional", "Experimental (X-2020)", "Controle")) +
  labs(x = "Adubação", y = expression(paste("Crescimento ", italic("Coffea arabica"), " (cm)"))) +
  tema_livro()
anova_plot

ggsave(plot = anova_plot, "04_graficos/anova_grafico.png", dpi = 300, width = 5, height = 4)


# 5. Regressão Linear -------------------------------------------------------------

glimpse(dados_regressao)

cor.test(~ CRC + Temperatura, data = dados_regressao)

reg_model <- lm(CRC ~ Temperatura, data = dados_regressao)

# Normalidade - OK!
shapiro.test(residuals(reg_model))
# Homocedasticidade
bptest(reg_model)
# Normalidade + Homocedasticidade (visual)
plot_grid(plot_model(reg_model, type = "diag"))
# Resumo
summary(reg_model)

ggplot(data = dados_regressao, aes(x = Temperatura, y = CRC)) +
  geom_point(size = 4, shape = 22, fill = "blue4", alpha = 0.7) +
  geom_smooth(method = lm, se = TRUE, color = "red") +
  stat_regline_equation(aes(label = paste(..eq.label.., ..adj.rr.label.., sep = "~~~~")), size = 5) +
  labs(x = "Temperatura média anual (ºC)", y = "Comprimento rostro-cloacal (mm)") +
  xlim(14, 28) +
  ylim(20, 26) +
  tema_livro()


# 6. Regressão Múltipla ------------------------------------------------------------

glimpse(dados_regressao)

mod_reg_mul <- lm(CRC ~ Temperatura + Precipitacao, data = dados_regressao)

# Diagnóstico do modelo (normalidade + homocedasticidade + VIF/colinearidade)
plot_grid(plot_model(mod_reg_mul, type = "diag"))
vif(mod_reg_mul)

# Modelo aprovado, olhando os resultados
summary(mod_reg_mul)
mod_reg_mul

# Comparando modelos
mod_reg_linear <- aov(CRC ~ Temperatura, data = dados_regressao)
mod_nulo       <- aov(CRC ~ 1, data = dados_regressao)

lrtest(mod_reg_mul, mod_reg_linear)
lrtest(mod_nulo, mod_reg_linear)


# 7. ANOVA Fatorial --------------------------------------------------------------

glimpse(dados_anova_fatorial)
head(dados_anova_fatorial)

dados_anova_fatorial %>%
  distinct(Pessoas, Idade)

mod_aditivo   <- lm(Tempo ~ Pessoas + Idade, data = dados_anova_fatorial)
mod_interativo <- lm(Tempo ~ Pessoas * Idade, data = dados_anova_fatorial)

plot_grid(plot_model(mod_interativo, type = "diag"))
# Fiquei com dúvida em relação à normalidade
shapiro.test(residuals(mod_interativo))
plot_grid(plot_model(mod_aditivo, type = "diag"))

lrtest(mod_interativo, mod_aditivo)

# Escolhi o modelo aditivo pois a interação entre variáveis não foi significativa
summary(mod_interativo)
summary(mod_aditivo)

ggplot(data = dados_anova_fatorial, aes(y = Tempo, x = Pessoas, color = Idade)) +
  geom_boxplot() +
  stat_summary(fun = mean, geom = "point", aes(group = Idade, x = Pessoas), position = position_dodge(-0.2), size = 2) +
  scale_color_manual(values = c("cyan4", "darkorange")) +
  scale_y_continuous(limits = c(10, 45), breaks = c(10, 20, 30, 40, 50)) +
  labs(x = "Cariótipo Sexual", y = "Tempo (horas) para eliminar a droga") +
  theme_sjplot()


# 8. ANCOVA -----------------------------------------------------------------------

glimpse(dados_ancova)

mod1_ancova <- lm(Biomassa ~ Raiz * Herbivoria, data = dados_ancova)
mod2_ancova <- lm(Biomassa ~ Raiz + Herbivoria, data = dados_ancova)

plot_grid(plot_model(mod1_ancova, type = "diag"))
plot_grid(plot_model(mod2_ancova, type = "diag"))

summary(mod1_ancova)
summary(mod2_ancova)

lrtest(mod1_ancova, mod2_ancova)

ggplot(data = dados_ancova, aes(x = Raiz, y = Biomassa, fill = Herbivoria)) +
  geom_point(size = 3, shape = 21, alpha = 0.7) +
  geom_smooth(aes(color = Herbivoria), method = "lm", show.legend = FALSE) +
  scale_fill_manual(values = c("red3", "blue3"), labels = c("Presente", "Ausente")) +
  scale_color_manual(values = c("red3", "blue3")) +
  labs(x = "Tamanho da Raiz (cm)", y = "Biomassa dos Frutos") +
  theme_sjplot2()
