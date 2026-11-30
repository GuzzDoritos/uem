#lang racket
(require rackunit)

;; Problema 1 - Árvore binária de busca

(struct no (chave esq dir) #:transparent)
;; Uma ABB (árvore binária de busca) é
;; - empty; ou
;; - (no Número ABB ABB), onde no é uma estrutura com os campos chave, esq e
;;   dir. Todas as chaves de esq são menores que chave e todas as chaves de
;;   dir são maiores que chave.

;; Árvores usadas nos exemplos
;;
;; t3        10
;;          /  \
;;         5    15
;;        / \   / \
;;       3   7 12  18
(define t0 (no 10 empty empty))
(define t1 (no 10 (no 5 empty empty) empty))
(define t2 (no 10 (no 5 empty empty) (no 15 empty empty)))
(define t3 (no 10
               (no 5 (no 3 empty empty) (no 7 empty empty))
               (no 15 (no 12 empty empty) (no 18 empty empty))))

;; ABB Número -> ABB
;; Insere a chave na árvore t. Se a chave já existe em t, devolve t sem
;; alteração (não existem chaves repetidas).
(define (insere-abb t chave)
  (cond
    [(empty? t)
     (no chave empty empty)]
    [(< chave (no-chave t))
     (struct-copy no t [esq (insere-abb (no-esq t) chave)])]
    [(> chave (no-chave t))
     (struct-copy no t [dir (insere-abb (no-dir t) chave)])]
    [else
     t]))

(check-equal? (insere-abb empty 10) t0)
(check-equal? (insere-abb t0 5) t1)
(check-equal? (insere-abb t0 15) (no 10 empty (no 15 empty empty)))
(check-equal? (insere-abb t1 15) t2)
(check-equal? (insere-abb (insere-abb (insere-abb (insere-abb t2 3) 7) 12) 18)
              t3)
(check-equal? (insere-abb t3 7) t3)

;; ABB Número -> ABB
;; Busca o nó com a chave na árvore t. Devolve a subárvore que tem esse nó
;; como raiz, ou empty se a chave não está em t.
(define (busca-abb t chave)
  (cond
    [(empty? t)
     empty]
    [(= chave (no-chave t))
     t]
    [(< chave (no-chave t))
     (busca-abb (no-esq t) chave)]
    [else
     (busca-abb (no-dir t) chave)]))

(check-equal? (busca-abb empty 10) empty)
(check-equal? (busca-abb t3 10) t3)
(check-equal? (busca-abb t3 5)
              (no 5 (no 3 empty empty) (no 7 empty empty)))
(check-equal? (busca-abb t3 12) (no 12 empty empty))
(check-equal? (busca-abb t3 99) empty)
(check-equal? (busca-abb t3 1) empty)

;; ABB -> Número
;; Devolve a menor chave de t, que fica no nó mais à esquerda.
;; t não pode ser vazia.
(define (menor-chave t)
  (cond
    [(empty? (no-esq t))
     (no-chave t)]
    [else
     (menor-chave (no-esq t))]))

(check-equal? (menor-chave t0) 10)
(check-equal? (menor-chave t2) 5)
(check-equal? (menor-chave t3) 3)
(check-equal? (menor-chave (no-dir t3)) 12)

;; ABB Número -> ABB
;; Remove o nó com a chave da árvore t. Se a chave não está em t, devolve t.
;; Quando o nó removido tem dois filhos, ele é substituído pelo sucessor
;; (menor chave da subárvore direita), que é removido da subárvore direita.
(define (remove-abb t chave)
  (cond
    [(empty? t)
     empty]
    [(< chave (no-chave t))
     (struct-copy no t [esq (remove-abb (no-esq t) chave)])]
    [(> chave (no-chave t))
     (struct-copy no t [dir (remove-abb (no-dir t) chave)])]
    [(empty? (no-esq t))
     (no-dir t)]
    [(empty? (no-dir t))
     (no-esq t)]
    [else
     (define sucessor (menor-chave (no-dir t)))
     (no sucessor
         (no-esq t)
         (remove-abb (no-dir t) sucessor))]))

;; árvore vazia e chave que não existe
(check-equal? (remove-abb empty 10) empty)
(check-equal? (remove-abb t3 42) t3)
;; único nó da árvore
(check-equal? (remove-abb t0 10) empty)
;; folha
(check-equal? (remove-abb t3 3)
              (no 10
                  (no 5 empty (no 7 empty empty))
                  (no 15 (no 12 empty empty) (no 18 empty empty))))
;; nó só com filho direito (5 depois de remover o 3)
(check-equal? (remove-abb (remove-abb t3 3) 5)
              (no 10
                  (no 7 empty empty)
                  (no 15 (no 12 empty empty) (no 18 empty empty))))
;; nó só com filho esquerdo (5 depois de remover o 7)
(check-equal? (remove-abb (remove-abb t3 7) 5)
              (no 10
                  (no 3 empty empty)
                  (no 15 (no 12 empty empty) (no 18 empty empty))))
;; nó com dois filhos
(check-equal? (remove-abb t3 5)
              (no 10
                  (no 7 (no 3 empty empty) empty)
                  (no 15 (no 12 empty empty) (no 18 empty empty))))
;; raiz com dois filhos, sucessor é o 12
(check-equal? (remove-abb t3 10)
              (no 12
                  (no 5 (no 3 empty empty) (no 7 empty empty))
                  (no 15 empty (no 18 empty empty))))
;; sucessor (12) com filho à direita (13)
(check-equal? (remove-abb (insere-abb t3 13) 10)
              (no 12
                  (no 5 (no 3 empty empty) (no 7 empty empty))
                  (no 15 (no 13 empty empty) (no 18 empty empty))))
