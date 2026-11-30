# Relatório: Trabalhos 2 e 3 de Programação Funcional

Notas para a apresentação. Para cada problema: o que foi pedido, como foi resolvido e as perguntas que o professor deve fazer.

Os dois trabalhos seguem a receita de projeto dos slides:

1. **Definição de dados**: "Uma ABB é empty ou (no ...)".
2. **Assinatura**: `;; ABB Número -> ABB`.
3. **Propósito**: um comentário dizendo o que a função devolve.
4. **Exemplos**: `check-equal?` do `rackunit`, como em `exemplos/soma-lista.rkt`.
5. **Implementação**: segue o modelo do tipo de dado (`cond` com um caso para `empty` e um para o nó ou o `first`/`rest`).

Nenhuma variável muda de valor. Toda repetição é feita por recursão, e as estruturas são "alteradas" com `struct-copy`, que devolve uma cópia nova (a original não muda).

Para rodar os testes: `racket arquivo.rkt`. Se não aparecer nada, todos os `check-equal?` passaram.

---

## Trabalho 2

### Problema 1: Árvore binária de busca (`01_arvore_binaria_busca.rkt`)

**Definição de dados**

```racket
(struct no (chave esq dir) #:transparent)
;; Uma ABB é
;; - empty; ou
;; - (no Número ABB ABB)
```

É a mesma estrutura do slide 06 (`no` com `valor esq dir`), com o campo renomeado para `chave`. O `#:transparent` serve para o `check-equal?` comparar duas árvores pelo conteúdo e para o Racket mostrar os campos ao imprimir.

As árvores de exemplo `t0`..`t3` vão crescendo, como no slide de altura da árvore. `t3` é a árvore completa:

```
        10
       /  \
      5    15
     / \   / \
    3   7 12  18
```

**a) `insere-abb`**

- Árvore vazia: devolve um nó novo com a chave e dois filhos vazios.
- Chave menor que a raiz: copia a raiz trocando `esq` pelo resultado de inserir na subárvore esquerda.
- Chave maior: o mesmo, do lado direito.
- Chave igual: devolve `t` como está. O enunciado diz que as chaves da esquerda são *menores* e as da direita *maiores*, então não há chaves repetidas.

**c) `busca-abb`**

Desce pela árvore comparando a chave: se for igual, devolve a subárvore daquele nó; se for menor, vai para a esquerda; se for maior, vai para a direita; se chegar em `empty`, a chave não existe e a função devolve `empty`.

Se perguntarem por que devolve a subárvore e não `#t`/`#f`: o enunciado pede "buscar um **nó**". Devolver o nó dá acesso à chave e aos filhos, e `empty` indica que não achou.

**b) `remove-abb`**

É a mais trabalhosa. Primeiro desce até achar a chave, como na busca, reconstruindo o caminho com `struct-copy`. Quando acha o nó, há três casos:

| Caso | O que acontece |
|---|---|
| Não tem filho esquerdo (inclui folha) | o nó é trocado pelo filho direito |
| Não tem filho direito | o nó é trocado pelo filho esquerdo |
| Tem os dois filhos | a chave passa a ser a do **sucessor** (menor chave da subárvore direita), e o sucessor é removido da subárvore direita |

O sucessor é encontrado pela função auxiliar `menor-chave`, que vai sempre para a esquerda até não ter mais filho esquerdo.

Por que o sucessor funciona: ele é maior que tudo o que está à esquerda (porque está na subárvore direita) e menor que tudo o que sobra à direita (porque é o menor de lá). Então a propriedade da ABB continua valendo.

Se a chave não existe, a recursão chega em `empty` e devolve `empty`; o resto da árvore é reconstruído igual ao original.

Os exemplos cobrem: árvore vazia, chave inexistente, remover o único nó, folha, nó só com filho direito, nó só com filho esquerdo, nó com dois filhos, raiz com dois filhos, e o caso em que o sucessor tem um filho à direita.

---

### Problema 2: Investimento do Luiz (`02_investimento.rkt`)

**Definição de dados:** Dinheiro (número ≥ 0), Porcentagem (10 = 10% ao mês), Meses (natural).

**`aplica-rendimento`** (auxiliar): `valor + valor * p/100`. Fica separada porque as duas funções principais precisam dela.

**a) `total-acumulado r p t`**

A interpretação usada: Luiz deposita `r` no **começo** do mês e o rendimento é aplicado no **final** do mês. A recursão é sobre o número natural `t`:

- `t = 0`: ainda não depositou nada, o total é 0.
- `t > 0`: pega o total do mês anterior `(total-acumulado r p (sub1 t))`, soma o depósito `r` e aplica o rendimento.

Exemplo com r = 100 e p = 10%:

