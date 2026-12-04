#Otimização de roteiros turísticos com restrição de tempo utilizando
#Algoritmo Genético

#dados das atrações
atracoes <- data.frame(
  
  id = 1:10,
  
  #nomes das atrações turísticas disponíveis
  nome = c(
    "Museu",
    "Igreja Historica",
    "Parque",
    "Cachoeira",
    "Mirante",
    "Praca Central",
    "Jardim Botanico",
    "Centro Cultural",
    "Lago",
    "Monumento"
  ),
  
  #tempo de duração da visitação de cada atração (em min)
  tempo_visita = c(
    90,
    60,
    80,
    120,
    40,
    30,
    70,
    60,
    50,
    40
  ),
  
  #coordenadas
  x = c(2,4,6,8,3,5,7,9,1,6),
  
  y = c(3,7,2,8,9,5,6,3,8,1)
  
)

#ponto de partida
inicio <- c(x = 0, y = 0)

#tempo máximo disponível para ir nas atrações (em min)
tempo_max <- 480

#velocidade média para calcular o tempo de uma atração até a outra
vel <- 30

#------------------------------------
#Cálculo das distâncias

n <- nrow(atracoes)

#matriz das distâncias entre as atrações, incluindo ponto de partida
distancias <- matrix(0, nrow = n + 1, ncol = n + 1)

#coordenadas, incluindo o ponto de partida (0,0)
coord <- rbind(
  inicio,
  as.matrix(atracoes[,c("x","y")])
)

#calcular as distâncias entre todos os pontos
for(i in 1:(n+1)){
  for(j in 1:(n+1)){
    
    distancias[i,j] <- sqrt(
      (coord[i,1] - coord[j, 1])^2 + (coord[i,2] - coord[j,2])^2
    )
    
    
  } #for do j (coluna)
} #for do i (linha)

#converter distancia em minutos
tempos_desloc <- (distancias / vel) * 60

funcaofit <- function(roteiro){
  
  tempo_utilizado <- 0
  
  #define ponto atual como o ponto de partida (ele é o 1 na matriz)
  ponto_atual <- 1
  
  visitadas <- c()
  
  for(atracao in roteiro){
    
    #posicao da atracao na matriz
    destino <- atracao + 1
    
    #tempo de deslocamento até a atração
    deslocamento <- tempos_desloc[
      ponto_atual, destino
    ]
    
    #tempo de visitação
    visita <- atracoes$tempo_visita[atracao]
    
    #tempo de retorno ao ponto de partida
    retorno <- tempos_desloc[destino, 1]
    
    #tempo total caso a atração seja adicionada
    novo_tempo <- tempo_utilizado + deslocamento + visita + retorno
    
    #verifica se a atração cabe no roteiro
    if(novo_tempo <= tempo_max){
      
      tempo_utilizado <- tempo_utilizado + deslocamento + visita
      ponto_atual <- destino
      visitadas <- c(visitadas,atracao)
      
    }
    
  }
  
  #calcula o retorno final
  tempo_retorno <- tempos_desloc[ponto_atual, 1]
  
  tempo_tot <- tempo_utilizado + tempo_retorno
  
  #quantidade de atracoes visitadas
  qtde <- length(visitadas)
  
  return(list(
    fitness = qtde,
    roteiro = visitadas,
    tempo_total = tempo_tot
  ))
  
}

#-------------------------
#População inicial

tam_pop <- 50

criar_indiv <- function(){
  
  return(sample(1:n, n))
}

criar_pop <- function(){
  
  pop <- vector("list", tam_pop)
  
  for(i in 1:tam_pop){
    
    pop[[i]] <- criar_indiv()
  }
  
  return(pop)
}

populacao <- criar_pop()

#-----------------------------
#Seleção por torneio

selecionar_pai <- function(populacao){
  
  #selecionar 3 indivíduos aleatórios
  competidores <- sample(1:length(populacao), 3)
  
  #avaliar os competidores
  fitness <- sapply(
    populacao[competidores],
    function(ind) funcaofit(ind)$fitness
  )
  
  vencedor <- competidores[which.max(fitness)]
  
  return(populacao[[vencedor]])
}

