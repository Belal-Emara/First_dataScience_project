library(shiny)
library(arules)
library(dplyr)
library(readxl)
library(cluster)
library(shinythemes)

# clean data
clean_data <- function(data) {
  
  data<-distinct(data) # remove duplicated data
  data<-na.omit(data) # remove NA Values 
  
  #removing outliers
    boxplot(data[,'count'])
  outlier<-boxplot(data$count)$out
  data<- data[-which(data$count %in% outlier),]
  
   
  
  return(data)
}

# UI Definition
ui <- fluidPage(
 # shinythemes::themeSelector(),
   
 theme = shinytheme("paper"),
 
  titlePanel("  Data Analysis App  "),
  
  sidebarLayout(
    sidebarPanel(
      # File Input for CSV
      fileInput("file", "Choose CSV File", accept = ".csv"),
      # Number of Clusters Input
      numericInput("num_clusters", "Enter number of Clusters (2-4):", value = 2, min = 2, max = 4),
      # Apriori Support Input
      numericInput("support_input", "Enter The Apriori Support (0.001 - 1):", value = 0.05, min = 0.001, max = 1),
      # Apriori Confidence Input
      numericInput("confidence_input", "Enter The Apriori Confidence (0.001 - 1):", value = 0.2, min = 0.001, max = 1),
      # Analyze Data Button
      actionButton("analyze_button", "  Analyze  ")
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Dashboard",
                 fluidRow(
                   column(6, plotOutput("barplot_city")),
                   column(6, plotOutput("pie_chart_payment"))
                 ),
                 fluidRow(
                   column(6, plotOutput("scatterplot_age")),
                   column(6, plotOutput("boxplot_outliers"))
                 )
        ),
        tabPanel("K-Means Clustering", tableOutput("clusters_table")),
        tabPanel("Apriori Rules", verbatimTextOutput("apriori_rules_text")) 
  
               
      )
    )
  )
)

# Server Logic
server <- function(input, output) {
  
  # make an updated data
  data <- reactive({    
    req(input$file) #check that the user input the file 
    read.csv(input$file$datapath)
  })
  
  # cities comparison 
  output$barplot_city <- renderPlot({
    req(input$file)  # Ensure file is uploaded
    data1 <- data()
    data <- clean_data(data1) 

     D <- data.frame(city= data$city , total=data$total)
      DataByCity0<-aggregate(D$total,by=list(D$city),FUN=sum)
      names(DataByCity0)<-c("city","total_spending")
      DataByCity0$total_spending <- as.numeric(DataByCity0$total_spending)
        DataByCity<- arrange(DataByCity0,desc(total_spending))
      
    barplot(
      height = DataByCity$total_spending,
      names.arg= DataByCity$city,
      col = c("darkorange"),
      main =  "Compare total spending By City",
      las=3
      
    )
  })
  
  #payment comparison
  output$pie_chart_payment <- renderPlot({
    req(input$file)  # Ensure file is uploaded
    data <- data()
    cleaned <- clean_data(data)
    
    payment_counts <- table(cleaned$paymentType)
    x = payment_counts
    percentage = paste0(round(100*x/sum(x)),"%")
    pie(x, labels = percentage, main =  "payment methods comparison",col=c("darkgreen","gold"))
    legend("bottomright", legend = c("Cash", "Credit"), fill = c("darkgreen", "gold"))
  })
  
  #age comparison 
  output$scatterplot_age <- renderPlot({
    req(input$file) 
    data <- data() 
    data <- clean_data(data)
  
      Dg <- data.frame(age= data$age , total=data$total)
    DataByAge0<-aggregate(Dg$total,by=list(Dg$age),FUN=sum)
    names(DataByAge0)<-c("age","total_spending")
    DataByAge0$total_spending <- as.numeric(DataByAge0$total_spending)
    DataByAge <- arrange(DataByAge0,(total_spending))
    
    
    plot(
      x = DataByAge$age,
      y = DataByAge$total_spending,
      col = "darkblue",
      xlab = "Age",
      ylab = "Total Spending",
      main =  "Total Spending By Age"
    )
  })
  
  # distripution of totalspending 
  output$boxplot_outliers <- renderPlot({
    req(input$file) 
    data <- data()
    cleaned <- clean_data(data)
    
    boxplot(cleaned$total, main = "boxplot for total_spending " ,xlab="Total_spending", outline = T)
  })
 
  #clustring  
  output$clusters_table <- renderTable({
    req(input$file)  
    data1 <- data()
    data <- clean_data(data1)
      
    NumberOfCluster <- input$num_clusters
  
      if (NumberOfCluster >= 2 && NumberOfCluster <= 4) {
      unpreparedKmeans <- data.frame(customer=data$customer,age=data$age,total=data$total)
      # Sum all totoal spending for each person
      combinekmeans_total<-aggregate(unpreparedKmeans$total,by=list(unpreparedKmeans$customer),FUN=sum)  
      # trying to make customer age list equal to total spending list
      combinekmeans_age <- aggregate(unpreparedKmeans$age,by=list(unpreparedKmeans$customer),FUN=mean) 
      # finally making kmeans dataframe :)
      databeforeclustering<- data.frame(age=combinekmeans_age$x,'sum of total spending'=combinekmeans_total$x) 
      names(databeforeclustering)<-c("age","sum of total spending")
      databeforeclustering$`sum of total spending`<-as.numeric(databeforeclustering$`sum of total spending`)
      
      kmeansofData <- kmeans(databeforeclustering, centers = NumberOfCluster)
      #display Clusters
      DataFrame0 <-data.frame(customers=combinekmeans_age$Group.1,databeforeclustering,kmeansofData$cluster) 
      names(DataFrame0) <- c("Customer","Age","Total_spending","Cluster")
      DataFrame <- arrange(DataFrame0,desc(Total_spending))
      DataFrame
    } else {
      data.frame("Message" = "Please enter a number of clusters between 2 and 4.")
    }
    
    
      })
  #Association Rules
  output$apriori_rules_text <- renderPrint({
    req(input$file) 
    data <- data()
    support <- input$support_input
    confidence <- input$confidence_input
    
    # to convert excel data into transactional  data 
    transactions_itemsv1 <- paste(data$items, sep="\n")
    items_file <- write(transactions_itemsv1, file="transactions_data.txt") 
    tdata <- read.transactions("transactions_data.txt", sep=",") 
    
    apriori_rules <- apriori(tdata, parameter = list(supp = support, conf = confidence))
  
      #display number of rules
  
      print(apriori_rules) 
     
     inspect(head(sort(apriori_rules,by="confidence"),n=500)) 
     
     
  })
  
  
  
}


shinyApp(ui = ui, server = server)
