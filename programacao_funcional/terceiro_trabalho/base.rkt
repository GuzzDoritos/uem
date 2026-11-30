#lang racket
(require rackunit)

(struct no-palavra (palavra cont esq dir) #:transparent)
;; Uma ArvorePalavras é
;; - empty; ou
;; - (no-palavra String Natural ArvorePalavras ArvorePalavras), onde
;;   no-palavra é uma estrutura com os campos palavra, cont (quantas vezes a
;;   palavra apareceu), esq e dir. As palavras de esq são menores que palavra
;;   e as de dir são maiores (comparação com string<?).

(struct par (palavra cont) #:transparent)
;; Um Par é (par String Natural), onde par é uma estrutura com a palavra e a
;; quantidade de vezes que ela apareceu no texto.

;; String ArvorePalavras -> ArvorePalavras
;; Insere a palavra na árvore t. Se a palavra já está em t, soma 1 na sua
;; contagem; senão cria um nó novo com contagem 1.
(define (insere-palavra palavra t)
  (cond
    [(empty? t)
     (no-palavra palavra 1 empty empty)]
    [(string=? palavra (no-palavra-palavra t))
     (struct-copy no-palavra t [cont (add1 (no-palavra-cont t))])]
    [(string<? palavra (no-palavra-palavra t))
     (struct-copy no-palavra t
                  [esq (insere-palavra palavra (no-palavra-esq t))])]
    [else
     (struct-copy no-palavra t
                  [dir (insere-palavra palavra (no-palavra-dir t))])]))

(check-equal? (insere-palavra "b" empty)
              (no-palavra "b" 1 empty empty))
(check-equal? (insere-palavra "b" (no-palavra "b" 1 empty empty))
              (no-palavra "b" 2 empty empty))
(check-equal? (insere-palavra "a" (no-palavra "b" 1 empty empty))
              (no-palavra "b" 1 (no-palavra "a" 1 empty empty) empty))
(check-equal? (insere-palavra "c" (no-palavra "b" 1 empty empty))
              (no-palavra "b" 1 empty (no-palavra "c" 1 empty empty)))

;; Lista(String) -> ArvorePalavras
;; Cria a árvore com a contagem de todas as palavras de lst.
(define (conta-na-arvore lst)
  (foldr insere-palavra empty lst))

(check-equal? (conta-na-arvore empty) empty)
(check-equal? (conta-na-arvore (list "a" "b" "a"))
              (no-palavra "a" 2 empty (no-palavra "b" 1 empty empty)))

;; ArvorePalavras -> Lista(Par)
;; Devolve uma lista com um Par para cada nó da árvore t.
(define (arvore->lista t)
  (cond
    [(empty? t)
     empty]
    [else
     (cons (par (no-palavra-palavra t) (no-palavra-cont t))
           (append (arvore->lista (no-palavra-esq t))
                   (arvore->lista (no-palavra-dir t))))]))

(check-equal? (arvore->lista empty) empty)
(check-equal? (arvore->lista (conta-na-arvore (list "a" "b" "a")))
              (list (par "a" 2) (par "b" 1)))

;; Par Par -> Booleano
;; Devolve #t se a vem antes de b na saída: quem tem a maior contagem vem
;; antes, e no empate vem antes a palavra menor (string<?, então
;; maiúsculas vêm antes de minúsculas).
(define (vem-antes? a b)
  (or (> (par-cont a) (par-cont b))
      (and (= (par-cont a) (par-cont b))
           (string<? (par-palavra a) (par-palavra b)))))

(check-equal? (vem-antes? (par "a" 5) (par "b" 2)) #t)
(check-equal? (vem-antes? (par "a" 2) (par "b" 5)) #f)
(check-equal? (vem-antes? (par "a" 3) (par "b" 3)) #t)
(check-equal? (vem-antes? (par "b" 3) (par "a" 3)) #f)
(check-equal? (vem-antes? (par "Z" 3) (par "a" 3)) #t)

;; Lista(Par) -> Lista(Par)
;; Ordena lst com o quicksort, usando vem-antes? para comparar.
;; lst não pode ter palavras repetidas.
(define (quicksort lst)
  (if (empty? lst)
      empty
      (let ([pivo (first lst)])
        (append (quicksort (filter (curryr vem-antes? pivo) lst))
                (list pivo)
                (quicksort (filter (curry vem-antes? pivo) lst))))))

(check-equal? (quicksort empty) empty)
(check-equal? (quicksort (list (par "a" 1)))
              (list (par "a" 1)))
(check-equal? (quicksort (list (par "c" 1) (par "b" 3) (par "a" 1)
                               (par "d" 7)))
              (list (par "d" 7) (par "b" 3) (par "a" 1) (par "c" 1)))

;; Lista(X) Natural -> Lista(X)
;; Devolve os n primeiros elementos de lst, ou a lista toda se ela tiver
;; menos de n elementos.
(define (primeiros lst n)
  (cond
    [(or (zero? n) (empty? lst))
     empty]
    [else
     (cons (first lst)
           (primeiros (rest lst) (sub1 n)))]))

(check-equal? (primeiros empty 3) empty)
(check-equal? (primeiros (list 1 2 3) 0) empty)
(check-equal? (primeiros (list 1 2 3 4) 2) (list 1 2))
(check-equal? (primeiros (list 1 2) 5) (list 1 2))

;; Par -> String
;; Devolve a linha da saída para p: a palavra, um espaço e a contagem.
(define (par->linha p)
  (format "~a ~a\n" (par-palavra p) (par-cont p)))

(check-equal? (par->linha (par "the" 1642)) "the 1642\n")

;;funcao que recebe a string contendo as palavras a serem contados e retorna
;;a string a ser escrita no arquivo de saida, onde essa string eh formada
;;por n linhas, onde cada linha contem uma palavra e sua contagem de aparicao na
;;string de entrada.
;; String Inteiro -> String
(define (conta-palavras text n)
  (define pares (arvore->lista (conta-na-arvore (string-split text))))
  (foldr string-append
         ""
         (map par->linha (primeiros (quicksort pares) n))))

(check-equal? (conta-palavras "" 3) "")
(check-equal? (conta-palavras "b a c a b a" 2) "a 3\nb 2\n")
(check-equal? (conta-palavras "b a c a b a" 10) "a 3\nb 2\nc 1\n")
(check-equal? (conta-palavras "o a O A o" 3) "o 2\nA 1\nO 1\n")



;;Parser de argumentos da linha de comando
(define output-function (make-parameter "output.txt"))
(define number-of-words (make-parameter "5"))
(define input-function (make-parameter "texto.txt"))

(define args (command-line #:program "contador-palavras"
                           #:once-each
                           [("-i" "--input") if
                             "nome do arquivo de entrada (default: texto.txt)"
                             (input-function if)]
                           [("-o" "--output") of
                             "nome do arquivo de saida (default: output.txt)"
                             (output-function of)]
                           [("-n") n
                             "numero de palavras (default: 5)"
                             (number-of-words n)]
                           #:args ()
                           (list (input-function) (output-function) (number-of-words))))

(define arg-lst args)

(define input-file (first arg-lst))  
(define output-file (second arg-lst))
(define number-words (third arg-lst))

;;leitura do arquivo de entrada
(define in-port (open-input-file input-file))
(define input-text (port->string in-port))
(close-input-port in-port)

;;criacao do texto de saida
;;Essa criacao eh feita pela chamada da funcao conta palavras
(define output-text (conta-palavras input-text (string->number number-words)))
;;escrita do resultado no arquivo de saida.
(define out-port (open-output-file output-file #:exists 'replace))
(display output-text out-port)
(close-output-port out-port)
