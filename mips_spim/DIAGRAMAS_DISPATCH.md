# Diagramas de dispatch em MIPS

Os diagramas abaixo mostram exatamente qual módulo é acionado em cada arquitetura e como as iterações acontecem.

## 1. Switch dispatch

```mermaid
flowchart TD
    A[main] --> B[benchmark_loop]
    B --> C[fetch opcode]
    C --> D{opcode == PUSH?}
    D -- sim --> H1[handle_push]
    D -- nao --> E{opcode == ADD?}
    E -- sim --> H2[handle_add]
    E -- nao --> F{opcode == SUB?}
    F -- sim --> H3[handle_sub]
    F -- nao --> G{opcode == LOAD?}
    G -- sim --> H4[handle_load]
    G -- nao --> I{opcode == STORE?}
    I -- sim --> H5[handle_store]
    I -- nao --> J{opcode == HALT?}
    J -- sim --> H6[handle_halt]
    H1 --> C
    H2 --> C
    H3 --> C
    H4 --> C
    H5 --> C
    H6 --> K[fim da iteracao]
    K --> B
```

Leitura:

- o dispatch passa por comparações em cadeia
- só depois ele entra no handler
- todos os handlers voltam ao mesmo ponto central de dispatch

## 2. Direct threading

```mermaid
flowchart TD
    A[main] --> B[benchmark_loop]
    B --> C[fetch opcode]
    C --> D[indexar thread_table com opcode]
    D --> E[carregar endereco do handler]
    E --> F[jr handler]
    F --> H1[th_push]
    F --> H2[th_add]
    F --> H3[th_sub]
    F --> H4[th_load]
    F --> H5[th_store]
    F --> H6[th_halt]
    H1 --> C
    H2 --> C
    H3 --> C
    H4 --> C
    H5 --> C
    H6 --> K[fim da iteracao]
    K --> B
```

Leitura:

- não existe cadeia de comparações
- o opcode vira índice na tabela
- o salto indireto ativa diretamente o módulo correspondente

## 3. Sequência de módulos acionados pelo programa de teste

Programa:

`PUSH 10 / PUSH 20 / ADD / PUSH 5 / SUB / STORE 0 / LOAD 0 / HALT`

```mermaid
sequenceDiagram
    participant L as loop de benchmark
    participant D as dispatch
    participant P as PUSH
    participant A as ADD
    participant S as SUB
    participant ST as STORE
    participant LD as LOAD
    participant H as HALT

    L->>D: iniciar iteracao
    D->>P: opcode 0
    P-->>D: retorna
    D->>P: opcode 0
    P-->>D: retorna
    D->>A: opcode 1
    A-->>D: retorna
    D->>P: opcode 0
    P-->>D: retorna
    D->>S: opcode 2
    S-->>D: retorna
    D->>ST: opcode 4
    ST-->>D: retorna
    D->>LD: opcode 3
    LD-->>D: retorna
    D->>H: opcode 5
    H-->>L: encerra iteracao
```

## 4. Diferença principal para explicar oralmente

Switch:

- `fetch -> comparar -> comparar -> comparar -> handler`

Threading:

- `fetch -> tabela -> handler`

O ganho estrutural do threading vem exatamente da remoção dessa cadeia de comparações.
