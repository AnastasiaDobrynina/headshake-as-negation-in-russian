library(tidyverse)
library(lme4)
library(lmerTest)
library(emmeans)
library(ordinal)      # для clmm

getwd()
file.exists("C:/Users/79998/Desktop/псайбекс таблицы/prepared_trials_final.csv")
# загрузка
df <- read.csv("C:/Users/79998/Desktop/курсач 2025-2026/псайбекс таблицы/prepared_trials_final.csv")

df <- df %>%
  mutate(condition = case_when(
    item_type == "filler" & grammaticality == "ok" ~ "filler_ok",
    item_type == "filler" & grammaticality == "*" ~ "filler_bad",
    polarity == "neg" & scope == "word" ~ "neg_word",
    polarity == "neg" & scope == "group" ~ "neg_group",
    polarity == "pos" & scope == "word" ~ "pos_word",
    polarity == "pos" & scope == "group" ~ "pos_group"
  ))

df$condition <- factor(df$condition,
                       levels = c("filler_bad", "filler_ok", 
                                  "pos_word", 
                                  "pos_group", 
                                  "neg_word", "neg_group")
)

df$condition <- factor(df$condition)

df <- df %>%
  mutate(rating = factor(rating, ordered = TRUE))

model <- clmm(
  rating ~ condition + (1 | participant_id) + (1 | item),
  data = df,
  link = "logit"
)

summary(model)

emm <- emmeans(model, ~ condition)

contrast(emm, method = list(
  "filler_ok vs filler_bad" = c(-1, 1, 0, 0, 0, 0)
))

#---гипотеза1---

contrast(emm, method = list(
  "neg_word vs filler_bad" = c(-1, 0, 0, 0, 1, 0),
  "neg_word vs filler_ok"  = c(0, -1, 0, 0, 1, 0),
  "neg_group vs filler_bad" = c(-1, 0, 0, 0, 0, 1),
  "neg_group vs filler_ok"  = c(0, -1, 0, 0, 0, 1)
))

test(contrast(emm, method = list(
  "neg_word vs filler_ok" = c(0, -1, 0, 0, 1, 0)
)), side = ">", delta = 0)

#гипотеза 2
contrast(emm, method = list(
"neg_word vs pos_word" = c(0, 0, -1, 0, 1, 0),
"neg_group vs pos_group" = c(0, 0, 0, -1, 0, 1)
))

# гипотеза 3
contrast(emm, method = list(
  "neg_word vs neg_group" = c(0, 0, 0, 0, 1, -1),
  "pos_word vs pos_group" = c(0, 0, 1, -1, 0, 0)
))
 

 # ==============================================================================
 # 1. УПРОЩЕНИЕ ДАННЫХ (ИСКЛЮЧЕНИЕ ПЕРЕМЕННОЙ SCOPE)
 # ==============================================================================
 
 df <- df %>%
   mutate(condition_simple = case_when(
     item_type == "filler" & grammaticality == "ok" ~ "filler_ok",
     item_type == "filler" & grammaticality == "*"  ~ "filler_bad",
     polarity == "neg" ~ "neg",
     polarity == "pos" ~ "pos"
   ))
 
 # Задаем порядок уровней фактора
 df$condition_simple <- factor(df$condition_simple,
                               levels = c("filler_bad", "filler_ok", "pos", "neg"))
 
 # ==============================================================================
 # 2. ОПИСАТЕЛЬНАЯ СТАТИСТИКА (ДЛЯ ЗАПОЛНЕНИЯ ПРОПУСКОВ СО СРЕДНИМИ)
 # ==============================================================================
 # Преобразуем rating обратно в числовой формат для расчета средних и SE
 df_stats <- df %>%
   group_by(condition_simple) %>%
   summarise(
     mean_rating = mean(as.numeric(as.character(rating)), na.rm = TRUE),
     sd_rating   = sd(as.numeric(as.character(rating)), na.rm = TRUE),
     n           = n(),
     se_rating   = sd_rating / sqrt(n)
   )
 
 print("--- ОПИСАТЕЛЬНАЯ СТАТИСТИКА (СРЕДНИЙ РЕЙТИНГ И SE) ---")
 print(df_stats)
 
 # ==============================================================================
 # 3. НОВАЯ МОДЕЛЬ CLMM И КОНТРАСТЫ
 # ==============================================================================
 
 model_simple <- clmm(
   rating ~ condition_simple + (1 | participant_id) + (1 | item),
   data = df,
   link = "logit"
 )
 
 summary(model_simple)
 
 # Получаем маргинальные средние
 emm_simple <- emmeans(model_simple, ~ condition_simple)
 
 # Настраиваем контрасты для проверки твоих гипотез
 contrasts_simple <- contrast(emm_simple, method = list(
   "Эффект полярности (neg vs pos)"          = c(0, 0, -1, 1),
   "Отрицательные vs приемлемые филлеры"     = c(0, -1, 0, 1),
   "Положительные vs приемлемые филлеры"     = c(0, -1, 1, 0)
 ))
 
 print("--- СТАТИСТИЧЕСКИЕ КОНТРАСТЫ ДЛЯ ТЕКСТА ---")
 summary(contrasts_simple)
 
 
 # ---------- CAN IGNORE WHAT IS BELOW ---------
 # ==============================================================================
 # 4. ГРАФИК В СТИЛЕ ЛИНЕЙНОГО ГРАФИКА (3 ЛИНИИ: TARGET И 2 ФИЛЛЕРА)
 # ==============================================================================
 
 # 1. Расчет средних и SE для целевых вопросов (раздельно по polarity)
 target_stats <- df %>%
   filter(item_type != "filler") %>%
   group_by(polarity) %>%
   summarise(
     Condition = "target",
     mean = mean(as.numeric(as.character(rating)), na.rm = TRUE),
     se   = sd(as.numeric(as.character(rating)), na.rm = TRUE) / sqrt(n()),
     .groups = "drop"
   ) %>%
   rename(Polarity = polarity)
 
 # 2. Расчет средних и SE для филлеров (общее среднее по каждому типу)
 filler_stats <- df %>%
   filter(item_type == "filler") %>%
   mutate(Condition = ifelse(grammaticality == "ok", "filler_ok", "filler_*")) %>%
   group_by(Condition) %>%
   summarise(
     mean = mean(as.numeric(as.character(rating)), na.rm = TRUE),
     se   = sd(as.numeric(as.character(rating)), na.rm = TRUE) / sqrt(n()),
     .groups = "drop"
   )
 
 # Дублируем филлеры для отметок "pos" и "neg", чтобы получились горизонтальные линии
 filler_plot <- bind_rows(
   mutate(filler_stats, Polarity = "pos"),
   mutate(filler_stats, Polarity = "neg")
 )

