#lang racket
(require racket/string)
(define line (read-line))
(define sp (string-index line #\space))
(define op (if sp (substring line 0 sp) line))
(define arg (if sp (substring line (add1 sp)) ""))

(define (rot13c c)
  (define n (char->integer c))
  (cond [(and (>= n 65) (<= n 90)) (integer->char (+ 65 (modulo (+ (- n 65) 13) 26)))]
        [(and (>= n 97) (<= n 122)) (integer->char (+ 97 (modulo (+ (- n 97) 13) 26)))]
        [else c]))
(define (rot13 s) (list->string (map rot13c (string->list s))))
(define (rev s) (list->string (reverse (string->list s))))
(define (prime? n)
  (cond [(< n 2) #f] [(< n 4) #t] [(even? n) #f]
        [else (let loop ([i 3]) (cond [(> (* i i) n) #t] [(zero? (modulo n i)) #f] [else (loop (+ i 2))]))]))
(define nums (map string->number (string-split arg ",")))
(define r
  (cond [(equal? op "echo") arg]
        [(equal? op "upper") (string-upcase arg)]
        [(equal? op "lower") (string-downcase arg)]
        [(equal? op "reverse") (rev arg)]
        [(equal? op "palindrome") (if (equal? arg (rev arg)) "true" "false")]
        [(equal? op "rot13") (rot13 arg)]
        [(equal? op "words") (number->string (length (regexp-match* #px"\\S+" arg)))]
        [(equal? op "fib") (let loop ([n (string->number arg)] [a 0] [b 1]) (if (= n 0) (number->string a) (loop (sub1 n) b (+ a b))))]
        [(equal? op "prime") (if (prime? (string->number arg)) "true" "false")]
        [(equal? op "fact") (number->string (for/product ([i (in-range 2 (add1 (string->number arg)))]) i))]
        [(equal? op "sum") (number->string (apply + nums))]
        [(equal? op "sort") (string-join (map number->string (sort nums <)) ",")]
        [else "ERROR: unknown op"]))
(displayln r)
