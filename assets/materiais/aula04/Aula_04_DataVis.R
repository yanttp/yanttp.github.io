# -------------------
# Título: Aula 04 
# Nome: 
# Data: 25/09/2025
# Descrição: APROVEITEM QUE É PROMOÇÃO !!!!!! Script pronto para preencher -
# Aula visualização de dados
# -------------------


# Setup -------------------------------------------------------------------
# libraries

install.packages("gridExtra")
devtools::install_github("EmilHvitfeldt/paletteer")

library(tidyverse)
library(gridExtra)
library(paletteer)

# Importando dados
penguins <- palmerpenguins::penguins
gambas <- read_csv("1 . Raw Data/possum.csv")

# Entendendo ggplot -------------------------------------------------------

# 1 camada
ggplot(data = penguins)
# 2 camada
ggplot(
  data = penguins,
  mapping = aes(x = flipper_length_mm, y = body_mass_g)
)
# 3 camada
ggplot(
  data = penguins,
  mapping = aes(x = flipper_length_mm, y = body_mass_g)
) +
  geom_point()
# 4 camada
ggplot(
  data = penguins,
  mapping = aes(x = flipper_length_mm, y = body_mass_g, color = species)
) +
  geom_point()
# 5 camada
ggplot(
  data = penguins,
  mapping = aes(x = flipper_length_mm, y = body_mass_g, color = species)
) +
  geom_point() +
  geom_smooth(method = "lm")
# 6 camada 
ggplot(
  data = penguins,
  mapping = aes(x = flipper_length_mm, y = body_mass_g)
) +
  geom_point(mapping = aes(color = species)) +
  geom_smooth(method = "lm")
# 7 camada
ggplot(
  data = penguins,
  mapping = aes(x = flipper_length_mm, y = body_mass_g)
) +
  geom_point(mapping = aes(color = species, shape = species)) +
  geom_smooth(method = "lm")
# 8 camada
ggplot(
  data = penguins,
  mapping = aes(x = flipper_length_mm, y = body_mass_g)
) +
  geom_point(aes(color = species, shape = species)) +
  geom_smooth(method = "lm") +
  labs(
    title = "Body mass and flipper length",
    subtitle = "Dimensions for Adelie, Chinstrap, and Gentoo Penguins",
    x = "Flipper length (mm)", y = "Body mass (g)",
    color = "Species", shape = "Species"
  ) +
  theme_bw()


# Descrevendo Variaveis ---------------------------------------------------
# Nome do gráfico? Tipo de variável?
ggplot(penguins, aes(x = species)) +
  geom_bar()

penguins |> 
  ggplot(aes(x = fct_infreq(species))) +
  geom_bar()

# Nome do gráfico? Tipo de variável?
# O que binwidth faz?  

ggplot(penguins, aes(x = body_mass_g)) +
  geom_histogram(binwidth = 200)

ggplot(penguins, aes(x = body_mass_g)) +
  geom_histogram(binwidth = 20)

ggplot(penguins, aes(x = body_mass_g)) +
  geom_histogram(binwidth = 2000)

# Nome do gráfico? Tipo de variável?
ggplot(penguins, aes(x = body_mass_g)) +
  geom_density()

# O que mudou ? 
ggplot(penguins, aes(x = body_mass_g, color = species)) +
  geom_density(linewidth = 0.75)

ggplot(penguins, aes(x = body_mass_g, color = species, fill = species)) +
  geom_density(alpha = 0.5)

# Nome do gráfico? Tipo de variável?
ggplot(penguins, aes(x = species, y = body_mass_g)) +
  geom_boxplot()

ggplot(penguins, aes(x = body_mass_g, color = species, fill = species)) +
  geom_density(alpha = 0.5)

# Duas Variáveis Categóricas ----------------------------------------------
# Qual a diferença? 
ggplot(penguins, aes(x = island, fill = species)) +
  geom_bar()

ggplot(penguins, aes(x = island, fill = species)) +
  geom_bar(position = "fill")


# 2 Variáveis Númericas ---------------------------------------------------
ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) +
  geom_point()


# 3 ou mais variáveis -----------------------------------------------------

ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) +
  geom_point(aes(color = species, shape = island))

ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) +
  geom_point(aes(color = species, shape = species)) +
  facet_wrap(~island)


# Salvando sua imagem -----------------------------------------------------

ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) +
  geom_point()
ggsave(filename = "penguin-plot.png")

data()


# O que cada comando faz? -------------------------------------------------

