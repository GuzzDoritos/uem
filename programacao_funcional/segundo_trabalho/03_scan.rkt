#lang racket
(require rackunit)

;; Problema 3 - Função scan

;; (X Y -> X) X Lista(Y) -> Lista(X)
;; Devolve uma lista em que o i-ésimo elemento é f aplicada a ini e aos
;; elementos de lst da posição 1 até i. Cada resultado é passado como novo
;; valor inicial para o resto da lista, então nenhuma conta é refeita.
(define (scan f ini lst)
  (cond
    [(empty? lst)
     empty]
    [else
     (define proximo (f ini (first lst)))
     (cons proximo
           (scan f proximo (rest lst)))]))

;; exemplos do enunciado
(check-equal? (scan + 0 (list))
              empty)
(check-equal? (scan + 2 (list 9 3 1 7))
              (list 11 14 15 22))
(check-equal? (scan * 1 (list 2 3 5))
              (list 2 6 30))
(check-equal? (scan append (list) (list (list 1 2) (list 3) (list 4 5)))
              (list (list 1 2) (list 1 2 3) (list 1 2 3 4 5)))
(check-equal? (scan append (list 0) (list (list 1 2) (list 3) (list 4 5)))
              (list (list 0 1 2) (list 0 1 2 3) (list 0 1 2 3 4 5)))

;; outros exemplos
(check-equal? (scan + 10 (list 5))
              (list 15))
(check-equal? (scan * 4 (list 3))
              (list 12))
(check-equal? (scan - 100 (list 10 20 30))
              (list 90 70 40))
(check-equal? (scan string-append "a" (list "b" "c" "d"))
              (list "ab" "abc" "abcd"))
(check-equal? (scan max 0 (list 3 1 4 1 5 9 2))
              (list 3 3 4 4 5 9 9))
