;;; Gash-Utils
;;; Copyright © 2022, 2023 Timothy Sample <samplet@ngyro.com>
;;;
;;; This file is part of Gash-Utils.
;;;
;;; Gash-Utils is free software: you can redistribute it and/or modify
;;; it under the terms of the GNU General Public License as published by
;;; the Free Software Foundation, either version 3 of the License, or
;;; (at your option) any later version.
;;;
;;; Gash-Utils is distributed in the hope that it will be useful,
;;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with Gash-Utils.  If not, see <https://www.gnu.org/licenses/>.

(define-module (gash-utils printf)
  #:use-module (gash-utils file-formats)
  #:use-module (ice-9 receive)
  #:export (sprintf
            printf
            fprintf))

(define scheme-conversion-adapter
  (make-conversion-adapter
   (lambda (s seed)
     (unless (string? s)
       (error "Invalid format argument type (expecting string)" s))
     (values s seed))
   (lambda (n seed)
     (unless (number? n)
       (error "Invalid format argument type (expecting number)" n))
     (values n seed))
   (lambda (c seed)
     (unless (char? c)
       (error "Invalid format argument type (expecting character)" c))
     (values c seed))))

(define (sprintf format-string . args)
  (let ((format (parse-file-format format-string)))
    (receive (result seed)
        (apply fold-file-format
               scheme-conversion-adapter
               *unspecified*
               format
               args)
      result)))

(define printf (compose display sprintf))

(define (fprintf port format-string . args)
  (display (apply sprintf format-string args) port))