# ----- english ----
 # 3. Объединяем данные в один датафрейм и задаем порядок слоев (без перевода)
 plot_data <- bind_rows(target_stats, filler_plot) %>%
   mutate(
     Polarity  = factor(Polarity, levels = c("pos", "neg")),
     Condition = factor(Condition, levels = c("target", "filler_ok", "filler_*"))
   )
 
 # 4. Построение графика (полностью на английском)
 ggplot(plot_data, aes(x = Polarity, y = mean, color = Condition, group = Condition, 
                       linetype = Condition, shape = Condition)) +
   geom_line(linewidth = 0.9) +
   geom_errorbar(aes(ymin = mean - se, ymax = mean + se), width = 0.05, linewidth = 0.9) +
   geom_point(size = 3) +
   
   # Английские названия для легенды
   scale_color_manual(
     name = "Condition",
     values = c("target" = "#1f77b4", "filler_ok" = "#2ca02c", "filler_*" = "#d62728")
   ) +
   scale_linetype_manual(
     name = "Condition",
     values = c("target" = "solid", "filler_ok" = "solid", "filler_*" = "solid")
   ) +
   scale_shape_manual(
     name = "Condition",
     values = c("target" = 16, "filler_ok" = 15, "filler_*" = 15)
   ) +
   
   scale_y_continuous(breaks = seq(1, 7, by = 0.5)) +
   scale_x_discrete(expand = expansion(add = c(0.2, 0.2))) +
   labs(
     x = "Polarity",
     y = "Rating"
   ) +
   theme_light() +
   theme(
     panel.grid.minor = element_blank(),
     panel.border = element_rect(color = "lightgray"),
     legend.background = element_rect(fill = "transparent"),
     legend.position = "bottom",
     
     # === СОКРАЩАЕМ РАССТОЯНИЯ СНИЗУ ===
     # 1. Уменьшаем отступ вокруг подписи оси X 
     axis.title.x = element_text(margin = margin(t = 3, r = 0, b = 0, l = 0)),
     
     # 2. Убираем лишнее пустое пространство вокруг всей легенды
     legend.margin = margin(t = 0, r = 0, b = 0, l = 0),
     
     # 3. Уменьшаем коробку легенды и отступ от ее заголовка
     legend.box.margin = margin(t = -5, r = 0, b = 0, l = 0),
     
     # 4. Делаем сам график чуть компактнее снизу по внешнему краю
     plot.margin = margin(t = 10, r = 10, b = 5, l = 10)
   )
 
 # ------------
 
  
 # 3. Объединяем данные, переводим значения полярности и задаем порядок слоев
 plot_data <- bind_rows(target_stats, filler_plot) %>%
   mutate(
     # Переводим pos/neg на русский язык прямо в факторе
     Polarity = case_when(
       Polarity == "pos" ~ "Утвердительная",
       Polarity == "neg" ~ "Отрицательная",
       TRUE ~ as.character(Polarity)
     ),
     Polarity  = factor(Polarity, levels = c("Утвердительная", "Отрицательная")),
     Condition = factor(Condition, levels = c("target", "filler_ok", "filler_*"))
   )
 
 
 # 5. Построение графика по-русски
 ggplot(plot_data, aes(x = Polarity, y = mean, color = Condition, group = Condition, 
                       linetype = Condition, shape = Condition)) +
   geom_line(linewidth = 0.9) +
   geom_errorbar(aes(ymin = mean - se, ymax = mean + se), width = 0.05, linewidth = 0.9) +
   geom_point(size = 3) +
   
   # Настраиваем цвета и переводим названия в легенде (параметр labels и name)
   scale_color_manual(
     name = "Стимулы",
     values = c("target" = "#1f77b4", "filler_ok" = "#2ca02c", "filler_*" = "#d62728"),
     labels = c("target" = "Целевые", "filler_ok" = "Филлеры ок", "filler_*" = "Филлеры *")
   ) +
   scale_linetype_manual(
     name = "Стимулы",
     values = c("target" = "solid", "filler_ok" = "solid", "filler_*" = "solid"),
     labels = c("target" = "Целевые", "filler_ok" = "Филлеры ок", "filler_*" = "Филлеры *")
   ) +
   scale_shape_manual(
     name = "Стимулы",
     values = c("target" = 16, "filler_ok" = 15, "filler_*" = 15),
     labels = c("target" = "Целевые", "filler_ok" = "Филлеры ок", "filler_*" = "Филлеры *")
   ) +
   
   scale_y_continuous(breaks = seq(1, 7, by = 0.5)) +
   scale_x_discrete(expand = expansion(add = c(0.2, 0.2))) +
   labs(
     x = "Полярность",
     y = "Средняя оценка"
   ) +
   theme_light() +
   theme(
     panel.grid.minor = element_blank(),
     panel.border = element_rect(color = "lightgray"),
     legend.background = element_rect(fill = "transparent"),
     legend.position = "bottom",
     
     # === СОКРАЩАЕМ РАССТОЯНИЯ СНИЗУ ===
     # 1. Уменьшаем отступ вокруг подписи оси X (между тиками, словом "Полярность" и легендой)
     axis.title.x = element_text(margin = margin(t = 3, r = 0, b = 0, l = 0)),
     
     # 2. Убираем лишнее пустое пространство вокруг всей легенды
     legend.margin = margin(t = 0, r = 0, b = 0, l = 0),
     
     # 3. Уменьшаем коробку легенды и отступ от ее заголовка
     legend.box.margin = margin(t = -5, r = 0, b = 0, l = 0),
     
     # 4. Делаем сам график чуть компактнее снизу по внешнему краю
     plot.margin = margin(t = 10, r = 10, b = 5, l = 10)
   )
 
 # 5. Построение графика
 ggplot(plot_data, aes(x = Polarity, y = mean, color = Condition, group = Condition, 
                       linetype = Condition, shape = Condition)) +
   geom_line(linewidth = 0.9) +
   geom_errorbar(aes(ymin = mean - se, ymax = mean + se), width = 0.05, linewidth = 0.9) +
   geom_point(size = 3) +
   
   # Возвращаем английские названия для легенды
   scale_color_manual(
     name = "Condition",
     values = c("target" = "#1f77b4", "filler_ok" = "#2ca02c", "filler_*" = "#d62728")
   ) +
   scale_linetype_manual(
     name = "Condition",
     values = c("target" = "solid", "filler_ok" = "solid", "filler_*" = "solid")
   ) +
   scale_shape_manual(
     name = "Condition",
     values = c("target" = 16, "filler_ok" = 15, "filler_*" = 15)
   ) +
   
   scale_y_continuous(breaks = seq(1, 7, by = 0.5)) +
   scale_x_discrete(expand = expansion(add = c(0.2, 0.2))) +
   labs(
     x = "Polarity",
     y = "Rating"
   ) +
   theme_light() +
   theme(
     panel.grid.minor = element_blank(),
     panel.border = element_rect(color = "lightgray"),
     legend.background = element_rect(fill = "transparent"),
     legend.position = "bottom",
     
     # === СОКРАЩАЕМ РАССТОЯНИЯ СНИЗУ ===
     # 1. Уменьшаем отступ вокруг подписи оси X (между тиками, словом "Polarity" и легендой)
     axis.title.x = element_text(margin = margin(t = 3, r = 0, b = 0, l = 0)),
     
     # 2. Убираем лишнее пустое пространство вокруг всей легенды
     legend.margin = margin(t = 0, r = 0, b = 0, l = 0),
     
     # 3. Уменьшаем коробку легенды и отступ от ее заголовка
     legend.box.margin = margin(t = -5, r = 0, b = 0, l = 0),
     
     # 4. Делаем сам график чуть компактнее снизу по внешнему краю
     plot.margin = margin(t = 10, r = 10, b = 5, l = 10)
   )
 
 
 # Сохраняем последний построенный график в файл
 ggsave(
   filename = "C:/Users/79998/Desktop/plot_small.png",  # Имя файла (сохранится в твою рабочую папку)
   width = 5,                    # Ширина в дюймах (делаем поуже)
   height = 3.5,                 # Высота в дюймах (делаем пониже)
   units = "in",                 # Единицы измерения (дюймы)
   dpi = 300,                    # Высокое разрешение (чтобы картинка была четкой в курсовой)
   scale = 1                   # Масштаб (меньше 1 делает элементы крупнее относительно размера картинки)
 )
 
 