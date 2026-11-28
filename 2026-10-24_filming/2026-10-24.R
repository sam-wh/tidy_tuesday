library(tidyverse)
library(showtext)
library(ggtext)
library(waffle)
library(ggthemes)


df_00_locations <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-11-24/locations.csv')
df_00_production_locations <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-11-24/production_locations.csv')
df_00_productions <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-11-24/productions.csv')

df_01_ocanada <- df_00_locations |>
  filter(
    grepl('Vancouver', name)
  ) |>
  select(location_id, name)

df_02_prod_join <- df_01_ocanada |>
  left_join(
    df_00_production_locations,
    df_01_ocanada,
    by = join_by(location_id)
  ) 

df_03_name_join <- df_02_prod_join |>
  left_join(
    df_00_productions,
    df_02_prod_join,
    by = join_by(production_id)
  ) |>
  select(
    production_id, location_id, name, title, kind, year
  )

df_04_summaries <- df_03_name_join |>
  group_by(year, kind) |>
  summarize(
    count = n(),
 )

###########################
### GRAPHING DOWN UNDER ###
###########################

font_add_google(name = "Inconsolata", family = "in")
showtext_auto()
title_font <- "in"
body_font <- "in"

# titles and labels
title = "The number of productions filmed in Vancouver, CA peaked in the late '10s"
xlab = "Year"
ylab = "Count"
legend_title = "Production Type"
legend_subtypes = c("Film", "TV")
caption = "For TidyTuesday 2026 #46, by @ssamwh.bsky.social"

colors <- c('snow3', 'rosybrown1')

 
base_plot <- ggplot(df_04_summaries, aes(fill = kind, values = count)) +
  geom_waffle() + 
  facet_wrap(~year, nrow = 4, strip.position = "bottom") +
  scale_fill_discrete(palette = colors, labels = c('Film', 'TV')) +
  coord_equal()



  
theme_plot <- base_plot + 
  theme_void() +
  theme(
    plot.background = element_rect(color = 'seashell1', fill = 'seashell1'),
    # remove axis text and ticks
    axis.text.y = element_blank(),
    axis.text.x = element_blank(),
    axis.ticks = element_blank()
    )

text_plot <- theme_plot +
  labs(fill = legend_title,
       title = title,
       caption = caption
  ) +
  theme(
    legend.position = "top",
    plot.title = element_textbox(
      margin  = margin(5, 0, 15, 10),
      lineheight = 0.6,
      hjust = 0.5,
      family = body_font,
      size = 30,
      face = "bold",
      color = 'seashell4'
    ),
    plot.caption = element_textbox(
      size = 16,
      margin = margin(10, 10, 5, 10),
      family = body_font
    ),
    plot.margin = margin(10, 20 ,10 ,20),
    legend.title = element_text(
      family = body_font,
      size = 16, 
      color = 'seashell4',
    ), 
    legend.text = element_text(
      family = body_font,
      size = 16, 
      color = 'seashell4',
    ),
    strip.text = element_text(
      size = 18,
      family = body_font,
      margin = margin(2, 0, 2, 0)
        ),
    panel.spacing = unit(1.5, "lines"),
    strip.background = element_rect(
      fill = 'rosybrown2',
      
    )
      )

ggsave(
  "o_canada.png",
  width = 10,
  height = 0.7 * 10
)