#---------------------------------
#Cruzamento

cruzamento <- function(pai1, pai2){
  
  tamanho <- length(pai1)
  
  #escolher dois pontos de corte
  cortes <- sort(sample(1:tamanho, 2))
  
  inicio_corte <- cortes[1]
  fim_corte <- cortes[2]
  
  #criar filho vazio
  filho <- rep(NA, tamanho)
  
  #copiar segmento do primeiro pai
  filho[inicio_corte:fim_corte] <- pai1[inicio_corte:fim_corte]
  
  #posições em ordem circular, começando depois do corte
  posicoes <- ((fim_corte - 1 + seq_len(tamanho)) %% tamanho) + 1
  
  #genes do segundo pai, na mesma ordem circular
  genes <- pai2[posicoes]
  
  #remover genes que já estão no segmento copiado
  genes <- genes[
      !genes %in% filho[inicio_corte:fim_corte]
    ]
  
  #preenche as posições vazias
  posicoes_vazias <- posicoes[
    !posicoes %in% inicio_corte:fim_corte
  ]
  
  filho[posicoes_vazias] <- genes
  
  return(filho)
  
}

#----------------------------
#Mutação

mutacao <- function(individuo, taxa_mutacao){
  
  for(i in 1:length(individuo)){
    
    sorteio <- runif(1, 0, 1)
    
    if(sorteio < taxa_mutacao){
      
      outra_posicao <- sample(1:length(individuo), 1)
      
      aux <- individuo[i]
      individuo[i] <- individuo[outra_posicao]
      individuo[outra_posicao] <- aux
    
    }
  }
  
  return(individuo)
}

#---------------------------
#Algoritmo Genético

algoritmo_genetico <- function(){
  
  #parâmetros
  geracoes <- 400
  taxa_cruzamento <- 0.80
  taxa_mutacao <- 0.10
  elitismo <- 2
  
  #gerar população inicial
  populacao <- criar_pop()
  
  #vetor para guardar a melhor fitness de cada geração
  historico <- numeric(geracoes)
  
  #evolução
  for(geracao in 1:geracoes){
    
    #calcular a fitness de todos os indivíduos
    fitness <- sapply(
      populacao,
      function(ind) funcaofit(ind)$fitness
    )
    
    #identificar os melhores indivíduos
    melhores <- order(fitness, decreasing = TRUE)
    
    #guarda o melhor resultado
    historico[geracao] <- fitness[melhores[1]]
    
    nova_pop <- list()
    
    #elitismo
    
    for(i in 1:elitismo){
      
      nova_pop[[i]] <- populacao[[melhores[i]]]
    }
    
    while(length(nova_pop) < tam_pop){
      
      pai1 <- selecionar_pai(populacao)
      pai2 <- selecionar_pai(populacao)
      
      if(runif(1) < taxa_cruzamento){
        
        filho <- cruzamento(pai1, pai2)
      }
      else{
        
        filho <- pai1
      }
        
      filho <- mutacao(filho, taxa_mutacao)
      
      nova_pop[[length(nova_pop) + 1]] <- filho
      
    }
    
    populacao <- nova_pop
    
  }
  
  fitness_final <- sapply(
    populacao, function(ind) funcaofit(ind)$fitness
  )
  
  melhor_ind <- populacao[[which.max(fitness_final)]]
  melhor_fit <- funcaofit(melhor_ind)
  
  return(list(
    individuo = melhor_ind,
    fit = melhor_fit,
    hist = historico
  ))
  
}

#-------------------------------
#Execução do algoritmo

resultado_ag <- algoritmo_genetico()

melhor <- resultado_ag$fit

print(resultado_ag$hist)

cat("Menor fitness:", min(resultado_ag$hist), "\n")
cat("Maior fitness:", max(resultado_ag$hist), "\n")
cat("Fitness inicial:", resultado_ag$hist[1], "\n")
cat("Fitness final:", resultado_ag$hist[400], "\n")

#exibir resultados
cat("\n===== MELHOR ROTEIRO ENCONTRADO =====\n")

cat("\nAtracoes visitadas:\n")

