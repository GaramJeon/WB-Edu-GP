********5groups chart(Equity vs Adequacy)


library(haven)
library(dplyr)
library(ggplot2)

# =========================================================
# 1) Paths
# =========================================================
dta_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/3 Indexes.dta"
png_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/Equity_vs_Adequacy_5groups_final.png"

# =========================================================
# 2) Read data
# =========================================================
df <- read_dta(dta_path) |>
  as.data.frame() |>
  mutate(
    iso3 = toupper(trimws(iso3)),
    Country = trimws(Country),
    WBregn = trimws(WBregn),
    WBincgrp = trimws(WBincgrp)
  )

# =========================================================
# 3) Group definitions
# =========================================================
pics_list <- c("FJI","FSM","KIR","MHL","NRU","PLW","PNG","SLB","TON","TUV","VUT","WSM")
south_asia_list <- c("AFG","BGD","BTN","IND","LKA","MDV","NPL","PAK")
developing_eap_list <- c("CHN","IDN","KHM","LAO","MMR","MNG","MYS","PHL","THA","TLS","VNM")

# =========================================================
# 4) Plot data
# =========================================================
plot_df <- df |>
  mutate(
    group5 = case_when(
      WBincgrp == "High income" ~ "High-income",
      iso3 %in% pics_list ~ "PICs",
      iso3 %in% south_asia_list ~ "South Asia",
      iso3 %in% developing_eap_list ~ "Developing EAP",
      TRUE ~ "Other EMDEs"
    ),
    adequacy = mep_pctadeq,
    equity   = eq_all
  ) |>
  filter(
    iso3 != "LUX",
    !is.na(adequacy),
    !is.na(equity),
    adequacy < 2.1,
    equity < 2.15
  )

# =========================================================
# Axis formatter
# =========================================================
fmt_no_leading_zero <- function(x){
  sapply(x,function(v){
    if(abs(v)<1 & v!=0) sub("^0\\.","",sprintf("%.1f",v))
    else if(v==0) "0"
    else sprintf("%.1f",v)
  })
}

# =========================================================
# Colors
# =========================================================
group_colors <- c(
  "High-income"    = "#1F4E79",
  "Developing EAP" = "#F28E1C",
  "South Asia"     = "#59A14F",
  "PICs"           = "#B07AA1",
  "Other EMDEs"    = "#E15759"
)

# =========================================================
# Plot
# =========================================================
p <- ggplot(plot_df,aes(adequacy,equity,color=group5))+
  geom_point(size=3.2)+
  geom_text(aes(label=iso3),nudge_y=.025,size=3.1,color="black",show.legend=FALSE)+
  
  geom_vline(xintercept=1,linetype="dashed",color="gray55")+
  geom_hline(yintercept=.6,linetype="dashed",color="gray55")+
  geom_hline(yintercept=1,linetype="dashed",color="gray55")+
  
  annotate("text",x=.03,y=2.1,label="High Equity\n& Low Adequacy",
           hjust=0,vjust=1,size=5,fontface="bold")+
  annotate("text",x=2,y=.03,label="Low Equity\n& High Adequacy",
           hjust=1,vjust=0,size=5,fontface="bold")+
  
  # ⭐⭐⭐ FIXED — spectrum moved LEFT
  annotate("segment",x=-.32,xend=-.32,y=0,yend=.6,
           colour="#0B2E6D",linewidth=1.8)+
  annotate("segment",x=-.32,xend=-.32,y=.6,yend=1,
           colour="#4A89C7",linewidth=1.8)+
  annotate("segment",x=-.32,xend=-.32,y=1,yend=2.05,
           colour="#9EC3E6",linewidth=1.8)+
  
  annotate("point",x=-.32,y=.58,colour="#0B2E6D",size=3.6)+
  annotate("point",x=-.32,y=.98,colour="#4A89C7",size=3.6)+
  
  annotate("text",x=-.40,y=.28,label="Inequitable",
           angle=90,size=4.8,fontface="italic")+
  annotate("text",x=-.42,y=.80,label="Moving to\nEquity",
           angle=90,size=4.8,fontface="italic")+
  annotate("text",x=-.40,y=1.50,label="Equitable",
           angle=90,size=4.8,fontface="italic")+
  
  scale_color_manual(values=group_colors)+
  scale_x_continuous(breaks=seq(0,2,0.2),labels=fmt_no_leading_zero)+
  scale_y_continuous(breaks=seq(0,2,0.2),labels=fmt_no_leading_zero)+
  
  coord_cartesian(xlim=c(0,2.1),ylim=c(0,2.15),clip="off")+
  
  labs(title="Equity vs Adequacy",
       x="Adequacy Index",
       y="Equity Index",
       color=NULL)+
  
  theme_classic(base_size=18)+
  theme(
    plot.title=element_text(hjust=.5,face="bold",size=24),
    axis.title.x=element_text(margin=margin(t=14)),
    axis.title.y=element_text(margin=margin(r=12)),
    plot.margin=margin(20,40,40,230)  # ⭐ 더 크게
  )

