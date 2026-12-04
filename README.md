# Otimização de Roteiros Turísticos com Restrição de Tempo utilizando Algoritmo Genético

## Sobre o projeto

Este projeto implementa um **Algoritmo Genético (AG)** para otimizar roteiros turísticos considerando uma quantidade limitada de tempo disponível para visitação.

O problema consiste em selecionar e ordenar atrações turísticas de forma que seja possível visitar a maior quantidade de atrações possível, respeitando o tempo máximo estabelecido, incluindo os deslocamentos entre os pontos e o retorno ao local de partida.

A solução utiliza coordenadas geográficas simplificadas para calcular as distâncias entre as atrações e estimar os respectivos tempos de deslocamento.

## Objetivo

Maximizar a quantidade de atrações turísticas visitadas em um único roteiro, respeitando a restrição de tempo disponível.

## Características do problema

- **Quantidade de atrações:** 10.
- **Tempo máximo disponível:** 480 minutos (8 horas).
- **Ponto de partida:** coordenadas (0, 0).
- **Velocidade média de deslocamento:** 30 km/h.
- **Distância:** calculada utilizando a distância euclidiana entre as coordenadas.
- **Retorno:** o roteiro considera o retorno ao ponto de partida.

Cada atração possui:
- Nome;
- Tempo necessário para visitação;
- Coordenadas X e Y.

## Algoritmo Genético

A implementação utiliza os seguintes componentes:

| Componente | Estratégia |
|---|---|
| Representação do indivíduo | Permutação das atrações |
| População inicial | Indivíduos gerados aleatoriamente |
| Função fitness | Quantidade de atrações visitadas |
| Seleção | Torneio com 3 competidores |
| Cruzamento | Cruzamento baseado em ordem |
| Mutação | Troca de posições (Swap Mutation) |
| Elitismo | Preservação dos 2 melhores indivíduos |

### Parâmetros utilizados

| Parâmetro | Valor |
|---|---:|
| Tamanho da população | 50 |
| Número de gerações | 400 |
| Taxa de cruzamento | 0,80 |
| Taxa de mutação | 0,10 |
| Elitismo | 2 |

### Avaliação da solução

A função fitness percorre a sequência de atrações de cada indivíduo e verifica se cada nova atração pode ser adicionada sem ultrapassar o limite de tempo.

Para isso, são considerados:
- Tempo de deslocamento até a atração;
- Tempo de visitação;
- Tempo necessário para retornar ao ponto de partida.

Caso a inclusão de uma atração ultrapasse o limite disponível, ela não é adicionada ao roteiro.

A fitness corresponde à quantidade total de atrações efetivamente visitadas. Portanto, quanto maior o valor, melhor a solução encontrada.

## Visualização dos resultados

Ao executar o algoritmo, são apresentados:

1. Sequência das atrações selecionadas;
2. Quantidade de atrações visitadas;
3. Tempo total utilizado;
4. Tempo restante disponível;
5. Histórico de convergência do algoritmo;
6. Representação gráfica do melhor roteiro encontrado.

O projeto gera dois gráficos:

- **Gráfico de convergência:** apresenta a evolução da melhor fitness ao longo das gerações.
- **Grafo direcionado do roteiro:** representa o percurso desde o ponto de partida, passando pelas atrações selecionadas, até o retorno à origem.

## Tecnologias utilizadas

- R
- RStudio
- Git
- GitHub

A implementação utiliza funções nativas do R, sem dependência de bibliotecas externas de otimização.

## Como executar

1. Clone este repositório:

```bash
git clone https://github.com/santos-nicole/otimizacao-roteiros-algoritmo-genetico.git
```

2. Abra a pasta do projeto no RStudio.

3. Abra o arquivo `algoritmo_genetico.R`.

4. Execute o script para inicializar a população, realizar as gerações e visualizar os resultados.

## Estrutura do projeto

```text
otimizacao-roteiros-algoritmo-genetico/
│
├── algoritmo_genetico.R
├── otimizacao-roteiros-ag.Rproj
├── .gitignore
└── README.md
```

## Autora

**Nicole Caroline Santos**

Graduanda em Engenharia de Computação pelo Instituto Federal de Minas Gerais (IFMG) – Campus Bambuí.

Projeto desenvolvido no contexto acadêmico, envolvendo conceitos de Inteligência Artificial, Algoritmos Genéticos e Otimização Combinatória.

---

*Projeto acadêmico de otimização de roteiros turísticos utilizando Algoritmos Genéticos.*