| Mês | Conta | Total |
|---|---|---|
| 1 | (0 + 100) × 1,1 | 110 |
| 2 | (110 + 100) × 1,1 | 231 |
| 3 | (231 + 100) × 1,1 | 364,1 |

Se o professor perguntar sobre a ordem (depósito antes ou depois do rendimento): o enunciado não diz. Escolhemos depositar no começo do mês, que é o caso mais comum. Para depositar no final, bastaria somar `r` depois de aplicar o rendimento.

**b) `tempo-para-ultrapassar r p m`**

Aqui não dá para saber de antemão quantos meses serão, então a recursão é sobre o **saldo**, usando a auxiliar `meses-ate-ultrapassar r p m saldo`:

- Se `saldo > m`, já passou: faltam 0 meses.
- Senão, faltam 1 mês a mais do que o necessário a partir do saldo do mês seguinte, `(aplica-rendimento (+ saldo r) p)`.

`tempo-para-ultrapassar` só chama a auxiliar com saldo inicial 0.

Pontos para mencionar:

- O enunciado diz **ultrapassar**, então a comparação é `>` e não `>=`. Por exemplo, com r = 250 e p = 0 o saldo chega a exatamente 1000 no mês 4, mas só passa de 1000 no mês 5.
- Não recalcula `total-acumulado` a cada mês. O saldo vai sendo carregado no parâmetro, então cada mês é calculado uma vez só.
- Precisa de `r > 0`; com `r = 0` o saldo fica 0 e a recursão não termina. Isso está escrito no comentário da função.

---

### Problema 3: `scan` (`03_scan.rkt`)

```racket
;; (X Y -> X) X Lista(Y) -> Lista(X)
(define (scan f ini lst)
  (cond
    [(empty? lst) empty]
    [else
     (define proximo (f ini (first lst)))
     (cons proximo
           (scan f proximo (rest lst)))]))
```

É uma função de alta ordem porque recebe outra função (`f`) como argumento, como `map`, `filter` e `foldr` do slide 07.

O que garante a regra de **não recomputar**: o resultado de cada passo (`proximo`) vira o `ini` da chamada recursiva. Em `(scan + 2 (list 9 3 1 7))`:

| Chamada | Conta feita | Elemento gerado |
|---|---|---|
| `(scan + 2 '(9 3 1 7))` | 2 + 9 | 11 |
| `(scan + 11 '(3 1 7))` | 11 + 3 | 14 |
| `(scan + 14 '(1 7))` | 14 + 1 | 15 |
| `(scan + 15 '(7))` | 15 + 7 | 22 |

A soma 2 + 9 acontece uma vez só. Cada elemento custa uma aplicação de `f`, então são n aplicações no total. Uma versão ingênua, que fizesse um `foldl` desde o começo para cada posição, faria 1 + 2 + … + n aplicações.

O `define` dentro do `cond` é o mesmo recurso usado no slide de `maiores-strings` (`(define tmax ...)`). Ele existe para não chamar `f` duas vezes: uma para o `cons` e outra para a recursão.

A assinatura usa `X` e `Y` porque o tipo do acumulador pode ser diferente do tipo dos elementos da lista.

Os exemplos incluem os cinco do enunciado e outros com `-` (mostra que a ordem dos argumentos de `f` é `(f acumulado elemento)`), `string-append` e `max`.

---

## Trabalho 3: Contador de palavras (`terceiro_trabalho/base.rkt`)

**Objetivo:** ler um arquivo de texto, contar quantas vezes cada palavra aparece e escrever as N mais frequentes, uma por linha, no formato `palavra contagem`. Empates são decididos pela ordem alfabética, com maiúsculas antes de minúsculas.

O `base.rkt` do professor já fazia a leitura dos argumentos e dos arquivos. Faltava implementar `conta-palavras`, que recebe o texto inteiro como uma string e o N, e devolve a string de saída.

### Estrutura em memória

```racket
(struct no-palavra (palavra cont esq dir) #:transparent)  ; nó da árvore
(struct par (palavra cont) #:transparent)                 ; palavra + contagem
```

A contagem é guardada numa **árvore binária de busca ordenada pela palavra**, a mesma ideia do problema 1 do trabalho 2, mas cada nó também guarda quantas vezes a palavra apareceu. O enunciado pede que as informações fiquem numa estrutura em memória principal, e é isso que a árvore faz.

Por que usar uma árvore e não uma lista: para contar, é preciso achar a palavra a cada ocorrência. Numa lista isso percorre tudo; na árvore desce só por um caminho (em média log n passos). Em *Moby Dick* (cerca de 214 mil palavras, sendo uns 17 mil palavras diferentes), essa diferença é grande.

### O fluxo de `conta-palavras`

```racket
(define (conta-palavras text n)
  (define pares (arvore->lista (conta-na-arvore (string-split text))))
  (foldr string-append
         ""
         (map par->linha (primeiros (quicksort pares) n))))
```