ggsave(png_path,p,width=16,height=12,dpi=300,bg="white")




*************Other EMDEs and Developing EAP
library(haven)
library(dplyr)
library(ggplot2)

# =========================================================
# 1) Paths
# =========================================================
dta_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/3 Indexes.dta"
png_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/Equity_vs_Adequacy_2groups_final.png"

# =========================================================
# 2) Read data
# =========================================================
df <- read_dta(dta_path) |>
  as.data.frame() |>
  mutate(
    iso3 = toupper(trimws(iso3)),
    Country = trimws(Country),
    WBregn = trimws(WBregn),
    WBincgrp = trimws(WBincgrp)
  )

# =========================================================
# 3) Group definitions
# =========================================================
pics_list <- c("FJI","FSM","KIR","MHL","NRU","PLW","PNG","SLB","TON","TUV","VUT","WSM")
south_asia_list <- c("AFG","BGD","BTN","IND","LKA","MDV","NPL","PAK")
developing_eap_list <- c("CHN","IDN","KHM","LAO","MMR","MNG","MYS","PHL","THA","TLS","VNM")

# =========================================================
# 4) Plot data
# =========================================================
plot_df <- df |>
  mutate(
    group5 = case_when(
      WBincgrp == "High income" ~ "High-income",
      iso3 %in% pics_list ~ "PICs",
      iso3 %in% south_asia_list ~ "South Asia",
      iso3 %in% developing_eap_list ~ "Developing EAP",
      TRUE ~ "Other EMDEs"
    ),
    adequacy = mep_pctadeq,
    equity   = eq_all
  ) |>
  filter(
    iso3 != "LUX",
    !is.na(adequacy),
    !is.na(equity),
    adequacy < 2.1,
    equity < 2.15,
    group5 %in% c("Developing EAP", "Other EMDEs")
  )

# =========================================================
# 5) Axis formatter
# =========================================================
fmt_no_leading_zero <- function(x) {
  sapply(x, function(v) {
    if (is.na(v)) return(NA_character_)
    if (abs(v) < 1 && v != 0) {
      sub("^0\\.", ".", sprintf("%.1f", v))
    } else if (v == 0) {
      "0"
    } else {
      sprintf("%.1f", v)
    }
  })
}

# =========================================================
# 6) Colors
# =========================================================
group_colors_2 <- c(
  "Developing EAP" = "#F28E1C",
  "Other EMDEs"    = "#E15759"
)

# =========================================================
# 7) Plot
# =========================================================
p <- ggplot(plot_df, aes(x = adequacy, y = equity, color = group5)) +
  geom_point(size = 3.2) +
  geom_text(
    aes(label = iso3),
    nudge_y = 0.025,
    color = "black",
    size = 3.1,
    show.legend = FALSE
  ) +
  
  geom_vline(xintercept = 1, linetype = "dashed", color = "gray55") +
  geom_hline(yintercept = 0.6, linetype = "dashed", color = "gray55") +
  geom_hline(yintercept = 1.0, linetype = "dashed", color = "gray55") +
  
  annotate(
    "text", x = 0.03, y = 2.10,
    label = "High Equity\n& Low Adequacy",
    hjust = 0, vjust = 1,
    size = 5, fontface = "bold"
  ) +
  annotate(
    "text", x = 2.00, y = 0.03,
    label = "Low Equity\n& High Adequacy",
    hjust = 1, vjust = 0,
    size = 5, fontface = "bold"
  ) +
  
  # =====================================================
