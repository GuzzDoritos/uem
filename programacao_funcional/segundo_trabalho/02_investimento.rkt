#lang racket
(require rackunit)

;; Problema 2 - Investimento do Luiz

;; Dinheiro é um número não negativo (em reais).
;; Porcentagem é um número não negativo (10 significa 10% ao mês).
;; Meses é um número natural.

;; Dinheiro Porcentagem -> Dinheiro
;; Devolve o valor depois de aplicar um rendimento de p% sobre ele.
(define (aplica-rendimento valor p)
  (+ valor (* valor (/ p 100))))

(check-equal? (aplica-rendimento 0 10) 0)
(check-equal? (aplica-rendimento 100 0) 100)
(check-equal? (aplica-rendimento 100 10) 110)
(check-equal? (aplica-rendimento 200 50) 300)
(check-= (aplica-rendimento 500 0.5) 502.5 0.0001)

;; Dinheiro Porcentagem Meses -> Dinheiro
;; Devolve o total acumulado ao final de t meses, depositando r reais no
;; começo de cada mês numa aplicação que rende p% no final do mês.
;; Com t = 0 o total é 0. Para os outros meses, soma o depósito ao total do
;; mês anterior e aplica o rendimento.
(define (total-acumulado r p t)
  (cond
    [(zero? t)
     0]
    [else
     (aplica-rendimento (+ (total-acumulado r p (sub1 t)) r) p)]))

;; r = 100, p = 10%
;; mês 1: (0 + 100) * 1.1 = 110
;; mês 2: (110 + 100) * 1.1 = 231
;; mês 3: (231 + 100) * 1.1 = 364.1
(check-equal? (total-acumulado 100 1 0) 0)
(check-equal? (total-acumulado 100 10 1) 110)
(check-equal? (total-acumulado 100 10 2) 231)
(check-= (total-acumulado 100 10 3) 364.1 0.0001)
;; sem rendimento só soma os depósitos
(check-equal? (total-acumulado 250 0 4) 1000)
;; sem depósito continua 0
(check-equal? (total-acumulado 0 10 5) 0)
;; r = 500, p = 1%
(check-= (total-acumulado 500 1 1) 505.0 0.0001)
(check-= (total-acumulado 500 1 2) 1015.05 0.0001)

;; Dinheiro Porcentagem Dinheiro Dinheiro -> Meses
;; Devolve quantos meses faltam, partindo de saldo, para o saldo ficar maior
;; que m, com depósitos de r reais e rendimento de p% ao mês.
;; r tem que ser maior que 0, senão o saldo não cresce.
(define (meses-ate-ultrapassar r p m saldo)
  (cond
    [(> saldo m)
     0]
    [else
     (add1 (meses-ate-ultrapassar r
                                  p
                                  m
                                  (aplica-rendimento (+ saldo r) p)))]))

(check-equal? (meses-ate-ultrapassar 100 10 100 110) 0)
(check-equal? (meses-ate-ultrapassar 100 10 110 110) 1)
(check-equal? (meses-ate-ultrapassar 100 10 300 110) 2)
(check-equal? (meses-ate-ultrapassar 100 0 250 0) 3)

;; Dinheiro Porcentagem Dinheiro -> Meses
;; Devolve o tempo em meses para o total acumulado ultrapassar m reais,
;; depositando r reais por mês com rendimento de p% ao mês.
;; r tem que ser maior que 0.
(define (tempo-para-ultrapassar r p m)
  (meses-ate-ultrapassar r p m 0))

;; r = 100, p = 10%: mês 1 = 110, mês 2 = 231, mês 3 = 364.1
(check-equal? (tempo-para-ultrapassar 100 10 0) 1)
(check-equal? (tempo-para-ultrapassar 100 10 100) 1)
(check-equal? (tempo-para-ultrapassar 100 10 110) 2)
(check-equal? (tempo-para-ultrapassar 100 10 230) 2)
(check-equal? (tempo-para-ultrapassar 100 10 231) 3)
;; sem rendimento chega a 1000 no mês 4, mas só passa de 1000 no mês 5
(check-equal? (tempo-para-ultrapassar 250 0 1000) 5)
(check-equal? (tempo-para-ultrapassar 500 1 1000) 2)