# size ?
ggplot(gambas, aes(x = taill, y = hdlngth, size = site)) +
  geom_point()

# alpha ?
ggplot(gambas, aes(x = taill, y = hdlngth, alpha = site)) +
  geom_point()

# Diferenças entree geometrias 
# Left
left <- ggplot(gambas, aes(x = taill, y = hdlngth)) + 
  geom_point()
# Right
right <- ggplot(gambas, aes(x = taill, y = hdlngth)) + 
  geom_smooth()

grid.arrange(left, right, ncol = 2)

# Diferenças entree geometrias 
ggplot(gambas, aes(x = taill, y = hdlngth, color = sex)) + 
  geom_point() +
  geom_smooth(aes(linetype = sex))


# Facetas -----------------------------------------------------------------
# Qual a diferença entre as duas visualizações? 

ggplot(gambas, aes(x = taill, y = hdlngth)) + 
  geom_point() + 
  facet_wrap(~site)

ggplot(gambas, aes(x = taill, y = hdlngth)) + 
  geom_point() + 
  facet_grid(Pop ~ sex)




# Histograma --------------------------------------------------------------
colnames(penguins) <- c("especies", "ilha", "comprimento_bico",
                        "profundidade_bico", "comprimento_nadadeira",
                        "massa_corporal", "sexo", "ano")

## Histograma com cores para diferentes categorias com sobreposição
ggplot(data = penguins, aes(x = comprimento_nadadeira,
                            fill = especies)) +
  geom_histogram(alpha = .4) +
  labs(title = "Com sobreposiçao")

## Histograma com cores para diferentes categorias sem sobreposição
ggplot(data = penguins, aes(x = comprimento_nadadeira,
                            fill = especies)) +
  geom_histogram(position = "dodge") +
  labs(title = "Sem sobreposiçao")

## Histograma exemplo
ggplot(data = penguins, aes(x = comprimento_nadadeira,
                            fill = especies)) +
  geom_histogram(alpha = .4, position = "identity") +
  scale_fill_paletteer_d("wesanderson::AsteroidCity1") +
  theme_bw(base_size = 14) +
  labs(x = "Comprimento da nadadeira (mm)",
       y = "Frequência absoluta", fill = "Espécies")


# Densidade ---------------------------------------------------------------

## Gráfico de densidade exemplo
ggplot(data = penguins, aes(x = comprimento_nadadeira,
                            fill = especies)) +
  geom_density(alpha = .4) +
  scale_fill_manual(values = c("darkorange", "darkorchid", "cyan4")) +
  scale_x_continuous(breaks = seq(from = 160, to = 240, by = 10),
                     limits = c(160, 240)) +
  scale_y_continuous(breaks = seq(from = 0, to = .07, by = .01)) +
  theme_bw(base_size = 14) +
  labs(x = "Comprimento da nadadeira (mm)", y = "Densidade",
       fill = "Espécies")


# Diagrama de Pontos ------------------------------------------------------

## Diagrama de pontos exemplo
ggplot(data = penguins, aes(x = comprimento_nadadeira,
                            fill = especies)) +
  geom_dotplot(color = "black", alpha = .7, position = "dodge") +
  scale_fill_manual(values = c("darkorange", "darkorchid", "cyan4")) +
  scale_x_continuous(breaks = seq(from = 170, to = 240, by = 10),
                     limits = c(170, 240)) +
  scale_y_continuous(breaks = seq(from = 0, to = 1.4, by = .2),
                     limits = c(0, 1.4)) +
  theme_bw(base_size = 14) +
  labs(x = "Comprimento da nadadeira (mm)", y = "Frequência",
       fill = "Espécies")


# Barra com Desvio --------------------------------------------------------

## Calcular o desvio padrão por espécie
penguins_media <- penguins %>%
  dplyr::group_by(especies) %>%
  dplyr::summarise(media = mean(comprimento_nadadeira, na.rm = TRUE),
                   desvio = sd(comprimento_nadadeira, na.rm = TRUE))
## Gráfico de barras com desvio padrão
ggplot(data = penguins_media, aes(x = especies, y = media,
                                  fill = especies)) +
  geom_bar(stat = "identity", alpha = .4) +
  geom_errorbar(aes(ymin = media-desvio, ymax = media+desvio),
                width = .1) +
  geom_point()

## Gráfico de barra exemplo
penguins_count <- penguins |> 
  mutate(especies = fct_infreq(especies)) |> 
  count(especies)
penguins_count