for (i in melhor$roteiro) {
  
  cat("-", atracoes$nome[i], "\n")
  
}

cat("\nQuantidade de atracoes:",
    melhor$fitness, "\n")

cat("Tempo total utilizado:",
    round(melhor$tempo_total, 2), "minutos\n")

cat("Tempo disponivel:",
    (tempo_max), "minutos\n")

cat("Tempo restante:",
    round((tempo_max - melhor$tempo_total), 2),
    "minutos\n")

#--------------------------------
#Grafico de convergencia

plot(
  1:length(resultado_ag$hist),
  resultado_ag$hist,
  type = "l",
  col = "darkgreen",
  lwd = 2,
  main = "Convergencia do Algoritmo Genetico",
  xlab = "Geracoes",
  ylab = "Melhor Fitness",
  ylim = c(0, n),
  xlim = c(1, length(resultado_ag$hist))
)

grid()

points(
  1:length(resultado_ag$hist),
  resultado_ag$hist,
  pch = 16,
  col = "darkgreen",
  cex = 0.5
)

legend(
  "bottomright",
  legend = "Melhor fitness",
  col = "darkgreen",
  lty = 1,
  lwd = 2
)

#--------------------------------
#Visualizacao do roteiro como grafo direcionado

#Identificar as atrações visitadas
visitadas <- melhor$roteiro

#Criar a sequencia do percurso:
#Partida -> atrações -> Partida
rota <- c(1, visitadas + 1, 1)

#Coordenadas dos pontos do percurso
coord_rota <- coord[rota, ]

#Limites do grafico
limite_x <- range(coord[,1]) + c(-2, 3)
limite_y <- range(coord[,2]) + c(-2, 2)

#Criar grafico vazio
plot(
  coord[,1],
  coord[,2],
  type = "n",
  xlim = limite_x,
  ylim = limite_y,
  asp = 1,
  main = "Melhor Roteiro Turistico",
  xlab = "Coordenada X (km)",
  ylab = "Coordenada Y (km)"
)

grid()

#Mostrar todas as atrações disponíveis em cinza
points(
  atracoes$x,
  atracoes$y,
  pch = 21,
  bg = "gray80",
  col = "gray40",
  cex = 1.5
)

#Desenhar as setas indicando a direção do percurso
if(length(rota) > 1){
  
  for(i in 1:(length(rota) - 1)){
    
    arrows(
      x0 = coord_rota[i,1],
      y0 = coord_rota[i,2],
      x1 = coord_rota[i+1,1],
      y1 = coord_rota[i+1,2],
      col = "darkgreen",
      lwd = 2,
      length = 0.12
    )
    
  }
  
}

#Destacar as atrações visitadas
if(length(visitadas) > 0){
  
  pontos_visitados <- visitadas + 1
  
  points(
    coord[pontos_visitados,1],
    coord[pontos_visitados,2],
    pch = 21,
    bg = "orange",
    col = "darkorange",
    cex = 2
  )
  
  #Numerar as atrações na ordem de visitação
  for(i in seq_along(visitadas)){
    
    atracao <- visitadas[i]
    
    text(
      coord[atracao + 1,1],
      coord[atracao + 1,2],
      labels = paste(i, "-", atracoes$nome[atracao]),
      pos = 3,
      cex = 0.7,
      col = "darkred"
    )
    
  }
  
}

#Destacar o ponto de partida e chegada
points(
  inicio["x"],
  inicio["y"],
  pch = 22,
  bg = "darkgreen",
  col = "darkgreen",
  cex = 2
)

text(
  inicio["x"],
  inicio["y"],
  labels = "Partida / Chegada",
  pos = 3,
  cex = 0.8,
  font = 2
)

#Legenda
legend(
  "bottomright",
  legend = c(
    "Partida / Chegada",
    "Atração visitada",
    "Atração não visitada",
    "Direção do percurso"
  ),
  pch = c(22, 21, 21, NA),
  col = c("darkgreen", "darkorange", "gray40", "darkgreen"),
  pt.bg = c("darkgreen", "orange", "gray80", NA),
  lty = c(NA, NA, NA, 1),
  lwd = c(NA, NA, NA, 2),
  cex = 0.7
)