# Vertical spectrum moved LEFT to avoid overlap
# =====================================================
annotate("segment", x = -0.32, xend = -0.32, y = 0.00, yend = 0.60,
         colour = "#0B2E6D", linewidth = 1.8) +
  annotate("segment", x = -0.32, xend = -0.32, y = 0.60, yend = 1.00,
           colour = "#4A89C7", linewidth = 1.8) +
  annotate("segment", x = -0.32, xend = -0.32, y = 1.00, yend = 2.05,
           colour = "#9EC3E6", linewidth = 1.8) +
  
  annotate("point", x = -0.32, y = 0.58, colour = "#0B2E6D", size = 3.6) +
  annotate("point", x = -0.32, y = 0.98, colour = "#4A89C7", size = 3.6) +
  
  annotate("text", x = -0.40, y = 0.28, label = "Inequitable",
           angle = 90, size = 4.8, fontface = "italic") +
  annotate("text", x = -0.42, y = 0.80, label = "Moving to\nEquity",
           angle = 90, size = 4.8, fontface = "italic") +
  annotate("text", x = -0.40, y = 1.50, label = "Equitable",
           angle = 90, size = 4.8, fontface = "italic") +
  
  scale_color_manual(
    values = group_colors_2,
    breaks = c("Developing EAP", "Other EMDEs")
  ) +
  scale_x_continuous(
    breaks = seq(0, 2, 0.2),
    labels = fmt_no_leading_zero
  ) +
  scale_y_continuous(
    breaks = seq(0, 2, 0.2),
    labels = fmt_no_leading_zero
  ) +
  coord_cartesian(
    xlim = c(0, 2.1),
    ylim = c(0, 2.15),
    clip = "off"
  ) +
  labs(
    title = "Equity vs Adequacy",
    x = "Adequacy Index",
    y = "Equity Index",
    color = NULL
  ) +
  theme_classic(base_size = 18) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold", size = 24),
    axis.title.x = element_text(margin = margin(t = 14)),
    axis.title.y = element_text(margin = margin(r = 12)),
    axis.text = element_text(color = "black"),
    legend.position = "right",
    plot.margin = margin(20, 40, 40, 230)
  )

# =========================================================
# 8) Save
# =========================================================
ggsave(
  filename = png_path,
  plot = p,
  width = 16,
  height = 12,
  dpi = 300,
  bg = "white"
)


**************Efficiency vs Equity - 5groups


library(haven)
library(dplyr)
library(ggplot2)

# =========================================================
# 1) Paths
# =========================================================
dta_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/3 Indexes.dta"
png_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/Efficiency_vs_Equity_5groups_final.png"

# =========================================================
# 2) Read data
# =========================================================
df <- read_dta(dta_path) |>
  as.data.frame() |>
  mutate(
    iso3 = toupper(trimws(iso3)),
    Country = trimws(Country),
    WBregn = trimws(WBregn),
    WBincgrp = trimws(WBincgrp)
  )

# =========================================================
# 3) Group definitions
# =========================================================
pics_list <- c("FJI","FSM","KIR","MHL","NRU","PLW","PNG","SLB","TON","TUV","VUT","WSM")
south_asia_list <- c("AFG","BGD","BTN","IND","LKA","MDV","NPL","PAK")
developing_eap_list <- c("CHN","IDN","KHM","LAO","MMR","MNG","MYS","PHL","THA","TLS","VNM")

