# Como instalar e rodar os programas MIPS

## 1. Verificação

Para saber se o simulador já está instalado:

```bash
which spim
```

Se não aparecer nenhum caminho, o `spim` não está instalado.

## 2. Instalação no Ubuntu

No seu terminal local, rode exatamente:

```bash
sudo apt-get update
sudo apt-get install -y spim
```

Depois confirme:

```bash
spim -v
```

## 3. Arquivos criados

- `mips_spim/switch_dispatch_spim.asm`
- `mips_spim/threaded_dispatch_spim.asm`
- `mips_spim/run_mips_compare.sh`
- `mips_spim/DIAGRAMAS_DISPATCH.md`

## 4. Como rodar cada programa separadamente

### Switch dispatch

```bash
spim -file mips_spim/switch_dispatch_spim.asm
```

### Direct threading

```bash
spim -file mips_spim/threaded_dispatch_spim.asm
```

## 5. Como rodar os dois de uma vez

Primeiro torne o script executável:

```bash
chmod +x mips_spim/run_mips_compare.sh
```

Depois execute:

```bash
./mips_spim/run_mips_compare.sh
```

## 6. O que esperar na saída

Cada programa imprime:

- um trace de 1 iteração mostrando os handlers acionados
- um benchmark de 1000 iterações
- total de bytecodes executados
- total de branches de dispatch
- resultado final em `vm_mem[0]`
- topo final da pilha

### Saída esperada do trace

```text
PUSH PUSH ADD PUSH SUB STORE LOAD HALT
```

### Totais esperados

Switch:

- `Bytecodes executados: 8000`
- `Branches de dispatch: 23000`
- `Resultado final vm_mem[0]: 25`
- `Topo final da pilha: 25`

Threading:

- `Bytecodes executados: 8000`
- `Branches de dispatch: 8000`
- `Resultado final vm_mem[0]: 25`
- `Topo final da pilha: 25`

## 7. Como usar os diagramas

Abra:

```bash
less mips_spim/DIAGRAMAS_DISPATCH.md
```

Se você subir isso para o GitHub, os diagramas Mermaid serão renderizados automaticamente na interface web.