ggplot(data = penguins_count, aes(x = especies, y = n,
                                  fill = especies)) +
  geom_bar(stat = "identity") +
  geom_label(aes(label = n), fill = "white") +
  scale_fill_manual(values = c("darkorange", "purple", "cyan4")) +
  theme_bw(base_size = 14) +
  labs(x = "Espécies", y = "Número de indivíduos", fill = "Espécies")


# Boxplot e Violinplot ----------------------------------------------------

## Gráfico de caixas exemplo
ggplot(data = penguins, aes(x = especies, y = comprimento_nadadeira,
                            fill = especies)) +
  geom_boxplot(width = .5, show.legend = FALSE) +
  scale_fill_manual(values = c("darkorange", "purple", "cyan4")) +
  theme_bw(base_size = 14) +
  labs(title = "Boxplot sem pontos", x = "Espécies",
       y = "Comprimento da nadadeira (mm)")
## Gráfico de violino exemplo
ggplot(data = penguins, aes(x = especies, y = comprimento_nadadeira,
                            fill = especies)) +
  geom_violin(width = .5, show.legend = FALSE) +
  geom_jitter(alpha = .4, show.legend = FALSE,
              position = position_jitter(width = .15, seed = 0)) +
  scale_fill_manual(values = c("darkorange", "purple", "cyan4")) +
  theme_bw(base_size = 14) +
  labs(title = "Gráfico de violino com jitter", x = "Espécies",
       y = "Comprimento da nadadeira (mm)")
## Gráfico de caixas e violino exemplo
ggplot(data = penguins, aes(x = especies, y = comprimento_nadadeira,
                            fill = especies)) +
  geom_violin(width = .5, show.legend = FALSE) +
  geom_boxplot(width = .3, fill = "gray", show.legend = FALSE) +
  scale_fill_manual(values = c("darkorange", "purple", "cyan4")) +
  theme_bw(base_size = 14) +
  labs(title = "Gráfico de violino com boxplot", x = "Espécies",
       y = "Comprimento da nadadeira (mm)")

# Dispersão ---------------------------------------------------------------

## Gráfico de dispersão exemplo
ggplot(data = penguins, aes(x = comprimento_bico,
                            y = comprimento_nadadeira,
                            color = especies, shape = especies)) +
  geom_point(size = 4, alpha = .7) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_shape_manual(values = c(19, 15, 17)) +
  scale_color_manual(values = c("darkorange", "purple", "cyan4")) +
  theme_bw(base_size = 16) +
  labs(x = "Comprimento do bico (mm)",
       y = "Comprimento da nadadeira (mm)",
       color = "Espécies", shape = "Espécies")

# Gráfico Médias (com DP e EP) --------------------------------------------
penguins_medias <- penguins %>%
  dplyr::group_by(especies) %>%
  dplyr::summarise(media = mean(comprimento_nadadeira, na.rm = TRUE),
                   desvio = sd(comprimento_nadadeira, na.rm = TRUE),
                   ep = sd(comprimento_nadadeira, na.rm = TRUE) / sqrt(n())
                   )
penguins_medias

ggplot(penguins_medias, aes(x = especies, y = media)) +
  geom_pointrange(aes(ymin = media - desvio,  # or media - ep for standard error
                      ymax = media + desvio),  # or media + ep for standard error
                  size = 1.2) +
  theme_bw(base_size = 14) +
  labs(x = "Espécies", 
       y = "Comprimento médio da nadadeira (mm)",
       title = "Comprimento da nadadeira por espécie - DP")

ggplot(penguins_medias, aes(x = especies, y = media)) +
  geom_pointrange(aes(ymin = media - ep,  # or media - ep for standard error
                      ymax = media + ep),  # or media + ep for standard error
                  size = 0.5) +
  theme_bw(base_size = 14) +
  labs(x = "Espécies", 
       y = "Comprimento médio da nadadeira (mm)",
       title = "Comprimento da nadadeira por espécie - EP")

# Salvando
## Exportar no formato PDF
ggsave(filename = "g1.pdf",
       plot = g1,
       width = 15,
       height = 15,
       dpi =300,
       units = "cm")
## Exportar no formato PNG
ggsave(filename = "g1.png",
       plot = g1,
       width = 15,
       height = 15,
       dpi =300,
       units = "cm")
## Exportar no formato SVG
ggsave(filename = "g1.svg",
       plot = g1,
       width = 15,
       height = 15,
       dpi =300,
       units = "cm")