# =========================================================
# 4) Plot data
# =========================================================
plot_df <- df |>
  mutate(
    group5 = case_when(
      WBincgrp == "High income" ~ "High-income",
      iso3 %in% pics_list ~ "PICs",
      iso3 %in% south_asia_list ~ "South Asia",
      iso3 %in% developing_eap_list ~ "Developing EAP",
      TRUE ~ "Other EMDEs"
    ),
    equity = eq_all,
    efficiency = effic_lays
  ) |>
  filter(
    iso3 != "LUX",
    !is.na(equity),
    !is.na(efficiency),
    equity < 2.1,
    efficiency <= 1.05
  )

# =========================================================
# 5) Axis label formatter
# =========================================================
fmt_no_leading_zero <- function(x) {
  sapply(x, function(v) {
    if (is.na(v)) return(NA_character_)
    if (abs(v) < 1 && v != 0) {
      sub("^(-?)0\\.", "\\1.", sprintf("%.1f", v))
    } else if (v == 0) {
      "0"
    } else {
      if (abs(v - round(v)) < 1e-9) sprintf("%.0f", v) else sprintf("%.1f", v)
    }
  })
}

# =========================================================
# 6) Colors
# =========================================================
group_colors <- c(
  "High-income"    = "#1F4E79",
  "Developing EAP" = "#F28E1C",
  "South Asia"     = "#59A14F",
  "PICs"           = "#B07AA1",
  "Other EMDEs"    = "#E15759"
)

# =========================================================
# 7) Plot
# =========================================================
p <- ggplot(plot_df, aes(x = equity, y = efficiency, color = group5)) +
  geom_point(size = 3) +
  geom_text(
    aes(label = iso3),
    nudge_y = 0.015,
    color = "black",
    size = 3.0,
    show.legend = FALSE
  ) +
  
  # Threshold lines
  geom_vline(xintercept = 0.6, linetype = "dashed", color = "gray55", linewidth = 0.8) +
  geom_vline(xintercept = 1.0, linetype = "dashed", color = "gray55", linewidth = 0.8) +
  geom_hline(yintercept = 0.5, linetype = "dashed", color = "gray55", linewidth = 0.8) +
  
  # In-panel labels
  annotate(
    "text", x = 0.03, y = 1.02,
    label = "High Efficiency\n& Low Equity",
    hjust = 0, vjust = 1,
    size = 5.0, fontface = "bold", color = "black"
  ) +
  annotate(
    "text", x = 1.95, y = 0.01,
    label = "Low Efficiency\n& High Equity",
    hjust = 1, vjust = 0,
    size = 5.0, fontface = "bold", color = "black"
  ) +
  
  # =====================================================
# Equity spectrum BELOW x-axis (outside plot panel)
# IMPORTANT: this works because we DO NOT set y scale limits
# =====================================================
annotate("segment", x = 0.00, xend = 0.60, y = -0.22, yend = -0.22,
         colour = "#0B2E6D", linewidth = 1.6) +
  annotate("segment", x = 0.60, xend = 1.00, y = -0.22, yend = -0.22,
           colour = "#4A89C7", linewidth = 1.6) +
  annotate("segment", x = 1.00, xend = 1.95, y = -0.22, yend = -0.22,
           colour = "#9EC3E6", linewidth = 1.6) +
  
  annotate("point", x = 0.58, y = -0.22, colour = "#0B2E6D", size = 3.2) +
  annotate("point", x = 0.98, y = -0.22, colour = "#4A89C7", size = 3.2) +
  
  annotate("text", x = 0.30, y = -0.245, label = "Inequitable",
           size = 4.6, fontface = "italic", color = "black") +
  annotate("text", x = 0.80, y = -0.255, label = "Moving to\nEquity",
           size = 4.6, fontface = "italic", color = "black") +
  annotate("text", x = 1.45, y = -0.245, label = "Equitable",
           size = 4.6, fontface = "italic", color = "black") +
  
  scale_color_manual(values = group_colors) +
  scale_x_continuous(
    limits = c(0, 2.1),
    breaks = seq(0, 2.0, by = 0.2),
    labels = fmt_no_leading_zero,
    expand = c(0.02, 0.02)
  ) +
  scale_y_continuous(
    breaks = seq(0, 1.0, by = 0.2),
    labels = fmt_no_leading_zero,
    expand = c(0, 0)
  ) +
  coord_cartesian(
    xlim = c(0, 2.1),
    ylim = c(0, 1.08),
    clip = "off"
  ) +
  labs(
    title = "Efficiency vs Equity",
    x = "Equity Index",
    y = "Cost-Adjusted Efficiency Index",
    color = NULL
  ) +
  theme_classic(base_size = 18) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold", size = 24),
    axis.title.x = element_text(size = 18, color = "black", margin = margin(t = 16)),
    axis.title.y = element_text(size = 18, color = "black"),
    axis.text = element_text(size = 14, color = "black"),
    legend.position = "right",
    legend.text = element_text(size = 14),
    axis.line = element_line(color = "black", linewidth = 1),
    axis.ticks = element_line(color = "black", linewidth = 1),
    panel.background = element_rect(fill = "white", color = NA),
    plot.background = element_rect(fill = "white", color = NA),
    plot.margin = margin(20, 40, 160, 20)
  )