1. **`string-split`**: quebra o texto nos espaços, quebras de linha e tabs. Pontuação continua grudada na palavra (`"Alice,"` é diferente de `"Alice"`), que é o que as saídas de referência do professor esperam.
2. **`conta-na-arvore`**: `foldr insere-palavra empty lst`. Insere as palavras uma por uma, começando da árvore vazia. É o mesmo padrão do `ordena` com `foldr insere-ordenado` do slide 07.
3. **`insere-palavra`**: igual à inserção na ABB, com uma diferença: quando a palavra já existe, em vez de devolver a árvore igual, devolve uma cópia do nó com `cont + 1`.
4. **`arvore->lista`**: percorre a árvore e gera uma lista de `par`, um por palavra diferente.
5. **`quicksort`**: ordena os pares (detalhes abaixo).
6. **`primeiros`**: pega os N primeiros. Se a lista tiver menos que N, devolve a lista toda (Obs. 2 do enunciado).
7. **`par->linha`** com `map`: transforma cada par em `"palavra contagem\n"` usando `format`, como sugere o enunciado.
8. **`foldr string-append ""`**: junta todas as linhas numa string só.

### Ordenação

O enunciado proíbe usar funções prontas de ordenação (`sort`). O quicksort é o do slide 07, trocando `<` e `>` por uma comparação própria:

```racket
(define (vem-antes? a b)
  (or (> (par-cont a) (par-cont b))
      (and (= (par-cont a) (par-cont b))
           (string<? (par-palavra a) (par-palavra b)))))
```

- Maior contagem vem antes, o que dá a ordem decrescente.
- Com a mesma contagem, vem antes a palavra menor pelo `string<?`. O `string<?` compara pelos códigos dos caracteres, e no ASCII `A..Z` vem antes de `a..z`. Isso dá exatamente a ordem pedida `A < B < ... < Z < ... < a < b`.

```racket
(define (quicksort lst)
  (if (empty? lst)
      empty
      (let ([pivo (first lst)])
        (append (quicksort (filter (curryr vem-antes? pivo) lst))
                (list pivo)
                (quicksort (filter (curry vem-antes? pivo) lst))))))
```

- `(curryr vem-antes? pivo)` é a função `x ↦ (vem-antes? x pivo)`: seleciona quem vem **antes** do pivô.
- `(curry vem-antes? pivo)` é a função `x ↦ (vem-antes? pivo x)`: seleciona quem vem **depois** do pivô.
- O próprio pivô não entra em nenhum dos dois `filter`, porque `vem-antes?` de um par com ele mesmo dá `#f`. Ele é colocado no meio com `(list pivo)`.
- Não se perde nenhum elemento porque a lista não tem palavras repetidas (a árvore já juntou as repetidas). Dois pares diferentes sempre têm um que vem antes do outro.

Isso é **recursão generativa** (slide 07): as chamadas recursivas são feitas sobre listas novas, geradas pelo `filter`, e não sobre o `rest` da lista.

### Testes

Existem `check-equal?` para todas as funções, incluindo um teste de `conta-palavras` com empate entre maiúsculas e minúsculas (`"o a O A o"` → `o 2`, `A 1`, `O 1`).

Também rodei o programa nos 17 textos da pasta `textos` com N maior que o número de palavras e comparei com os arquivos da pasta `outputs`: **os 17 ficaram idênticos**.

Para rodar:

```
racket base.rkt -i textos/carroll-alice.txt -o saida.txt -n 5
```

A saída é:

```
the 1642
and 872
to 729
a 615
it 595
```

---

## Perguntas que o professor pode fazer

- **Onde está a "mudança de estado"?** Em lugar nenhum. `struct-copy` cria um nó novo; a árvore antiga continua existindo sem alteração. Não há `set!`.
- **Por que `foldr` para montar a árvore?** É o padrão "combinar o primeiro com o resultado do resto" visto no `ordena` do slide 07. A função combinadora é `insere-palavra`, e a base é a árvore vazia.
- **A árvore pode ficar desbalanceada?** Pode: se as palavras viessem em ordem alfabética, ela viraria uma lista. Num texto normal as palavras vêm misturadas, então a árvore fica razoável. Balancear (AVL, rubro-negra) não era pedido.
- **Qual a diferença entre recursão estrutural e generativa?** `insere-abb`, `scan` e `total-acumulado` são estruturais: recursão no filho, no `rest` ou em `t - 1`. `quicksort` e `meses-ate-ultrapassar` são generativas: recursão em listas filtradas ou num saldo novo calculado.
- **O que é `curry` e `curryr`?** Aplicação parcial (slide 07). `curry` fixa os argumentos da esquerda e `curryr` os da direita.
