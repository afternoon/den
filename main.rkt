#lang racket/base

;; ============================================================================
;; Racket Static Site Generator - Main Entry Point
;; ============================================================================
;; Version: 1.2
;; A clean, functional static site generator with:
;;   - Full YAML front matter support
;;   - X-expression based HTML templates
;;   - Development server with file watching and live reload
;;   - Markdown content support
;; ============================================================================

(require racket/cmdline
         racket/match
         "generator.rkt"
         "dev-server.rkt")

(printf "Racket Static Site Generator\n")
(printf "=============================\n\n")

(define config-file "config.rkt")
(define port 8000)
(define host "127.0.0.1")

(define command
  (command-line
   #:program "racket-ssg"
   #:once-each
   [("-c" "--config") file
                      "Configuration file (default: config.rkt)"
                      (set! config-file file)]
   [("-p" "--port") p
                    "Port for dev server (default: 8000)"
                    (set! port (string->number p))]
   [("--host") h
               "Host for dev server (default: 127.0.0.1)"
               (set! host h)]
   #:args (cmd)
   cmd))

(match command
  ["build"
   (generate-site config-file)]
  ["serve"
   (start-dev-server config-file
                     #:port port
                     #:host host)]
  [_
   (printf "Unknown command: ~a\n" command)
   (printf "Usage: racket main.rkt [build|serve] [options]\n")
   (printf "\nCommands:\n")
   (printf "  build  Generate the static site\n")
   (printf "  serve  Start development server with live reload\n")
   (printf "\nOptions:\n")
   (printf "  -c, --config FILE  Configuration file (default: config.rkt)\n")
   (printf "  -p, --port PORT    Port for dev server (default: 8000)\n")
   (printf "  --host HOST        Host for dev server (default: 127.0.0.1)\n")
   (exit 1)])