# =========================================================
# 8) Save
# =========================================================
ggsave(
  filename = png_path,
  plot = p,
  width = 16,
  height = 12,
  dpi = 300,
  bg = "white"
)




************* Efficiency vs Equity - 2groups 

library(haven)
library(dplyr)
library(ggplot2)

# =========================================================
# 1) Paths
# =========================================================
dta_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/3 Indexes.dta"
png_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/Efficiency_vs_Equity_2groups_final.png"

# =========================================================
# 2) Read data
# =========================================================
df <- read_dta(dta_path) |>
  as.data.frame() |>
  mutate(
    iso3 = toupper(trimws(iso3)),
    WBincgrp = trimws(WBincgrp)
  )

# =========================================================
# 3) Group definitions
# =========================================================
developing_eap_list <- c("CHN","IDN","KHM","LAO","MMR","MNG","MYS","PHL","THA","TLS","VNM")

plot_df <- df |>
  mutate(
    group2 = case_when(
      iso3 %in% developing_eap_list ~ "Developing EAP",
      TRUE ~ "Other EMDEs"
    ),
    equity = eq_all,
    efficiency = effic_lays
  ) |>
  filter(
    iso3 != "LUX",
    !is.na(equity),
    !is.na(efficiency),
    equity < 2.1,
    efficiency <= 1.05
  )

# =========================================================
# 4) Axis formatter (no leading zero)
# =========================================================
fmt_no_leading_zero <- function(x) {
  sapply(x, function(v) {
    if (is.na(v)) return(NA_character_)
    if (abs(v) < 1 && v != 0) {
      sub("^(-?)0\\.", "\\1.", sprintf("%.1f", v))
    } else if (v == 0) {
      "0"
    } else {
      if (abs(v - round(v)) < 1e-9) sprintf("%.0f", v) else sprintf("%.1f", v)
    }
  })
}

# =========================================================
# 5) Colors (same as before)
# =========================================================
group_colors <- c(
  "Developing EAP" = "#F28E1C",
  "Other EMDEs"    = "#E15759"
)

# =========================================================
# 6) Plot
# =========================================================
p <- ggplot(plot_df, aes(x = equity, y = efficiency, color = group2)) +
  geom_point(size = 3.2) +
  geom_text(
    aes(label = iso3),
    nudge_y = 0.015,
    size = 3.1,
    color = "black",
    show.legend = FALSE
  ) +
  
  geom_vline(xintercept = 0.6, linetype = "dashed", color = "gray55") +
  geom_vline(xintercept = 1.0, linetype = "dashed", color = "gray55") +
  geom_hline(yintercept = 0.5, linetype = "dashed", color = "gray55") +
  
  annotate(
    "text", x = 0.03, y = 1.02,
    label = "High Efficiency\n& Low Equity",
    hjust = 0, vjust = 1,
    size = 5.2, fontface = "bold"
  ) +
  annotate(
    "text", x = 1.95, y = 0.01,
    label = "Low Efficiency\n& High Equity",
    hjust = 1, vjust = 0,
    size = 5.2, fontface = "bold"
  ) +
  
  # ===== equity spectrum BELOW axis =====
