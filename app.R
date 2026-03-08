library(shiny)
library(tidyverse)
library(tidymodels)
library(bslib)

# Load the saved model
model <- readRDS("stroke_logistic_model.rds")

ui <- page_fluid(
  theme = bs_theme(bootswatch = "flatly"),
  
  tags$div(
    style = "background:#1a2a4a; padding:20px 30px; margin-bottom:20px;",
    tags$h3("Stroke Risk Prediction Tool",
            style = "color:white; margin:0; font-weight:600;"),
    tags$p("Enter patient characteristics to assess stroke risk.",
           style = "color:#aac4e0; margin:5px 0 0 0; font-size:0.9rem;")
  ),
  
  layout_columns(
    col_widths = c(6, 6),
    
    # Left column — inputs
    card(
      card_header("Patient Characteristics"),
      layout_columns(
        col_widths = c(6, 6),
        numericInput("age", "Age (years)", value = 50, min = 1, max = 100),
        numericInput("avg_glucose_level", "Avg Glucose Level",
                     value = 100, min = 50, max = 300),
        numericInput("bmi", "BMI", value = 25, min = 10, max = 100),
        selectInput("hypertension", "Hypertension",
                    choices = c("No" = 0, "Yes" = 1)),
        selectInput("heart_disease", "Heart Disease",
                    choices = c("No" = 0, "Yes" = 1)),
        selectInput("ever_married", "Ever Married",
                    choices = c("No", "Yes")),
        selectInput("work_type", "Work Type",
                    choices = c("Private", "Self-employed",
                                "Govt_job", "children",
                                "Never_worked")),
        selectInput("smoking_status", "Smoking Status",
                    choices = c("never smoked", "formerly smoked",
                                "smokes", "Unknown"))
      ),
      actionButton("predict", "Predict Stroke Risk",
                   class = "btn-primary btn-lg w-100",
                   style = "margin-top:10px;")
    ),
    
    # Right column — results
    card(
      card_header("Prediction Result"),
      tags$div(
        style = "min-height:200px; display:flex; flex-direction:column;
                 justify-content:center; align-items:center; padding:20px;",
        uiOutput("result_display")
      )
    )
  )
)

server <- function(input, output) {
  
  observeEvent(input$predict, {
    
    patient_data <- data.frame(
      gender            = "Male",
      age               = as.numeric(input$age),
      hypertension      = as.numeric(input$hypertension),
      heart_disease     = as.numeric(input$heart_disease),
      ever_married      = input$ever_married,
      work_type         = input$work_type,
      residence_type    = "Urban",
      avg_glucose_level = as.numeric(input$avg_glucose_level),
      bmi               = as.numeric(input$bmi),
      smoking_status    = input$smoking_status
    )
    
    prediction  <- predict(model, patient_data)
    probability <- predict(model, patient_data, type = "prob")
    
    prob_pct <- round(probability$.pred_1 * 100, 1)
    is_high  <- prediction$.pred_class == "1"
    
    output$result_display <- renderUI({
      tags$div(
        tags$div(
          style = paste0(
            "font-size:1.3rem; font-weight:700; padding:15px 25px;
             border-radius:8px; text-align:center; margin-bottom:20px;
             background:", if (is_high) "#fdecea" else "#eaf7ee", ";",
            "color:", if (is_high) "#c0392b" else "#1a7a3e", ";",
            "border-left: 5px solid ",
            if (is_high) "#c0392b" else "#1a7a3e", ";"
          ),
          if (is_high) "⚠ HIGH RISK" else "✓ LOW RISK"
        ),
        tags$p(
          if (is_high) {
            "This patient is predicted to be at elevated risk of stroke."
          } else {
            "This patient is predicted to be at low risk of stroke."
          },
          style = "text-align:center; color:#5a6a7a; font-size:0.95rem;"
        ),
        tags$div(
          style = "text-align:center; margin-top:10px;",
          tags$span("Stroke Probability",
                    style = "display:block; font-size:0.8rem;
                             color:#8a9ab0; letter-spacing:2px;
                             text-transform:uppercase;"),
          tags$span(paste0(prob_pct, "%"),
                    style = paste0(
                      "font-size:3rem; font-weight:700;",
                      "color:", if (is_high) "#c0392b" else "#1a7a3e", ";"
                    ))
        )
      )
    })
  })
}

shinyApp(ui, server)