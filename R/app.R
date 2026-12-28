library(shiny)
library(bslib)
library(tidyverse)
library(scales)
library(plotly)
library(DT)

cars <- readRDS("../data/cars_clean.rds")
seuil_p99 <- unname(quantile(cars$price, 0.99, na.rm = TRUE))

ui <- page_navbar(
  title = "Explorateur — Voitures d'occasion",
  theme = bs_theme(version = 5, bootswatch = "flatly"),
  
  sidebar = sidebar(
    title = "Filtres globaux",
    selectizeInput(
      "marque", "Marque(s) (vide = toutes)",
      choices  = sort(unique(cars$brand)),
      multiple = TRUE
    ),
    sliderInput(
      "annee", "Année du modèle",
      min   = min(cars$model_year, na.rm = TRUE),
      max   = max(cars$model_year, na.rm = TRUE),
      value = c(min(cars$model_year, na.rm = TRUE),
                max(cars$model_year, na.rm = TRUE)),
      sep   = ""
    ),
    checkboxInput("sans_extremes", "Exclure le top 1 % des prix", value = TRUE),
    actionButton("reset", "Réinitialiser les filtres", class = "btn-outline-secondary btn-sm")
  ),
  
  nav_panel(
    "Vue d'ensemble",
    layout_column_wrap(
      width = 1/3,
      value_box(title = "Véhicules affichés", value = textOutput("vb_n")),
      value_box(title = "Prix médian",        value = textOutput("vb_prix")),
      value_box(title = "Kilométrage médian", value = textOutput("vb_km"))
    ),
    card(
      card_header("Distribution des prix"),
      plotlyOutput("plot_dist", height = "420px")
    )
  ),
  
  nav_panel(
    "Prix vs Kilométrage",
    card(
      card_header("Relation prix / kilométrage (échelle log sur le prix)"),
      plotlyOutput("plot_scatter", height = "500px")
    )
  ),
  
  nav_panel(
    "Données",
    card(
      card_header("Tableau filtré"),
      DTOutput("table_cars")
    )
  )
)

server <- function(input, output, session) {
  
  observeEvent(input$reset, {
    updateSelectizeInput(session, "marque", selected = character(0))
    updateSliderInput(session, "annee",
                      value = c(min(cars$model_year, na.rm = TRUE),
                                max(cars$model_year, na.rm = TRUE)))
    updateCheckboxInput(session, "sans_extremes", value = TRUE)
  })
  
  df_filtre <- reactive({
    d <- cars |>
      filter(model_year >= input$annee[1], model_year <= input$annee[2])
    
    if (length(input$marque) > 0) {
      d <- d |> filter(brand %in% input$marque)
    }
    if (isTRUE(input$sans_extremes)) {
      d <- d |> filter(price <= seuil_p99)
    }
    d
  })
  
  output$vb_n    <- renderText(comma(nrow(df_filtre())))
  output$vb_prix <- renderText({
    req(nrow(df_filtre()) > 0)
    dollar(median(df_filtre()$price, na.rm = TRUE))
  })
  output$vb_km   <- renderText({
    req(nrow(df_filtre()) > 0)
    paste(comma(median(df_filtre()$milage, na.rm = TRUE)), "mi")
  })
  
  output$plot_dist <- renderPlotly({
    req(nrow(df_filtre()) > 0)
    p <- ggplot(df_filtre(), aes(x = price)) +
      geom_histogram(bins = 35, fill = "#2C3E50", color = "white") +
      scale_x_continuous(labels = label_dollar()) +
      labs(x = "Prix affiché (USD)", y = "Effectif") +
      theme_minimal()
    ggplotly(p)
  })
  
  output$plot_scatter <- renderPlotly({
    req(nrow(df_filtre()) > 0)
    p <- ggplot(
      df_filtre(),
      aes(x = milage, y = price, color = accident,
          text = paste0(brand, " ", model, " (", model_year, ")",
                        "<br>Prix : ", dollar(price),
                        "<br>Km : ", comma(milage), " mi"))
    ) +
      geom_point(alpha = 0.55) +
      scale_x_continuous(labels = label_comma()) +
      scale_y_log10(labels = label_dollar()) +
      labs(x = "Kilométrage (mi)", y = "Prix (USD, log10)", color = "Accident") +
      theme_minimal()
    ggplotly(p, tooltip = "text")
  })
  
  output$table_cars <- renderDT({
    datatable(df_filtre(), options = list(pageLength = 10, scrollX = TRUE),
              filter = "top")
  })
}

shinyApp(ui, server)