annotate("segment", x = 0, xend = 0.6, y = -0.22, yend = -0.22,
         colour = "#0B2E6D", linewidth = 1.6) +
  annotate("segment", x = 0.6, xend = 1.0, y = -0.22, yend = -0.22,
           colour = "#4A89C7", linewidth = 1.6) +
  annotate("segment", x = 1.0, xend = 1.95, y = -0.22, yend = -0.22,
           colour = "#9EC3E6", linewidth = 1.6) +
  
  annotate("point", x = 0.58, y = -0.22, colour = "#0B2E6D", size = 3.3) +
  annotate("point", x = 0.98, y = -0.22, colour = "#4A89C7", size = 3.3) +
  
  annotate("text", x = 0.3, y = -0.245, label = "Inequitable",
           size = 4.7, fontface = "italic") +
  annotate("text", x = 0.8, y = -0.255, label = "Moving to\nEquity",
           size = 4.7, fontface = "italic") +
  annotate("text", x = 1.45, y = -0.245, label = "Equitable",
           size = 4.7, fontface = "italic") +
  
  scale_color_manual(values = group_colors) +
  scale_x_continuous(
    limits = c(0, 2.1),
    breaks = seq(0, 2, 0.2),
    labels = fmt_no_leading_zero,
    expand = c(0.02, 0.02)
  ) +
  scale_y_continuous(
    breaks = seq(0, 1, 0.2),
    labels = fmt_no_leading_zero,
    expand = c(0, 0)
  ) +
  coord_cartesian(
    ylim = c(0, 1.08),
    clip = "off"
  ) +
  labs(
    title = "Efficiency vs Equity",
    x = "Equity Index",
    y = "Cost-Adjusted Efficiency Index",
    color = NULL
  ) +
  theme_classic(base_size = 18) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold", size = 24),
    axis.title.x = element_text(margin = margin(t = 16)),
    legend.position = "right",
    plot.margin = margin(20, 40, 160, 20)
  )

ggsave(png_path, p, width = 16, height = 12, dpi = 300, bg = "white")










library(haven)
library(dplyr)
library(openxlsx)

# =========================
# 1 PATH
# =========================
dta_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/3 Indexes.dta"
excel_out <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/Heat_Charts_Indexes.xlsx"

# =========================
# 2 READ
# =========================
df <- read_dta(dta_path) |> as.data.frame()

# =========================
# 3 GROUP DEFINITIONS
# =========================
pics_list <- c("FJI","FSM","KIR","MHL","NRU","PLW","PNG","SLB","TON","TUV","VUT","WSM")
south_asia_list <- c("AFG","BGD","BTN","IND","LKA","MDV","NPL","PAK")
developing_eap_list <- c("CHN","IDN","KHM","LAO","MMR","MNG","MYS","PHL","THA","TLS","VNM")

# =========================
# 4 BUILD TABLE
# =========================
heat_df <- df |>
  mutate(
    group5 = case_when(
      WBincgrp == "High income" ~ "High-income",
      iso3 %in% pics_list ~ "PICs",
      iso3 %in% south_asia_list ~ "South Asia",
      iso3 %in% developing_eap_list ~ "Developing EAP",
      TRUE ~ "Other EMDEs"
    ),
    Adequacy = mep_pctadeq,
    Equity   = eq_all,
    Efficiency = effic_lays
  ) |>
  filter(!is.na(Adequacy), !is.na(Equity), !is.na(Efficiency)) |>
  select(iso3, Country, group5, Adequacy, Equity, Efficiency)

# =========================
# 5 SUBSET (EAP vs OTHER)
# =========================
heat_df_2 <- heat_df |>
  filter(group5 %in% c("Developing EAP","Other EMDEs"))

# =========================
# 6 WRITE EXCEL
# =========================
wb <- createWorkbook()

addWorksheet(wb, "All Countries")
writeData(wb, 1, heat_df)

addWorksheet(wb, "DevEAP_vs_Other")
writeData(wb, 2, heat_df_2)

# =========================
# 7 CONDITIONAL FORMATTING
# =========================

rows_all <- nrow(heat_df) + 1
rows_sub <- nrow(heat_df_2) + 1

conditionalFormatting(wb, 1,
                      cols = 4:6,
                      rows = 2:rows_all,
                      style = c("#F8696B","#FFEB84","#63BE7B"),
                      type = "colourScale")

conditionalFormatting(wb, 2,
                      cols = 4:6,
                      rows = 2:rows_sub,
                      style = c("#F8696B","#FFEB84","#63BE7B"),
                      type = "colourScale")

saveWorkbook(wb, excel_out, overwrite = TRUE)






library(haven)
library(dplyr)
library(openxlsx)

dta_path  <- "C:/Users/wb645268/OneDrive - WBG/Desktop/EAP/3 Indexes.dta"
xlsx_path <- "C:/Users/wb645268/OneDrive - WBG/Desktop/Heatmap_GroupSummary_FULL.xlsx"

df <- read_dta(dta_path) |>
  as.data.frame() |>
  mutate(
    iso3 = toupper(trimws(iso3)),
    Country = trimws(Country),
    WBincgrp = trimws(WBincgrp)
  )

pics_list <- c("FJI","FSM","KIR","MHL","NRU","PLW","PNG","SLB","TON","TUV","VUT","WSM")
south_asia_list <- c("AFG","BGD","BTN","IND","LKA","MDV","NPL","PAK")
developing_eap_list <- c("CHN","IDN","KHM","LAO","MMR","MNG","MYS","PHL","THA","TLS","VNM")

df2 <- df |>
  mutate(
    group5 = case_when(
      WBincgrp == "High income" ~ "High-income",
      iso3 %in% pics_list ~ "PICs",
      iso3 %in% south_asia_list ~ "South Asia",
      iso3 %in% developing_eap_list ~ "Developing EAP",
      TRUE ~ "Other EMDEs"
    ),
    adequacy   = mep_pctadeq,
    equity     = eq_all,
    efficiency = effic_lays
  )

# country-level table (keep all countries)
country_tbl <- df2 |>
  select(iso3, Country, group5, adequacy, equity, efficiency) |>
  arrange(group5, iso3)

# group summary: total countries includes all countries in the group
# each mean uses available observations only
group_summary <- df2 |>
  group_by(group5) |>
  summarise(
    Countries_total = n_distinct(iso3),
    Adequacy_mean   = mean(adequacy, na.rm = TRUE),
    Equity_mean     = mean(equity, na.rm = TRUE),
    Efficiency_mean = mean(efficiency, na.rm = TRUE),
    Adequacy_obs    = sum(!is.na(adequacy)),
    Equity_obs      = sum(!is.na(equity)),
    Efficiency_obs  = sum(!is.na(efficiency)),
    .groups = "drop"
  )

wb <- createWorkbook()

addWorksheet(wb, "Country_All")
writeData(wb, "Country_All", country_tbl)

addWorksheet(wb, "Group_Summary")
writeData(wb, "Group_Summary", group_summary)

# heat colors for country sheet
n1 <- nrow(country_tbl) + 1
conditionalFormatting(
  wb, "Country_All",
  cols = 4:6, rows = 2:n1,
  type = "colourScale",
  style = c("#F8696B", "#FFEB84", "#63BE7B")
)

# heat colors for group summary sheet
n2 <- nrow(group_summary) + 1
conditionalFormatting(
  wb, "Group_Summary",
  cols = 3:5, rows = 2:n2,
  type = "colourScale",
  style = c("#F8696B", "#FFEB84", "#63BE7B")
)

saveWorkbook(wb, xlsx_path, overwrite = TRUE)






